import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../persistence/app_store.dart';
import '../supabase_config.dart';

/// کلاینت Supabase Auth که session را در دستگاه نگه می‌دارد و token را با
/// استفاده از refresh_token تمدید می‌کند.
///
/// این کلاس هم ورود با رمز عبور و هم تکمیل جریان OAuth (از deep-link) را
/// پشتیبانی می‌کند. token و ایمیل فقط روی دستگاه ذخیره می‌شوند.
abstract final class SupabaseAuthClient {
  static String? accessToken;
  static String? refreshToken;
  static String? email;
  static DateTime? expiresAt;
  static String? provider;

  /// notifier برای اطلاع‌دادن UI به تغییر sessش (پس از ورود/خروج/refresh).
  static final ValueNotifier<bool> authChanged = ValueNotifier<bool>(false);

  static bool get isLoggedIn =>
      accessToken != null && accessToken!.isNotEmpty && email != null;

  /// بازیابی session از دستگاه در شروع اپ؛ در صورت لزوم token را refresh می‌کند.
  static Future<void> restore() async {
    final s = AppStore.loadSession();
    if (s.accessToken.isEmpty && s.refreshToken.isEmpty) return;
    accessToken = s.accessToken.isNotEmpty ? s.accessToken : null;
    refreshToken = s.refreshToken.isNotEmpty ? s.refreshToken : null;
    email = s.email.isNotEmpty ? s.email : null;
    provider = s.provider.isNotEmpty ? s.provider : null;
    expiresAt = s.expiresAt;

    if (isExpired && refreshToken != null) {
      await refresh();
    }
  }

  static bool get isExpired =>
      expiresAt == null ||
      expiresAt!.isBefore(DateTime.now().add(const Duration(seconds: 30)));

  static Future<void> signOut() async {
    accessToken = null;
    refreshToken = null;
    email = null;
    expiresAt = null;
    provider = null;
    await AppStore.clearSession();
    authChanged.value = !authChanged.value;
  }

  static Future<String?> _post(
    String path,
    Map<String, dynamic> body, {
    String? authProvider,
  }) async {
    try {
      final uri = Uri.parse('${SupabaseConfig.url}$path');
      final response = await http.post(
        uri,
        headers: {
          'apikey': SupabaseConfig.publishableKey,
          'Content-Type': 'application/json',
        },
        body: utf8.encode(jsonEncode(body)),
      );
      final responseText = utf8.decode(response.bodyBytes);
      final data = responseText.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(responseText) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _applyTokenResponse(data, authProvider ?? 'password');
        return null;
      }
      return (data['msg'] ??
              data['error_description'] ??
              data['message'] ??
              'خطا در ارتباط با سرور (${response.statusCode})')
          .toString();
    } catch (e) {
      return 'خطا در اتصال به اینترنت: $e';
    }
  }

  /// token + کاربر را از پاسخ ذخیره و session را persist می‌کند.
  static void _applyTokenResponse(Map<String, dynamic> data, String prov) {
    final token = data['access_token'] as String?;
    if (token != null) {
      accessToken = token;
      refreshToken = data['refresh_token'] as String? ?? refreshToken;
      final expiresIn = (data['expires_in'] as num?)?.toInt();
      expiresAt = expiresIn != null
          ? DateTime.now().add(Duration(seconds: expiresIn))
          : expiresAt;
      provider = prov;
    }
    final user = data['user'] as Map<String, dynamic>?;
    email = (user?['email'] as String?) ?? email;
    if (email == null && data['email'] is String) {
      email = data['email'] as String;
    }
    AppStore.saveSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      email: email,
      expiresAt: expiresAt,
      provider: provider,
    );
    authChanged.value = !authChanged.value;
  }

  static Future<String?> signIn(String email, String password) {
    return _post(
      '/auth/v1/token?grant_type=password',
      {'email': email.trim(), 'password': password},
    );
  }

  static Future<String?> signUp(String email, String password) {
    return _post(
      '/auth/v1/signup',
      {'email': email.trim(), 'password': password},
    );
  }

  /// تمدید token با استفاده از refresh_token.
  static Future<String?> refresh() {
    final rt = refreshToken;
    if (rt == null || rt.isEmpty) return Future.value('refresh_token وجود ندارد.');
    return _post(
      '/auth/v1/token?grant_type=refresh_token',
      {'refresh_token': rt},
      authProvider: provider,
    );
  }

  /// تکمیل ورود پس از بازگشت از جریان OAuth. مقادیر از fragment یا query
  /// URLِ redirection گرفته می‌شوند.
  static String? completeOAuth(Map<String, dynamic> params) {
    if (params['access_token'] is! String) {
      return 'پاسخ ورود با گوگل معتبر نبود.';
    }
    final data = Map<String, dynamic>.from(params);
    final user = params['user'];
    if (user is Map) {
      data['user'] = user;
    }
    _applyTokenResponse(data, 'google');
    return null;
  }
}
