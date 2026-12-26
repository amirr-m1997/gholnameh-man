/// تنظیمات اتصال به بک‌اند Supabase پروژه «قولنامه من».
///
/// ⚠️ نکات امنیتی:
/// - `publishableKey` برای استفاده در سمت کلاینت (اپ/وب) با **فعال بودن
///   Row Level Security (RLS)** امن است. قبل از انتشار واقعی، حتماً در
///   داشبورد Supabase سیاست‌های RLS برای جداول خود فعال کنید؛ در غیر این
///   صورت هر کسی با این کلید می‌تواند جدول را读写 کند.
/// - کلید `sb_secret_...` را هرگز در سورس کد قرار ندهید.
/// - این فایل در کالای‌های وب قابل خواندن است؛ بنابرایناکثر configured must
///   public باشد. از آن فقط برای Auth و (در آینده) callsِ پورش استفاده می‌شود.
///
/// برای کامل‌شدن ورود با گوگل، در داشبورد Supabase (Authentication → Providers
/// → Google) و بخش URL Configuration، این Redirect URLها را اضافه کنید:
///   - موبایل:   `gholnamehman://auth`
///   - وب:        originِ اپ (مثلاً `https://<your-host>/gholnameh-man/`)
abstract final class SupabaseConfig {
  static const String url = 'https://cnoqcslisvppvtecqtxc.supabase.co';
  static const String publishableKey =
      'sb_publishable_9OdnrUKFKs9SFY5EdGctKA_DT-1bFux';
}
