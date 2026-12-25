/// تنظیمات اتصال به بک‌اند Supabase پروژه «قولنامه من».
///
/// نکته امنیتی: کلید `publishableKey` برای استفاده در سمت کلاینت (اپ/وب)
/// با فعال بودن Row Level Security (RLS) امن است.
/// هرگز کلید `sb_secret_...` را در سورس کد قرار ندهید.
abstract final class SupabaseConfig {
  static const String url = 'https://cnoqcslisvppvtecqtxc.supabase.co';
  static const String publishableKey =
      'sb_publishable_9OdnrUKFKs9SFY5EdGctKA_DT-1bFux';
}
