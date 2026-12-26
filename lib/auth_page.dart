import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'supabase_config.dart';
import 'theme/app_theme.dart';
import 'widgets/design_system.dart';

/// کلاینت سبک Supabase Auth با REST API بدون نیاز به هیچ پکیج اضافی.
class SupabaseAuthClient {
  static String? currentEmail;
  static String? accessToken;

  static bool get isLoggedIn => accessToken != null && currentEmail != null;

  static void signOut() {
    currentEmail = null;
    accessToken = null;
  }

  static Future<String?> _postAuth(
    String path,
    Map<String, dynamic> body,
  ) async {
    final client = HttpClient();
    try {
      final uri = Uri.parse('${SupabaseConfig.url}$path');
      final request = await client.postUrl(uri);
      request.headers.set('apikey', SupabaseConfig.publishableKey);
      request.headers.set('Content-Type', 'application/json');
      request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close();
      final responseText = await response.transform(utf8.decoder).join();
      final data = responseText.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(responseText) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        accessToken = data['access_token'] as String?;
        final user = data['user'] as Map<String, dynamic>?;
        currentEmail = (user?['email'] as String?) ?? (body['email'] as String?);
        return null;
      }
      return (data['msg'] ??
              data['error_description'] ??
              data['message'] ??
              'خطا در ارتباط با سرور (${response.statusCode})')
          .toString();
    } catch (e) {
      return 'خطا در اتصال به اینترنت: $e';
    } finally {
      client.close(force: true);
    }
  }

  static Future<String?> signIn(String email, String password) {
    return _postAuth('/auth/v1/token?grant_type=password', {
      'email': email.trim(),
      'password': password,
    });
  }

  static Future<String?> signUp(String email, String password) {
    return _postAuth('/auth/v1/signup', {
      'email': email.trim(),
      'password': password,
    });
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passwordCtrl.text;
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً یک ایمیل معتبر وارد کنید.')),
      );
      return;
    }
    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رمز عبور باید حداقل ۶ کاراکتر باشد.')),
      );
      return;
    }

    setState(() => _loading = true);
    final error = _isSignUp
        ? await SupabaseAuthClient.signUp(email, pass)
        : await SupabaseAuthClient.signIn(email, pass);
    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isSignUp
                ? 'ثبت‌نام انجام شد! در صورت نیاز ایمیل خود را تایید کنید.'
                : 'خوش آمدید، ورود با موفقیت انجام شد.',
          ),
        ),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loggedIn = SupabaseAuthClient.isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بازگشت',
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('حساب کاربری'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    loggedIn ? 'حساب کاربری فعال' : 'ورود به «قولنامه من»',
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    loggedIn
                        ? 'شما با ایمیل ${SupabaseAuthClient.currentEmail} وارد شده‌اید.'
                        : 'برای بهره‌مندی از قابلیت‌های آنلاین آینده، با ایمیل وارد شوید یا ثبت‌نام کنید.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (loggedIn)
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const StatusBadge(
                      label: 'متصل به Supabase',
                      isSuccess: true,
                      icon: Icons.check_circle_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      SupabaseAuthClient.currentEmail ?? '',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SecondaryOutlinedButton(
                      label: 'خروج از حساب کاربری',
                      icon: Icons.logout_rounded,
                      onPressed: () {
                        SupabaseAuthClient.signOut();
                        setState(() {});
                      },
                    ),
                  ],
                ),
              )
            else
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('ورود')),
                        ButtonSegment(value: true, label: Text('ثبت‌نام')),
                      ],
                      selected: {_isSignUp},
                      onSelectionChanged: (s) =>
                          setState(() => _isSignUp = s.first),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        labelText: 'ایمیل',
                        prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        labelText: 'رمز عبور',
                        prefixIcon: Icon(Icons.key_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: _isSignUp ? 'ساخت حساب کاربری' : 'ورود به حساب',
                      icon: _isSignUp
                          ? Icons.person_add_outlined
                          : Icons.login_rounded,
                      loading: _loading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryOutlinedButton(
                      label: 'ورود با حساب گوگل (Google)',
                      icon: Icons.g_mobiledata_rounded,
                      onPressed: () async {
                        final uri = Uri.parse(
                          '${SupabaseConfig.url}/auth/v1/authorize?provider=google',
                        );
                        final ok = await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'امکان باز کردن صفحه ورود با گوگل وجود نداشت.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'استفاده از بخش‌های آفلاین تنظیم قولنامه و PDF بدون ورود هم همیشه رایگان و فعال است.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
