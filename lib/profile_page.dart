import 'package:flutter/material.dart';

import 'auth/supabase_auth.dart';
import 'persistence/app_store.dart';
import 'theme/app_theme.dart';
import 'widgets/design_system.dart';

/// صفحه‌ی ویرایش پروفایل کاربر. اطلاعات اجباری نیستند، اما برای
/// پیش‌پرروشِ قرارداد (خریدار/فروشنده) استفاده می‌شوند.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _nationalIdCtrl = TextEditingController();
  final _idNoCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _role = 'هیچکدام';

  @override
  void initState() {
    super.initState();
    final email = SupabaseAuthClient.email;
    if (email != null) {
      final profile = AppStore.loadProfile(email);
      if (profile != null) {
        _nameCtrl.text = profile.name;
        _fatherCtrl.text = profile.father;
        _nationalIdCtrl.text = profile.nationalId;
        _idNoCtrl.text = profile.idNo;
        _phoneCtrl.text = profile.phone;
        _addressCtrl.text = profile.address;
        _role = profile.role;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _fatherCtrl.dispose();
    _nationalIdCtrl.dispose();
    _idNoCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final email = SupabaseAuthClient.email;
    if (email == null) return;
    AppStore.saveProfile(
      email,
      ProfileData(
        name: _nameCtrl.text.trim(),
        father: _fatherCtrl.text.trim(),
        nationalId: _nationalIdCtrl.text.trim(),
        idNo: _idNoCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        role: _role,
      ),
    ).then((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پروفایل ذخیره شد.')),
      );
      Navigator.of(context).pop();
    });
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int maxLines = 1,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بازگشت',
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('پروفایل کاربری'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('ذخیره'),
          ),
        ],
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
                  const Icon(Icons.person_outline_rounded,
                      color: Colors.white, size: 28),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    SupabaseAuthClient.email ?? '',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اطلاعات پروفایل شما برای پیش‌پرروشِ قرارداد ذخیره می‌شود. تکمیل این فیلدها اجباری نیست.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12.5,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionTitle(title: 'نقش در معاملات'),
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'خریدار', label: Text('خریدار')),
                  ButtonSegment(
                      value: 'فروشنده', label: Text('فروشنده')),
                  ButtonSegment(
                      value: 'هیچکدام', label: Text('واسطه / هیچکدام')),
                ],
                selected: {_role},
                onSelectionChanged: (s) =>
                    setState(() => _role = s.first),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionTitle(title: 'اطلاعات شخصی'),
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _field(_nameCtrl, 'نام و نام خانوادگی',
                      icon: Icons.person_outline),
                  _field(_fatherCtrl, 'نام پدر'),
                  _field(_nationalIdCtrl, 'کد ملی',
                      keyboardType: TextInputType.number,
                      icon: Icons.badge_outlined),
                  _field(_idNoCtrl, 'شماره شناسنامه',
                      keyboardType: TextInputType.number),
                  _field(_phoneCtrl, 'شماره تماس',
                      keyboardType: TextInputType.phone,
                      icon: Icons.phone_outlined),
                  _field(_addressCtrl, 'نشانی',
                      maxLines: 3, icon: Icons.location_on_outlined),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
