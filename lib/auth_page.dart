import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'auth/oauth_controller.dart';
import 'auth/supabase_auth.dart';
import 'profile_page.dart';
import 'theme/app_theme.dart';
import 'widgets/design_system.dart';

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
  late final ValueListenable<bool> _authChanged;

  @override
  void initState() {
    super.initState();
    _authChanged = SupabaseAuthClient.authChanged;
    _authChanged.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _authChanged.removeListener(_onAuthChanged);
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
    } else if (_isSignUp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ثبت‌نام انجام شد! در صورت نیاز ایمیل خود را تایید کنید.',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خوش آمدید، ورود با موفقیت انجام شد.'),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _signInWithGoogle() async {
    try {
      await OAuthController.startGoogleSignIn();
      // پاسخ در اثر redirection از شنونده‌ی global (در main) گرفته می‌شود و
      // sessش از طریق authChanged به UI اطلاع می‌رسد.
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در بازکردن مرورگر: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loggedIn = SupabaseAuthClient.isLoggedIn;
    final provider = SupabaseAuthClient.provider;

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
                        ? 'شما با ایمیل ${SupabaseAuthClient.email} وارد شده‌اید'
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
                    StatusBadge(
                      label: provider == 'google'
                          ? 'ورود با گوگل'
                          : 'متصل به Supabase',
                      isSuccess: true,
                      icon: Icons.check_circle_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      SupabaseAuthClient.email ?? '',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: 'ویرایش پروفایل کاربری',
                      icon: Icons.person_outline,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfilePage(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryOutlinedButton(
                      label: 'خروج از حساب کاربری',
                      icon: Icons.logout_rounded,
                      onPressed: () async {
                        await SupabaseAuthClient.signOut();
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
                      onPressed: _loading ? null : _signInWithGoogle,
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
