import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:gholnameh_man/main.dart';

void main() {
  group('toJalaliDateString', () {
    test('نتایج را در قالب YYYY/MM/DD retour می‌کند', () {
      final d = DateTime.utc(2024, 6, 15);
      expect(toJalaliDateString(d), matches(RegExp(r'^\d{4}/\d{2}/\d{2}$')));
    });

    test('تاریخ‌های متضاد را به‌صورت وفادار و Monotonic تبدیل می‌کند', () {
      final early = toJalaliDateString(DateTime.utc(2019, 1, 1));
      final later = toJalaliDateString(DateTime.utc(2026, 1, 1));
      expect(early.compareTo(later), isLessThan(0));
    });

    test('برای زمان‌های مختلف با formatِ درست دست می‌یابد', () {
      for (var i = 1; i <= 12; i++) {
        final d = DateTime.utc(2025, i, 15);
        expect(toJalaliDateString(d), matches(RegExp(r'^\d{4}/\d{2}/\d{2}$')));
      }
    });
  });

  group('ThousandsSeparatorInputFormatter', () {
    final formatter = ThousandsSeparatorInputFormatter();

    TextEditingValue _format(String newText, int cursor) {
      return formatter.formatEditUpdate(
        const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        ),
        TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: cursor),
        ),
      );
    }

    test('اعداد را با کمما جدا می‌کند', () {
      expect(_format('1234567', 7).text, '1,234,567');
      expect(_format('1234', 4).text, '1,234');
      expect(_format('12', 2).text, '12');
      expect(_format('123', 3).text, '123');
    });

    test('حرف و علامت را حذف می‌کند', () {
      expect(_format('1a2b3c4', 7).text, '1,234');
    });

    test('خالی می‌ماند اگر هیچ اعدادی نباشد', () {
      expect(_format('', 0).text, '');
      expect(_format('abc', 3).text, '');
    });
  });
}
