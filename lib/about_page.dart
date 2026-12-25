import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/app_theme.dart';
import 'widgets/design_system.dart';

class AboutContactPage extends StatelessWidget {
  const AboutContactPage({super.key});

  void _copy(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label کپی شد: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بازگشت',
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('درباره من و تماس با ما'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            // کارت معرفی اپلیکیشن
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'نسخه دمو / آزمایشی (1.0.0)',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.verified_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'قولنامه من',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ابزار آفلاین و مدرن تنظیم مبایعه‌نامه و قولنامه خودرو و موتورسیکلت با امضای لمسی و خروجی رسمی PDF',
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

            // توضیحات نسخه دمو
            const SectionTitle(title: 'درباره این نسخه'),
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سلام و سپاس از همراهی شما',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: isDark ? Colors.white : AppTheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'این اپلیکیشن در حال حاضر به‌صورت نسخه دمو (آزمایشی) ارائه شده و به‌صورت مداوم در حال بررسی و ارتقا است. تمام قابلیت‌های اصلی برنامه کاملاً آفلاین و بدون ارسال اطلاعات شما به هیچ سروری اجرا می‌شوند.\n\n'
                    'در صورتی که برنامه مورد استقبال شما قرار گیرد، در آپدیت‌های بعدی بخش‌های مهم و کاربردی جدیدی مانند:\n'
                    '• ذخیره و مدیریت تاریخچه کامل قراردادها روی گوشی\n'
                    '• قالب‌های رسمی متنوع‌تر و افزودن لوگو/مُهر نمایشگاه\n'
                    '• تبدیل خودکار مبلغ عددی به حروف فارسی\n'
                    '• پشتیبانی از پشتیبان‌گیری و انتقال امن اسناد\n'
                    'به برنامه اضافه خواهد شد.\n\n'
                    'لطفاً هرگونه مشکل، باگ یا پیشنهاد برای بهبود برنامه را از طریق تلگرام، اینستاگرام، ایمیل یا شماره تماس زیر با ما در میان بگذارید.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.75,
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // بخش حمایت از توسعه، نقشه راه و مشارکت/سرمایه‌گذاری
            const SectionTitle(title: 'نقشه راه و مشارکت در توسعه'),
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const StatusBadge(
                        label: 'دعوت به همکاری و حمایت',
                        isSuccess: true,
                        icon: Icons.rocket_launch_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'هدف ما: تبدیل «قولنامه من» به امن‌ترین پلتفرم معاملات خودرو در کشور',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: isDark ? Colors.white : AppTheme.secondary,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'این پروژه با هدف شفاف‌سازی معاملات و جلوگیری از کلاهبرداری در خرید و فروش خودرو و موتور آغاز شده است. در گام‌های بعدی، قصد داریم با تامین زیرساخت فنی و مجوزهای لازم، اتصال به سامانه‌های رسمی زیر را در برنامه فراهم کنیم:\n'
                    '• استعلام وضعیت و پلاک از پلیس راهور\n'
                    '• احراز هویت برخط از طریق سامانه ثبت احوال\n'
                    '• استعلام سوابق و اصالت بیمه‌نامه از بیمه مرکزی\n\n'
                    'اگر از این محصول استفاده می‌کنید و آن را ارزشمند می‌دانید، می‌توانید به‌عنوان حامی در سرعت‌بخشیدن به توسعه آن سهیم باشید. همچنین از سرمایه‌گذاران، نمایشگاه‌داران بزرگ و فعالان حوزه خودرو برای مشارکت و سرمایه‌گذاری در توسعه این پلتفرم دعوت می‌کنیم با ما در تماس باشند.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.75,
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'هماهنگی حمایت یا سرمایه‌گذاری (@amirr_m1997)',
                    icon: Icons.handshake_outlined,
                    onPressed: () => _copy(
                      context,
                      'آیدی تلگرام و اینستاگرام جهت مشارکت',
                      '@amirr_m1997',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // راه‌های ارتباط با ما
            const SectionTitle(title: 'راه‌های ارتباط با ما'),
            const SizedBox(height: AppSpacing.md),
            _ContactTile(
              icon: Icons.phone_outlined,
              label: 'شماره تماس',
              value: '09147389685',
              onTap: () => _copy(context, 'شماره تماس', '09147389685'),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ContactTile(
              icon: Icons.send_outlined,
              label: 'تلگرام',
              value: '@amirr_m1997',
              onTap: () => _copy(context, 'آیدی تلگرام', '@amirr_m1997'),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ContactTile(
              icon: Icons.camera_alt_outlined,
              label: 'اینستاگرام',
              value: '@amirr_m1997',
              onTap: () => _copy(context, 'آیدی اینستاگرام', '@amirr_m1997'),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ContactTile(
              icon: Icons.mail_outline_rounded,
              label: 'ایمیل (Gmail)',
              value: 'mohamadi.seif75@gmail.com',
              onTap: () => _copy(context, 'ایمیل', 'mohamadi.seif75@gmail.com'),
            ),
            const SizedBox(height: AppSpacing.lg),

            // یادآوری حقوقی کوتاه
            GlassCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: AppTheme.accentAmber.withValues(alpha: isDark ? 0.14 : 0.08),
              border: Border.all(
                color: AppTheme.accentAmber.withValues(alpha: 0.3),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.accentAmber,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'توجه: متن قولنامه صرفاً جنبه نمونه و کمکی دارد. پیش از امضای نهایی و پرداخت وجه، حتماً استعلام‌های رسمی و بررسی حقوقی معامله را انجام دهید.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.6,
                            color: isDark ? Colors.white70 : AppTheme.secondary,
                          ),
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

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      borderRadius: 18,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 21, color: colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'کپی',
            onPressed: onTap,
            icon: Icon(
              Icons.copy_rounded,
              size: 18,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
