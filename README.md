# قولنامه من (Gholnameh Man)

اپلیکیشن **آفلاین** Flutter برای تنظیم **مبایعه‌نامه** خرید و فروش خودرو و
موتورسیکلت — با امضای لمسی، چک‌لیست‌های تعاملی، مدیریت بندهای قرارداد و
خروجی **PDF** رسمی.

##ویژگی‌ها

- **فرم تنظیم قولنامه** با ویزارد ۱۲ مرحله‌ای (مشخصات عمومی، نمایشگاه،
  طرفین، وسیله نقلیه، مواعد، ثمن و پرداخت، فسخ، هزینه‌های انتقال، انتقال
  مالکیت، شرایط معامله، توافقات جانبی و امضاها).
- **امضای لمسی** برای فروشنده، خریدار و دو شاهد با گسستی چندلمسی.
- **خروجی PDF** با فونت فارسی bundled (کاملاً offline) و کپی متن قرارداد.
- **مدیریت بندهای قرارداد** — اضافه، ویرایش، حذف و فعال‌سازی/غیرفعال‌سازی
  بندهای شخصی.
- **چک‌لیست‌های تعاملی** برای فروشنده و خریدار + **چک‌لیست طلایی** قبل از
  خرید با نوار پیشرفت.
- **مدل ذخیره‌سازی محلی** — قراردادها، بندها، چک‌لیست‌ها و پیشنهادها روی
  دستگاه نگهداری می‌شوند و با خروج از اپ از دست نمی‌روند.
- **حالت تاریک / روشن** با حفظ انتخاب.
- **حساب کاربری** (Supabase Auth) — ورود/ثبت‌نام با ایمیل و ورود با گوگل
  (capabilityهای آنلاین آینده). بخش‌های آفلاین بدون ورود هم همیشه فعال
  هستند.

## technology stack

- Flutter / Dart
- [pdf](https://pub.dev/packages/pdf) + [printing](https://pub.dev/packages/printing)
  برای تولید و اشتراک‌گذاری PDF
- [shared_preferences](https://pub.dev/packages/shared_preferences) برای
  ذخیره‌سازی محلی
- [app_links](https://pub.dev/packages/app_links) +
  [url_launcher](https://pub.dev/packages/url_launcher) برای جریان OAuth
- [http](https://pub.dev/packages/http) برای کلاینت Supabase Auth (سازگار با
  وب و موبایل)

## راه‌اندازی و توسعه

```bash
flutter pub get
flutter run            # اجرای اپ در device/emulator
flutter test           # اجرای تست‌ها
flutter analyze        # بررسی lint و compile
flutter build apk      # ساخت пакет Android
flutter build web      # ساخت وب (PWA)
```

### ساخت و انتشار وب (GitHub Pages)

کانتنر `.github/workflows/deploy-web.yml` وب را به‌صورت خودکار روی GitHub
Pages publish می‌کند. (یک workflowِ CIِ مجزا — شامل `flutter analyze`،
`flutter test` و build وب — قابل اضافه‌کردن در `.github/workflows/ci.yml` است.)

## ساختار پروژه

```
lib/
  main.dart                 # app shell، ویزارد قرارداد، امضا،预览
  auth_page.dart            # صفحه حساب کاربری
  auth/
    supabase_auth.dart      # کلاینت Auth با sessش ماندگار + refresh
    oauth_controller.dart   # جریان OAuth گوگل (deep-link)
  pdf_export.dart           # تولید PDF
  education_page.dart       # آموزش اصالت و سلامت
  about_page.dart           # درباره و تماس
  data/legal_data.dart      # داده‌های قانونی و defaultها
  persistence/app_store.dart# ذخیره‌سازی محلی
  theme/app_theme.dart      # سیستم طراحی
  widgets/                  # ویجت‌های اصلی
test/
  widget_test.dart          # تست UI
  pure_functions_test.dart  # تست تابع‌های pure
```

## حریم خصوصی

اپ کاملاً offline عمل می‌کند و **هیچ اطلاعاتی از فرم‌ها، امضاهای لمسی یا
متن قرارداد به سرور ارسال نمی‌شود**. حساب کاربری تنها زمانی که شما
ورود کنید، با سرور Supabase ارتباط برقرار می‌کند. برای اطلاعات بیشتر
به [PRIVACY_POLICY.md](./PRIVACY_POLICY.md) مراجعه کنید.

## نکات حقوقی

متن قولنامه صرفاً جنبه **نمونه و کمکی** دارد. پیش از امضای نهایی و پرداخت
وجه، حتماً استعلام‌های رسمی و بررسی حقوقی معامله را انجام دهید.
