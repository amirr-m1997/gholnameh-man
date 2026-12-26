import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gholnameh_man/main.dart';
import 'package:gholnameh_man/persistence/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    // این اپ در initState از AppStore می‌خواند؛ پس必须先 init کنیم.
    SharedPreferences.setMockInitialValues(const {});
    await AppStore.init();
  });

  testWidgets('اپ با موفقیت ساخته می‌شود و هدر را نمایش می‌دهد',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ContractApp());
    await tester.pumpAndSettle();

    expect(find.text('قولنامه من'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('تغییر تب به چک‌لیست نمایش صفحه‌ی چک‌لیست را می‌دهد',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ContractApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('چک‌لیست'));
    await tester.pumpAndSettle();

    expect(find.text('چک‌لیست معامله'), findsOneWidget);
  });

  testWidgets('تغییر تب به بندها نمایش مدیریت بندها را می‌دهد',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ContractApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('بندها'));
    await tester.pumpAndSettle();

    expect(find.text('مدیریت بندهای مبایعه‌نامه'), findsOneWidget);
  });
}
