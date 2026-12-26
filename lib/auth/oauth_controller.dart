import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../supabase_config.dart';

/// کنترل‌گر جریان OAuth گوگل.
///
/// - روی موبایل: مرورگر را به صفحه‌ی authorize باز می‌کند و از طریق
///   deep-link (`gholnamehman://auth`) پاسخ را دریافت می‌کند.
/// - روی وب: پس از بازگشت مرورگر به originِ اپ، token را از fragment/query
///   `Uri.base` می‌خواند.
///
/// ⚠️ برای کامل‌شدن این جریان، در داشبورد Supabase مسیر redirect URI زیر را
/// به‌عنوان URI redirect اضافه کنید:
///   - موبایل: `gholnamehman://auth`
///   - وب: originِ اپ (مثلاً `https://<your-pages>/gholnameh-man/`)
abstract final class OAuthController {
  static const String scheme = 'gholnamehman';

  static String get redirectUri =>
      kIsWeb ? '${Uri.base.origin}/' : '$scheme://auth';

  static StreamSubscription<Uri>? _sub;

  /// شروع جریان ورود با گوگل با بازکردن مرورگر.
  static Future<void> startGoogleSignIn() async {
    final query = <String>[
      'provider=google',
      'redirect_uri=${Uri.encodeQueryComponent(redirectUri)}',
    ].join('&');
    final uri =
        Uri.parse('${SupabaseConfig.url}/auth/v1/authorize?$query');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      // helpful: کاربر ممكن است نتواند مرورگر را باز کند.
      throw StateError('امکان باز کردن مرورگر برای ورود با گوگل وجود نداشت.');
    }
  }

  /// صدور paramsِ access_token از یک URL (fragment یا query).
  static Map<String, dynamic> parseParams(Uri uri) {
    final params = <String, dynamic>{};
    void merge(Map<String, List<String>> src) {
      for (final entry in src.entries) {
        if (entry.value.isNotEmpty) {
          params[entry.key] = entry.value.first;
        }
      }
    }

    merge(uri.queryParametersAll);
    if (uri.fragment.isNotEmpty) {
      merge(Uri.parse(uri.fragment).queryParametersAll);
    }
    // user ممکن است JSON در fragment باشد.
    final user = params['user'];
    if (user is String && user.isNotEmpty) {
      try {
        params['user'] = jsonDecode(user);
      } catch (_) {
        // ناتәулет شد — نگه می‌داریم.
      }
    }
    return params;
  }

  /// اتصال شنونده. وقتی یک deep-link/redirect معتبر با access_token آمد،
  /// params را از طریق [onResult] برمی‌گرداند.
  static void attach({
    required ValueChanged<Map<String, dynamic>> onResult,
  }) {
    detach();

    void handle(Uri uri) {
      if (uri.host.isEmpty && uri.scheme.isEmpty) return;
      final params = parseParams(uri);
      if (params['access_token'] != null) {
        onResult(params);
        detach();
      }
    }

    if (kIsWeb) {
      // در وب، redirect مستقیماً به originِ اپ برگشته می‌شود — از Uri.base می‌خوانیم.
      handle(Uri.base);
      _sub = AppLinks().uriLinkStream.listen(
        handle,
        onError: (_) {},
      );
    } else {
      AppLinks().getInitialLink().then(
        (uri) {
          if (uri != null) handle(uri);
        },
        onError: (_) {},
      );
      _sub = AppLinks().uriLinkStream.listen(
        handle,
        onError: (_) {},
      );
    }
  }

  static void detach() {
    _sub?.cancel();
    _sub = null;
  }
}
