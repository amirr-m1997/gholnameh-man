import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/legal_data.dart';

/// ذخیره‌سازی محلی تمام داده‌های آب مِنْ در یک لایه واحد.
///
/// همه اطلاعات در `SharedPreferences` نگهداری می‌شوند و **هیچ‌وجهی به
/// سرور ارسال نمی‌شوند** — مطابق با دمای اپ مبنی بر انجام کامل مالت.
abstract final class AppStore {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    final p = _prefs;
    if (p == null) {
      throw StateError('AppStore.init() رو قبل از استفاده از store صدا نکرده‌اید.');
    }
    return p;
  }

  // ───────────────────────────────────────────────
  // تم
  // ───────────────────────────────────────────────
  static bool get themeIsDark => prefs.getBool('theme_dark') ?? false;

  static Future<void> setThemeDark(bool value) async {
    await prefs.setBool('theme_dark', value);
  }

  // ───────────────────────────────────────────────
  // سريال دستگاه (۴ رقم) — برای شماره‌ی قرارداد
  // ───────────────────────────────────────────────
  static String get deviceSerial {
    final existing = prefs.getString('device_serial');
    if (existing != null && existing.length == 4) return existing;
    final serial = Random().nextInt(10000).toString().padLeft(4, '0');
    prefs.setString('device_serial', serial);
    return serial;
  }

  // ───────────────────────────────────────────────
  // بندهای قرارداد (personalized)
  // ───────────────────────────────────────────────
  static List<ContractClause> loadClauses() {
    final raw = prefs.getString('clauses_json');
    if (raw == null || raw.isEmpty) return createDefaultClauses();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) {
          final m = e as Map<String, dynamic>;
          return ContractClause(
            id: m['id'] as String,
            title: m['title'] as String,
            body: m['body'] as String,
            enabled: (m['enabled'] as bool?) ?? true,
          );
        })
        .toList();
  }

  static Future<void> saveClauses(List<ContractClause> clauses) async {
    final list = clauses
        .map((c) => {
              'id': c.id,
              'title': c.title,
              'body': c.body,
              'enabled': c.enabled,
            })
        .toList();
    await prefs.setString('clauses_json', jsonEncode(list));
  }

  // ───────────────────────────────────────────────
  // چک‌لیست‌ها (فروشنده / خریدار / طلایی)
  // ───────────────────────────────────────────────
  static List<ChecklistItem> loadChecklist(String key, List<ChecklistItem> fallback) {
    final raw = prefs.getString('checklist_$key');
    if (raw == null || raw.isEmpty) return fallback;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) {
          final m = e as Map<String, dynamic>;
          return ChecklistItem(
            id: m['id'] as String,
            text: m['text'] as String,
            checked: (m['checked'] as bool?) ?? false,
          );
        })
        .toList();
  }

  static Future<void> saveChecklist(
    String key,
    List<ChecklistItem> items,
  ) async {
    final list = items
        .map((e) => {
              'id': e.id,
              'text': e.text,
              'checked': e.checked,
            })
        .toList();
    await prefs.setString('checklist_$key', jsonEncode(list));
  }

  // ───────────────────────────────────────────────
  // پیشنهادات کاربران
  // ───────────────────────────────────────────────
  static List<UserSuggestion> loadSuggestions() {
    final raw = prefs.getString('suggestions_json');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) {
          final m = e as Map<String, dynamic>;
          return UserSuggestion(
            category: m['category'] as String,
            text: m['text'] as String,
            createdAt: DateTime.parse(m['createdAt'] as String),
          );
        })
        .toList()
        .reversed
        .toList();
  }

  static Future<void> saveSuggestions(List<UserSuggestion> suggestions) async {
    final list = suggestions
        .map((s) => {
              'category': s.category,
              'text': s.text,
              'createdAt': s.createdAt.toIso8601String(),
            })
        .toList();
    await prefs.setString('suggestions_json', jsonEncode(list));
  }

  // ───────────────────────────────────────────────
  // قراردادهای ذخیره‌شده
  // هر قرارداد زیر key `contract:<id>` و یک فهرست `contract_ids` نگهداری می‌شود.
  // ───────────────────────────────────────────────
  static List<SavedContractMeta> loadContractMetas() {
    final ids = prefs.getStringList('contract_ids') ?? [];
    final metas = <SavedContractMeta>[];
    for (final id in ids) {
      final title = prefs.getString('contract_title_$id') ?? 'قرارداد';
      final savedAt = prefs.getString('contract_date_$id');
      metas.add(SavedContractMeta(
        id: id,
        title: title,
        savedAt: savedAt != null ? DateTime.parse(savedAt) : DateTime.now(),
      ));
    }
    return metas.reversed.toList();
  }

  static Map<String, dynamic> loadContract(String id) {
    final raw = prefs.getString('contract:$id');
    if (raw == null || raw.isEmpty) return const {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> saveContract(
    String id,
    Map<String, dynamic> data,
    String title,
  ) async {
    await prefs.setString('contract:$id', jsonEncode(data));
    await prefs.setString('contract_title_$id', title);
    await prefs.setString('contract_date_$id', DateTime.now().toIso8601String());
    final ids = prefs.getStringList('contract_ids') ?? [];
    if (!ids.contains(id)) {
      ids.add(id);
      await prefs.setStringList('contract_ids', ids);
    }
  }

  static Future<void> deleteContract(String id) async {
    await prefs.remove('contract:$id');
    await prefs.remove('contract_title_$id');
    await prefs.remove('contract_date_$id');
    final ids = prefs.getStringList('contract_ids') ?? [];
    ids.remove(id);
    await prefs.setStringList('contract_ids', ids);
  }

  // ───────────────────────────────────────────────
  // sessش auth (token + ایمیل)
  // ───────────────────────────────────────────────
  static Future<void> saveSession({
    required String? accessToken,
    required String? refreshToken,
    required String? email,
    required DateTime? expiresAt,
    required String? provider,
  }) async {
    await prefs.setString('auth_access_token', accessToken ?? '');
    await prefs.setString('auth_refresh_token', refreshToken ?? '');
    await prefs.setString('auth_email', email ?? '');
    await prefs.setString(
      'auth_expires_at',
      expiresAt?.toIso8601String() ?? '',
    );
    await prefs.setString('auth_provider', provider ?? '');
  }

  static ({
    String accessToken,
    String refreshToken,
    String email,
    DateTime? expiresAt,
    String provider,
  }) loadSession() {
    return (
      accessToken: prefs.getString('auth_access_token') ?? '',
      refreshToken: prefs.getString('auth_refresh_token') ?? '',
      email: prefs.getString('auth_email') ?? '',
      expiresAt: DateTime.tryParse(prefs.getString('auth_expires_at') ?? ''),
      provider: prefs.getString('auth_provider') ?? '',
    );
  }

  static Future<void> clearSession() async {
    await prefs.remove('auth_access_token');
    await prefs.remove('auth_refresh_token');
    await prefs.remove('auth_email');
    await prefs.remove('auth_expires_at');
    await prefs.remove('auth_provider');
  }

  // ───────────────────────────────────────────────
  // پروفایل کاربر (مربوط به هر ایمیل لاگین‌شده)
  // ───────────────────────────────────────────────
  static String _profileKey(String email) =>
      'profile_' + email.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_');

  static ProfileData? loadProfile(String email) {
    final raw = prefs.getString(_profileKey(email));
    if (raw == null || raw.isEmpty) return null;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return ProfileData.fromJson(m);
  }

  static Future<void> saveProfile(String email, ProfileData profile) async {
    await prefs.setString(_profileKey(email), jsonEncode(profile.toJson()));
  }
}

/// اطلاعات پروفایل کاربر (قابليت‌های آنلاین). اطلاعات اجباری نیستند.
class ProfileData {
  final String name;
  final String father;
  final String nationalId;
  final String idNo;
  final String phone;
  final String address;

  /// نقش در معاملات: 'خریدار' | 'فروشنده' | 'هیچکدام'
  final String role;

  const ProfileData({
    required this.name,
    required this.father,
    required this.nationalId,
    required this.idNo,
    required this.phone,
    required this.address,
    this.role = 'هیچکدام',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'father': father,
        'nationalId': nationalId,
        'idNo': idNo,
        'phone': phone,
        'address': address,
        'role': role,
      };

  factory ProfileData.fromJson(Map<String, dynamic> m) => ProfileData(
        name: m['name'] as String? ?? '',
        father: m['father'] as String? ?? '',
        nationalId: m['nationalId'] as String? ?? '',
        idNo: m['idNo'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        address: m['address'] as String? ?? '',
        role: m['role'] as String? ?? 'هیچکدام',
      );

  /// آیا پروفایل اطلاعات فيلدهای اصلی را دارد (برای پیش‌پرروش).
  bool get isFilled => name.trim().isNotEmpty;
}

/// اطلاعات خلاصه‌ای از یک قرارداد ذخیره‌شده برای نمایش در فهرست.
class SavedContractMeta {
  final String id;
  final String title;
  final DateTime savedAt;

  const SavedContractMeta({
    required this.id,
    required this.title,
    required this.savedAt,
  });
}
