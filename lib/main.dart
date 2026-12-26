import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'about_page.dart';
import 'auth_page.dart';
import 'data/legal_data.dart';
import 'education_page.dart';
import 'pdf_export.dart';
import 'theme/app_theme.dart';
import 'widgets/app_widgets.dart';
import 'widgets/design_system.dart';

void main() {
  runApp(const ContractApp());
}

class ContractApp extends StatefulWidget {
  const ContractApp({super.key});

  @override
  State<ContractApp> createState() => _ContractAppState();
}

class _ContractAppState extends State<ContractApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'قولنامه من',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: MainShell(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const MainShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  final List<ContractClause> _clauses = createDefaultClauses();
  final List<ChecklistItem> _sellerChecklist = createDefaultSellerChecklist();
  final List<ChecklistItem> _buyerChecklist = createDefaultBuyerChecklist();
  final List<ChecklistItem> _goldenChecklist =
      createGoldenPrePurchaseChecklist();
  final List<UserSuggestion> _suggestions = [];

  @override
  Widget build(BuildContext context) {
    final pages = [
      ContractFormPage(
        clauses: _clauses,
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
      ),
      ClausesManagerPage(
        clauses: _clauses,
        onChanged: () => setState(() {}),
      ),
      ChecklistPage(
        sellerItems: _sellerChecklist,
        buyerItems: _buyerChecklist,
        onChanged: () => setState(() {}),
      ),
      LawsAndFeedbackPage(
        suggestions: _suggestions,
        onAddSuggestion: (s) => setState(() => _suggestions.insert(0, s)),
      ),
      EducationPage(
        goldenItems: _goldenChecklist,
        onChanged: () => setState(() {}),
      ),
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            boxShadow: AppShadows.glassBar(isDark),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: (isDark
                          ? const Color(0xFF13181D)
                          : Colors.white)
                      .withValues(alpha: isDark ? 0.72 : 0.78),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.white.withValues(alpha: 0.9),
                    width: 1,
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (i) {
                    HapticFeedback.selectionClick();
                    setState(() => _tabIndex = i);
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.description_outlined),
                      selectedIcon: Icon(Icons.description),
                      label: 'مبایعه‌نامه',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.edit_note_outlined),
                      selectedIcon: Icon(Icons.edit_note),
                      label: 'بندها',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist),
                      label: 'چک‌لیست',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.gavel_outlined),
                      selectedIcon: Icon(Icons.gavel),
                      label: 'قوانین',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.school_outlined),
                      selectedIcon: Icon(Icons.school),
                      label: 'آموزش',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────
// تب ۱: فرم تنظیم مبایعه‌نامه + امضاهای لمسی + خروجی PDF
// ───────────────────────────────────────────────────────────────

class ContractFormPage extends StatefulWidget {
  final List<ContractClause> clauses;
  final bool isDark;
  final VoidCallback onToggleTheme;

  const ContractFormPage({
    super.key,
    required this.clauses,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<ContractFormPage> createState() => _ContractFormPageState();
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buf.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(',');
      }
    }
    final formatted = buf.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// تبدیل تاریخ میلادی به شمسی (بدون نیاز به پکیج خارجی)
String toJalaliDateString(DateTime dt) {
  int gy = dt.year;
  int gm = dt.month;
  int gd = dt.day;
  const gdm = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  int gy2 = (gm > 2) ? (gy + 1) : gy;
  int days = 355666 +
      (365 * gy) +
      ((gy2 + 3) ~/ 4) -
      ((gy2 + 99) ~/ 100) +
      ((gy2 + 399) ~/ 400) +
      gd +
      gdm[gm - 1];
  int jy = -1595 + (33 * (days ~/ 12053));
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  int jm = (days < 186) ? 1 + (days ~/ 31) : 7 + ((days - 186) ~/ 30);
  int jd = 1 + ((days < 186) ? (days % 31) : ((days - 186) % 30));
  final mm = jm.toString().padLeft(2, '0');
  final dd = jd.toString().padLeft(2, '0');
  return '$jy/$mm/$dd';
}

/// مدل نگهداری اطلاعات هر فقره چک در قرارداد
class ChequeItem {
  final TextEditingController sayadiNo = TextEditingController();
  final TextEditingController issuerName = TextEditingController();
  final TextEditingController bankName = TextEditingController();
  final TextEditingController amount = TextEditingController();
  final TextEditingController dueDate = TextEditingController();

  void dispose() {
    sayadiNo.dispose();
    issuerName.dispose();
    bankName.dispose();
    amount.dispose();
    dueDate.dispose();
  }
}

class _ContractFormPageState extends State<ContractFormPage> {
  bool _showHome = true;
  bool _isSigning = false;
  int _currentStep = 0;
  String _vehicleCategory = 'خودرو';
  String _currency = 'تومان';
  String _plateType = 'ملی';
  String _docStatus = 'سند آزاد (بدون رهن)';
  bool _isInstallment = false;
  bool _docStaysMortgaged = false;
  final List<ChequeItem> _cheques = [];

  final _plateLeft2 = TextEditingController();
  final _plateLetter = TextEditingController();
  final _plateRight3 = TextEditingController();
  final _plateIran2 = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final jalali = toJalaliDateString(now);
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final deviceTag = (now.millisecondsSinceEpoch % 10000)
        .toString()
        .padLeft(4, '0');
    _contractDate.text = jalali;
    _signDate.text = jalali;
    _contractNo.text = '${jalali.replaceAll('/', '')}-$hh$mm-$deviceTag';
  }

  final _contractNo = TextEditingController();
  final _contractDate = TextEditingController();
  final _contractPlace = TextEditingController();

  final _galleryName = TextEditingController();
  final _galleryLicenseNo = TextEditingController();
  final _galleryPhone = TextEditingController();
  final _galleryAddress = TextEditingController();

  final _cancellationTerms = TextEditingController();
  final _transferCostsNote = TextEditingController();
  final _notaryOffice = TextEditingController();
  final _ownershipTransferMethod = TextEditingController();
  final _otherAgreements = TextEditingController();
  final _disputeResolution = TextEditingController(
    text: 'مراجع قضایی صالح محل تنظیم قرارداد',
  );

  final _sellerName = TextEditingController();
  final _sellerFather = TextEditingController();
  final _sellerNationalId = TextEditingController();
  final _sellerIdNo = TextEditingController();
  final _sellerPhone = TextEditingController();
  final _sellerAddress = TextEditingController();

  final _buyerName = TextEditingController();
  final _buyerFather = TextEditingController();
  final _buyerNationalId = TextEditingController();
  final _buyerIdNo = TextEditingController();
  final _buyerPhone = TextEditingController();
  final _buyerAddress = TextEditingController();

  final _vehicleType = TextEditingController();
  final _vehicleModelYear = TextEditingController();
  final _vehicleColor = TextEditingController();
  final _plateNo = TextEditingController();
  final _engineNo = TextEditingController();
  final _chassisNo = TextEditingController();
  final _docNo = TextEditingController();
  final _mileage = TextEditingController();

  final _totalPrice = TextEditingController();
  final _totalPriceWords = TextEditingController();
  final _prepayment = TextEditingController();
  final _secondPayment = TextEditingController();
  final _secondPaymentDate = TextEditingController();
  final _remainingPayment = TextEditingController();

  final _deliveryDate = TextEditingController();
  final _deliveryTime = TextEditingController();
  final _deliveryPlace = TextEditingController();
  final _vehicleCondition = TextEditingController();
  final _transferDate = TextEditingController();
  final _transferCostBy = TextEditingController(text: 'خریدار');
  final _penaltyAmount = TextEditingController();

  final _witness1Name = TextEditingController();
  final _witness1NationalId = TextEditingController();
  final _witness2Name = TextEditingController();
  final _witness2NationalId = TextEditingController();
  final _signDate = TextEditingController();

  final List<List<Offset>> _sellerSignature = [];
  final List<List<Offset>> _buyerSignature = [];
  final List<List<Offset>> _witness1Signature = [];
  final List<List<Offset>> _witness2Signature = [];

  @override
  void dispose() {
    for (final c in [
      _contractNo,
      _contractDate,
      _contractPlace,
      _galleryName,
      _galleryLicenseNo,
      _galleryPhone,
      _galleryAddress,
      _cancellationTerms,
      _transferCostsNote,
      _notaryOffice,
      _ownershipTransferMethod,
      _otherAgreements,
      _disputeResolution,
      _sellerName,
      _sellerFather,
      _sellerNationalId,
      _sellerIdNo,
      _sellerPhone,
      _sellerAddress,
      _buyerName,
      _buyerFather,
      _buyerNationalId,
      _buyerIdNo,
      _buyerPhone,
      _buyerAddress,
      _vehicleType,
      _vehicleModelYear,
      _vehicleColor,
      _plateNo,
      _plateLeft2,
      _plateLetter,
      _plateRight3,
      _plateIran2,
      _engineNo,
      _chassisNo,
      _docNo,
      _mileage,
      _totalPrice,
      _totalPriceWords,
      _prepayment,
      _secondPayment,
      _secondPaymentDate,
      _remainingPayment,
      _deliveryDate,
      _deliveryTime,
      _deliveryPlace,
      _vehicleCondition,
      _transferDate,
      _transferCostBy,
      _penaltyAmount,
      _witness1Name,
      _witness1NationalId,
      _witness2Name,
      _witness2NationalId,
      _signDate,
    ]) {
      c.dispose();
    }
    for (final ch in _cheques) {
      ch.dispose();
    }
    super.dispose();
  }

  String _val(TextEditingController c,
      [String fallback = '........................']) {
    final t = c.text.trim();
    return t.isEmpty ? fallback : t;
  }

  String _buildContractText() {
    final v = _vehicleCategory;
    final activeClauses = widget.clauses.where((c) => c.enabled).toList();
    final clauseBuffer = StringBuffer();
    int subNum = 3;
    for (final clause in activeClauses) {
      clauseBuffer.writeln('۸-$subNum ${clause.title}: ${clause.body}');
      subNum++;
    }

    return '''
ماده ۱ - مشخصات طرفین قرارداد
۱-۱ فروشنده: ${_val(_sellerName)}، فرزند ${_val(_sellerFather)}، به کد ملی ${_val(_sellerNationalId)}، شماره شناسنامه ${_val(_sellerIdNo)}، شماره تماس ${_val(_sellerPhone)}، به نشانی ${_val(_sellerAddress)} که از این پس فروشنده نامیده می‌شود.
۱-۲ خریدار: ${_val(_buyerName)}، فرزند ${_val(_buyerFather)}، به کد ملی ${_val(_buyerNationalId)}، شماره شناسنامه ${_val(_buyerIdNo)}، شماره تماس ${_val(_buyerPhone)}، به نشانی ${_val(_buyerAddress)} که از این پس خریدار نامیده می‌شود.

ماده ۲ - موضوع و مشخصات $v مورد معامله
عبارت است از انتقال یک دستگاه $v از نوع ${_val(_vehicleType)}، مدل و سال ساخت ${_val(_vehicleModelYear)}، رنگ ${_val(_vehicleColor)}، به شماره شاسی (VIN) ${_val(_chassisNo)}، شماره موتور ${_val(_engineNo)}، شماره پلاک انتظامی ${_val(_plateNo)}، شماره سند/برگ سبز ${_val(_docNo)} و میزان کارکرد ${_val(_mileage)} کیلومتر، با تمام متعلقات و منصوبات منصوبه و غیرمنصوبه در آن.

ماده ۳ - بهای $v و شرایط پرداخت
کل بهای $v عبارت است از مبلغ ${_val(_totalPrice)} $_currency به حروف ${_val(_totalPriceWords)}.
وضعیت سند: $_docStatus${_isInstallment ? ' | نوع معامله: اقساطی' : ''}${_isInstallment && _docStaysMortgaged ? ' (سند تا تسویه کامل در رهن باقی می‌ماند)' : ''}.
مبلغ پیش‌پرداخت/بیعانه ${_val(_prepayment)} $_currency در زمان امضای قرارداد پرداخت گردید. مبلغ پرداخت دوم ${_val(_secondPayment)} $_currency در تاریخ ${_val(_secondPaymentDate)} تعیین شد. مبلغ تسویه نهایی ${_val(_remainingPayment)} $_currency هم‌زمان با تحویل $v و انجام مراحل انتقال مالکیت/تعویض پلاک پرداخت می‌گردد.
${_cheques.isEmpty ? '' : 'مشخصات چک‌های تحویلی:\n' + _cheques.asMap().entries.map((e) {
      final i = e.key + 1;
      final c = e.value;
      return 'چک $i: شماره/صیادی ${_val(c.sayadiNo)} | صادرکننده: ${_val(c.issuerName)} | بانک: ${_val(c.bankName)} | مبلغ: ${_val(c.amount)} $_currency | سررسید: ${_val(c.dueDate)}';
    }).join('\n')}
۳-۱ در صورت نیاز برای احراز اصالت و صحت چک یا حواله، طرفین معامله نسبت به استعلام رسمی اقدام می‌نمایند.
۳-۲ خریدار تا زمان تسویه کل بهای معامله هیچ حقی نسبت به درخواست انتقال قطعی سند ندارد و در صورت تاخیر یا عدم ایفای تعهد، طرف متخلف ملزم به جبران خسارت قراردادی می‌باشد.

ماده ۴ - شرایط فسخ قرارداد
در صورت فسخ معامله، فرد خاطی موظف است مبلغ ${_val(_penaltyAmount)} $_currency به‌عنوان وجه التزام و خسارت به طرف مقابل بپردازد. عدم پرداخت ثمن قرارداد توسط خریدار به‌صورت کامل در حکم فسخ بوده و علاوه بر جبران خسارت از سوی متخلف، ثمن و مورد معامله مسترد می‌گردد.
${_cancellationTerms.text.trim().isEmpty ? '' : 'توضیحات تکمیلی فسخ: ${_cancellationTerms.text.trim()}'}

ماده ۵ - مسئول هزینه‌های نقل و انتقال و خلافی
هزینه خلافی، عوارض شهرداری و مالیات نقل و انتقال بر عهده فروشنده (یا مطابق توافق طرفین) و هزینه‌های قانونی انتقال و تعویض پلاک بر عهده ${_val(_transferCostBy)} می‌باشد.
${_transferCostsNote.text.trim().isEmpty ? '' : 'توضیحات هزینه‌ها: ${_transferCostsNote.text.trim()}'}

ماده ۶ - نحوه انتقال مالکیت
نحوه انتقال مالکیت با همراهی طرفین در مرکز تعویض پلاک و دفترخانه اسناد رسمی (${_val(_notaryOffice, _val(_contractPlace))}) مورخ ${_val(_transferDate, '......... / ......... / ..........')} انجام می‌شود.
${_ownershipTransferMethod.text.trim().isEmpty ? '' : 'جزئیات انتقال سند/وکالت: ${_ownershipTransferMethod.text.trim()}'}
۶-۱ فروشنده متعهد گردید سند رسمی را به نام خریدار یا هرکس که خریدار معرفی نماید انتقال دهد.
۶-۲ در صورت عدم حضور هر یک از طرفین برای تنظیم سند یا تعویض پلاک، یا عدم ارائه مستندات لازم از طرف فروشنده و یا عدم پرداخت مابقی ثمن توسط خریدار، شخص متخلف مکلف به پرداخت خسارت مندرج در ماده ۴ می‌باشد.

ماده ۷ - تحویل $v مورد معامله
$v مورد معامله با تمام لوازم موجود، اسناد و مدارک و از حیث ما و کیفاً به‌صورت کامل به رویت و آگاهی خریدار رسیده و با وضعیت اعلام‌شده (${_val(_vehicleCondition, 'مطابق رویت و کارشناسی خریدار')})، در تاریخ ${_val(_deliveryDate, '......... / ......... / ..........')} ساعت ${_val(_deliveryTime)} در محل ${_val(_deliveryPlace)} تحویل می‌گردد.

ماده ۸ - شرایط انجام معامله
۸-۱ مسئولیت انجام معامله از هر حیث و جهت با متعاملین است. فروشنده با علم و اقرار به مالکیت مورد معامله، مسئولیت کشف فساد در آن را پذیرفته و خریدار نیز با قبول مالکیت وی و آگاهی کامل از خصوصیات و مشخصات فنی و حقوقی مورد معامله، این سند را امضا نمودند.
۸-۲ فروشنده مکلف است قبل از تاریخ تنظیم سند رسمی، کلیه اسناد و مدارک لازم را تهیه و جهت انتقال ارائه نماید به‌طوری که در روز تنظیم سند هیچ‌گونه مانعی وجود نداشته باشد.
${clauseBuffer.toString().trimRight()}
${_otherAgreements.text.trim().isEmpty ? '' : '\nسایر توافقات حین معامله:\n${_otherAgreements.text.trim()}'}

مرجع حل اختلاف: ${_val(_disputeResolution, 'مراجع قضایی صالح محل تنظیم قرارداد')}
مشخصات نمایشگاه/دفتر تنظیم: ${_val(_galleryName)}   پروانه صنفی: ${_val(_galleryLicenseNo)}   تلفن: ${_val(_galleryPhone)}
نشانی نمایشگاه: ${_val(_galleryAddress)}
تاریخ تنظیم: ${_val(_contractDate, '......... / ......... / ..........')}   |   شماره قرارداد: ${_val(_contractNo)}   |   محل تنظیم: ${_val(_contractPlace)}
شهود معامله: ۱) ${_val(_witness1Name)} (کد ملی: ${_val(_witness1NationalId)})   ۲) ${_val(_witness2Name)} (کد ملی: ${_val(_witness2NationalId)})
تاریخ امضای قرارداد: ${_val(_signDate, '......... / ......... / ..........')}
''';
  }

  void _openPreview() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContractPreviewPage(
          title: 'مبایعه‌نامه فروش $_vehicleCategory',
          contractText: _buildContractText(),
          signatures: [
            PdfSignatureData(
              role: 'فروشنده',
              name: _val(_sellerName, '—'),
              strokes: _sellerSignature,
            ),
            PdfSignatureData(
              role: 'خریدار',
              name: _val(_buyerName, '—'),
              strokes: _buyerSignature,
            ),
            PdfSignatureData(
              role: 'شاهد اول',
              name: _val(_witness1Name, '—'),
              strokes: _witness1Signature,
            ),
            PdfSignatureData(
              role: 'شاهد دوم',
              name: _val(_witness2Name, '—'),
              strokes: _witness2Signature,
            ),
          ],
        ),
      ),
    );
  }

  void _syncNationalPlate() {
    if (_plateType == 'ملی') {
      final parts = [
        _plateLeft2.text.trim(),
        _plateLetter.text.trim(),
        _plateRight3.text.trim(),
      ].where((e) => e.isNotEmpty).join(' ');
      final iran = _plateIran2.text.trim();
      _plateNo.text = iran.isEmpty ? parts : '$parts - ایران $iran';
    }
  }

  Widget _buildPlateSelector() {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'نوع و شماره پلاک انتظامی',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: ['ملی', 'موقت', 'مناطق آزاد'].map((type) {
              return ChoiceChip(
                label: Text('پلاک $type'),
                selected: _plateType == type,
                onSelected: (_) {
                  setState(() {
                    _plateType = type;
                    if (type == 'ملی') {
                      _syncNationalPlate();
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_plateType == 'ملی')
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.black87, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B3B8C),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'I.R.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'IRAN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _plateLeft2,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 2,
                        onChanged: (_) => _syncNationalPlate(),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '۱۲',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _plateLetter,
                        textAlign: TextAlign.center,
                        maxLength: 2,
                        onChanged: (_) => _syncNationalPlate(),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: 'ب',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _plateRight3,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        onChanged: (_) => _syncNationalPlate(),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '۳۴۵',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(width: 1.2, height: 42, color: Colors.black54),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 58,
                      child: Column(
                        children: [
                          const Text(
                            'ایران',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          TextField(
                            controller: _plateIran2,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            onChanged: (_) => _syncNationalPlate(),
                            decoration: const InputDecoration(
                              counterText: '',
                              hintText: '۱۵',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: _plateType == 'موقت'
                    ? const Color(0xFFFFF8E1)
                    : colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _plateType == 'موقت'
                      ? AppTheme.accentAmber
                      : colorScheme.primary,
                  width: 1.3,
                ),
              ),
              child: TextField(
                controller: _plateNo,
                decoration: InputDecoration(
                  labelText: _plateType == 'موقت'
                      ? 'شماره پلاک موقت (مثال: گ-۱۲۳۴۵)'
                      : 'شماره پلاک منطقه آزاد (نام منطقه + عدد)',
                  hintText: _plateType == 'موقت'
                      ? 'موقت ۵ رقمی'
                      : 'مثال: ارس / انزلی / کیش - ۱۲۳۴۵',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    IconData? icon,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        ),
      ),
    );
  }

  List<Step> _buildSteps() {
    return [
      // ۰: مشخصات عمومی
      Step(
        title: const Text('مشخصات عمومی'),
        isActive: _currentStep >= 0,
        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'خودرو',
                  label: Text('خودرو'),
                  icon: Icon(Icons.directions_car_outlined),
                ),
                ButtonSegment(
                  value: 'موتور',
                  label: Text('موتور'),
                  icon: Icon(Icons.two_wheeler_outlined),
                ),
              ],
              selected: {_vehicleCategory},
              onSelectionChanged: (s) =>
                  setState(() => _vehicleCategory = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            _field(_contractNo, 'شماره قرارداد', icon: Icons.tag),
            _field(_contractDate, 'تاریخ تنظیم',
                hint: 'مثال: 1405/09/28', icon: Icons.calendar_today_outlined),
            _field(_contractPlace, 'محل تنظیم قرارداد',
                icon: Icons.location_on_outlined),
          ],
        ),
      ),
      // ۱: مشخصات نمایشگاه اتومبیل
      Step(
        title: const Text('مشخصات نمایشگاه اتومبیل'),
        isActive: _currentStep >= 1,
        state: _currentStep > 1 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            _field(_galleryName, 'نام نمایشگاه / بنگاه اتومبیل',
                icon: Icons.storefront_outlined),
            _field(_galleryLicenseNo, 'شماره پروانه کسب / کد صنفی',
                icon: Icons.verified_outlined),
            _field(_galleryPhone, 'شماره تماس نمایشگاه',
                keyboardType: TextInputType.phone, icon: Icons.phone_outlined),
            _field(_galleryAddress, 'نشانی نمایشگاه', maxLines: 2),
          ],
        ),
      ),
      // ۲: مشخصات طرفین قرارداد
      Step(
        title: const Text('مشخصات طرفین قرارداد'),
        isActive: _currentStep >= 2,
        state: _currentStep > 2 ? StepState.complete : StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle(title: 'مشخصات فروشنده'),
            const SizedBox(height: AppSpacing.md),
            _field(_sellerName, 'نام و نام خانوادگی فروشنده',
                icon: Icons.person_outline),
            _field(_sellerFather, 'نام پدر'),
            _field(_sellerNationalId, 'شماره ملی فروشنده',
                keyboardType: TextInputType.number,
                icon: Icons.badge_outlined),
            _field(_sellerIdNo, 'شماره شناسنامه فروشنده',
                keyboardType: TextInputType.number),
            _field(_sellerPhone, 'تلفن همراه فروشنده',
                keyboardType: TextInputType.phone,
                icon: Icons.phone_outlined),
            _field(_sellerAddress, 'نشانی فروشنده', maxLines: 2),
            const Divider(height: AppSpacing.xl),
            const SectionTitle(title: 'مشخصات خریدار'),
            const SizedBox(height: AppSpacing.md),
            _field(_buyerName, 'نام و نام خانوادگی خریدار',
                icon: Icons.person_outline),
            _field(_buyerFather, 'نام پدر'),
            _field(_buyerNationalId, 'شماره ملی خریدار',
                keyboardType: TextInputType.number,
                icon: Icons.badge_outlined),
            _field(_buyerIdNo, 'شماره شناسنامه خریدار',
                keyboardType: TextInputType.number),
            _field(_buyerPhone, 'تلفن همراه خریدار',
                keyboardType: TextInputType.phone,
                icon: Icons.phone_outlined),
            _field(_buyerAddress, 'نشانی خریدار', maxLines: 2),
          ],
        ),
      ),
      // ۳: مشخصات خودرو / موتور
      Step(
        title: Text('مشخصات $_vehicleCategory'),
        isActive: _currentStep >= 3,
        state: _currentStep > 3 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            _field(_vehicleType, 'نوع $_vehicleCategory',
                hint: 'مثال: پژو 206 / هوندا کلیک',
                icon: _vehicleCategory == 'خودرو'
                    ? Icons.directions_car_outlined
                    : Icons.two_wheeler_outlined),
            _field(_vehicleModelYear, 'مدل و سال ساخت'),
            _field(_vehicleColor, 'رنگ', icon: Icons.palette_outlined),
            _buildPlateSelector(),
            _field(_engineNo, 'شماره موتور'),
            _field(_chassisNo, 'شماره شاسی (VIN)'),
            _field(_docNo, 'شماره سند یا برگ سبز'),
            _field(
              _mileage,
              'میزان کارکرد (کیلومتر)',
              keyboardType: TextInputType.number,
              icon: Icons.speed_outlined,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
          ],
        ),
      ),
      // ۴: تاریخ مواعد
      Step(
        title: const Text('تاریخ مواعد'),
        isActive: _currentStep >= 4,
        state: _currentStep > 4 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            _field(_deliveryDate, 'تاریخ تحویل $_vehicleCategory',
                hint: 'مثال: 1405/10/01', icon: Icons.calendar_today_outlined),
            _field(_deliveryTime, 'ساعت تحویل',
                hint: 'مثال: 10:00 صبح', icon: Icons.schedule_outlined),
            _field(_deliveryPlace, 'محل تحویل',
                icon: Icons.location_on_outlined),
            _field(_secondPaymentDate, 'تاریخ پرداخت دوم / چک',
                hint: 'مثال: 1405/10/10'),
            _field(_transferDate, 'تاریخ تعویض پلاک / تنظیم سند',
                hint: 'مثال: 1405/10/05'),
            _field(_signDate, 'تاریخ امضای قرارداد',
                hint: 'مثال: 1405/09/28'),
          ],
        ),
      ),
      // ۵: ثمن و شرایط پرداخت
      Step(
        title: const Text('ثمن و شرایط پرداخت'),
        isActive: _currentStep >= 5,
        state: _currentStep > 5 ? StepState.complete : StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('واحد پول: ',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: const Text('تومان'),
                  selected: _currency == 'تومان',
                  onSelected: (_) => setState(() => _currency = 'تومان'),
                ),
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: const Text('ریال'),
                  selected: _currency == 'ریال',
                  onSelected: (_) => setState(() => _currency = 'ریال'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              _totalPrice,
              'کل بهای معامله (به عدد)',
              keyboardType: TextInputType.number,
              icon: Icons.payments_outlined,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            _field(_totalPriceWords, 'کل بهای معامله (به حروف)'),
            _field(
              _prepayment,
              'مبلغ بیعانه / پیش‌پرداخت',
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            _field(
              _secondPayment,
              'مبلغ پرداخت دوم / چک',
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            _field(
              _remainingPayment,
              'مبلغ تسویه نهایی (باقی‌مانده)',
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            const Divider(height: AppSpacing.xl),
            const SectionTitle(title: 'وضعیت سند و اقساط'),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _docStatus,
              decoration: const InputDecoration(
                labelText: 'وضعیت سند وسیله نقلیه',
                prefixIcon: Icon(Icons.description_outlined, size: 20),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'سند آزاد (بدون رهن)',
                  child: Text('سند آزاد (بدون رهن)'),
                ),
                DropdownMenuItem(
                  value: 'در رهن شرکت یا بانک',
                  child: Text('در رهن شرکت یا بانک'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _docStatus = v);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('خرید به‌صورت اقساطی است'),
              value: _isInstallment,
              onChanged: (v) => setState(() {
                _isInstallment = v;
                if (!v) _docStaysMortgaged = false;
              }),
            ),
            if (_isInstallment)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('سند تا تسویه کامل در رهن می‌ماند'),
                value: _docStaysMortgaged,
                onChanged: (v) => setState(() => _docStaysMortgaged = v),
              ),
            const Divider(height: AppSpacing.xl),
            SectionTitle(
              title: 'اطلاعات چک‌ها (${_cheques.length})',
              trailing: TextButton.icon(
                onPressed: () => setState(() => _cheques.add(ChequeItem())),
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('افزودن چک'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (int i = 0; i < _cheques.length; i++)
              GlassCard(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'چک شماره ${i + 1}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        IconButton(
                          tooltip: 'حذف چک',
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            setState(() {
                              _cheques[i].dispose();
                              _cheques.removeAt(i);
                            });
                          },
                        ),
                      ],
                    ),
                    _field(
                      _cheques[i].sayadiNo,
                      'شماره چک / شناسه صیادی',
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      _cheques[i].issuerName,
                      'نام صادرکننده چک',
                    ),
                    _field(
                      _cheques[i].bankName,
                      'نام بانک و شعبه',
                    ),
                    _field(
                      _cheques[i].amount,
                      'مبلغ چک ($_currency)',
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                    ),
                    _field(
                      _cheques[i].dueDate,
                      'تاریخ سررسید چک',
                      hint: 'مثال: 1405/11/15',
                      icon: Icons.calendar_today_outlined,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      // ۶: شرایط فسخ معامله
      Step(
        title: const Text('شرایط فسخ معامله'),
        isActive: _currentStep >= 6,
        state: _currentStep > 6 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            const InfoBanner(
              icon: Icons.warning_amber_outlined,
              isWarning: true,
              text:
                  'مبلغ خسارت و شرایطی را که در صورت فسخ یا انصراف یکی از طرفین باید پرداخت شود مشخص کنید.',
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              _penaltyAmount,
              'مبلغ وجه التزام / خسارت فسخ ($_currency)',
              keyboardType: TextInputType.number,
              icon: Icons.gavel_outlined,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            _field(_cancellationTerms, 'توضیحات و شرایط تکمیلی فسخ',
                hint: 'مثال: عدم پرداخت به‌موقع چک در حکم فسخ است',
                maxLines: 4),
          ],
        ),
      ),
      // ۷: مسئول هزینه‌های نقل و انتقال
      Step(
        title: const Text('مسئول هزینه‌های نقل و انتقال'),
        isActive: _currentStep >= 7,
        state: _currentStep > 7 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: DropdownButtonFormField<String>(
                initialValue: const [
                  'خریدار',
                  'فروشنده',
                  'بالمناصفه (۵۰/۵۰)',
                  'طبق توافق طرفین',
                ].contains(_transferCostBy.text)
                    ? _transferCostBy.text
                    : 'خریدار',
                decoration: const InputDecoration(
                  labelText: 'هزینه‌های انتقال و تعویض پلاک بر عهده',
                  prefixIcon: Icon(Icons.handshake_outlined, size: 20),
                ),
                items: const [
                  DropdownMenuItem(value: 'خریدار', child: Text('خریدار')),
                  DropdownMenuItem(value: 'فروشنده', child: Text('فروشنده')),
                  DropdownMenuItem(
                    value: 'بالمناصفه (۵۰/۵۰)',
                    child: Text('بالمناصفه (۵۰/۵۰)'),
                  ),
                  DropdownMenuItem(
                    value: 'طبق توافق طرفین',
                    child: Text('طبق توافق طرفین'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _transferCostBy.text = v);
                  }
                },
              ),
            ),
            _field(_transferCostsNote,
                'توضیحات خلافی، عوارض شهرداری، مالیات و دفترخانه',
                hint: 'مثال: خلافی و عوارض تا روز تحویل بر عهده فروشنده است',
                maxLines: 4),
          ],
        ),
      ),
      // ۸: نحوه انتقال مالکیت
      Step(
        title: const Text('نحوه انتقال مالکیت'),
        isActive: _currentStep >= 8,
        state: _currentStep > 8 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            _field(_notaryOffice, 'نام/نشانی دفترخانه یا مرکز تعویض پلاک',
                icon: Icons.swap_horiz_rounded),
            _field(_ownershipTransferMethod, 'جزئیات انتقال سند یا وکالت‌نامه',
                hint: 'مثال: وکالت تعویض پلاک ۲۰ روزه / انتقال قطعی سند',
                maxLines: 4),
          ],
        ),
      ),
      // ۹: شرایط انجام معامله
      Step(
        title: const Text('شرایط انجام معامله'),
        isActive: _currentStep >= 9,
        state: _currentStep > 9 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            _field(_vehicleCondition,
                'وضعیت فنی، بدنه و عیوب اعلام‌شده $_vehicleCategory',
                hint: 'مثال: بدون رنگ / خط و خش جزئی سپر عقب',
                maxLines: 4,
                icon: Icons.fact_check_outlined),
            const SizedBox(height: AppSpacing.sm),
            const InfoBanner(
              icon: Icons.info_outline,
              text:
                  'تمام بندهای فعال در تب «بندها» به‌صورت خودکار در ماده ۸ قرارداد درج می‌شوند.',
            ),
          ],
        ),
      ),
      // ۱۰: سایر توافقات حین معامله
      Step(
        title: const Text('سایر توافقات حین معامله'),
        isActive: _currentStep >= 10,
        state: _currentStep > 10 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            _field(_otherAgreements, 'توافقات جانبی و شروط خاص طرفین',
                hint: 'مثال: لوازم جانبی، بیمه شخص ثالث، کارت سوخت، سوئیچ یدک...',
                maxLines: 6,
                icon: Icons.description_outlined),
          ],
        ),
      ),
      // ۱۱: حل اختلاف و امضاها
      Step(
        title: const Text('حل اختلاف و امضاها'),
        isActive: _currentStep >= 11,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(_disputeResolution, 'مرجع حل اختلاف / داوری',
                icon: Icons.balance_outlined),
            const Divider(height: AppSpacing.xl),
            _field(_witness1Name, 'نام و نام خانوادگی شاهد اول'),
            _field(_witness1NationalId, 'شماره ملی شاهد اول',
                keyboardType: TextInputType.number),
            _field(_witness2Name, 'نام و نام خانوادگی شاهد دوم'),
            _field(_witness2NationalId, 'شماره ملی شاهد دوم',
                keyboardType: TextInputType.number),
            const Divider(height: AppSpacing.xl),
            const InfoBanner(
              icon: Icons.draw_outlined,
              text:
                  'هر یک از طرفین و شهود می‌توانند با انگشت یا قلم لمسی در کادر مربوطه امضا کنند.',
            ),
            const SizedBox(height: AppSpacing.md),
            SignaturePad(
              label: 'امضای فروشنده',
              strokes: _sellerSignature,
              onChanged: () => setState(() {}),
              onSigningChanged: (v) => setState(() => _isSigning = v),
            ),
            SignaturePad(
              label: 'امضای خریدار',
              strokes: _buyerSignature,
              onChanged: () => setState(() {}),
              onSigningChanged: (v) => setState(() => _isSigning = v),
            ),
            SignaturePad(
              label: 'امضای شاهد اول',
              strokes: _witness1Signature,
              onChanged: () => setState(() {}),
              onSigningChanged: (v) => setState(() => _isSigning = v),
            ),
            SignaturePad(
              label: 'امضای شاهد دوم',
              strokes: _witness2Signature,
              onChanged: () => setState(() {}),
              onSigningChanged: (v) => setState(() => _isSigning = v),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _buildHomeView(BuildContext context, List<Step> steps) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            110,
          ),
          children: [
            // هدر بالای صفحه خانه
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'قولنامه من',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: isDark ? Colors.white : AppTheme.secondary,
                              fontWeight: FontWeight.w800,
                              fontSize: 24,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 28,
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'قرارداد خرید و فروش امن خودرو و موتور',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlassCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 999,
                      child: IconButton(
                        tooltip: 'حساب کاربری',
                        icon: const Icon(Icons.person_outline_rounded, size: 20),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AuthPage(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    GlassCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 999,
                      child: IconButton(
                        tooltip: 'درباره من و تماس با ما',
                        icon: const Icon(Icons.info_outline_rounded, size: 20),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AboutContactPage(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    GlassCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 999,
                      child: IconButton(
                        tooltip: widget.isDark ? 'حالت روشن' : 'حالت تاریک',
                        icon: Icon(
                          widget.isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 20,
                        ),
                        onPressed: widget.onToggleTheme,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // کارت بزرگ سبز نفتی «قرارداد جدید»
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 0;
                }),
                child: Ink(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.28),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_document,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'قرارداد جدید',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'تنظیم مرحله‌ای در ${steps.length} گام ساده',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppTheme.primary,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // دو انتخاب کوچک و شفاف برای «خودرو» و «موتور»
            Row(
              children: [
                Expanded(
                  child: _VehicleQuickButton(
                    label: 'خودرو',
                    icon: Icons.directions_car_outlined,
                    selected: _vehicleCategory == 'خودرو',
                    onTap: () => setState(() {
                      _vehicleCategory = 'خودرو';
                      _showHome = false;
                      _currentStep = 0;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _VehicleQuickButton(
                    label: 'موتور',
                    icon: Icons.two_wheeler_outlined,
                    selected: _vehicleCategory == 'موتور',
                    onTap: () => setState(() {
                      _vehicleCategory = 'موتور';
                      _showHome = false;
                      _currentStep = 0;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // منوهای اصلی تنظیم قولنامه (مطابق فهرست خواسته‌شده)
            SectionTitle(
              title: 'بخش‌های قرارداد',
              trailing: TextButton(
                onPressed: () => setState(() => _showHome = false),
                child: const Text('شروع کامل'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final item in <({
              String title,
              IconData icon,
              VoidCallback onTap,
            })>[
              (
                title: 'مشخصات عمومی',
                icon: Icons.badge_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 0;
                }),
              ),
              (
                title: 'مشخصات نمایشگاه اتومبیل',
                icon: Icons.storefront_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 1;
                }),
              ),
              (
                title: 'مشخصات طرفین قرارداد',
                icon: Icons.groups_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 2;
                }),
              ),
              (
                title: 'مشخصات $_vehicleCategory',
                icon: _vehicleCategory == 'خودرو'
                    ? Icons.directions_car_outlined
                    : Icons.two_wheeler_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 3;
                }),
              ),
              (
                title: 'تاریخ مواعد',
                icon: Icons.calendar_today_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 4;
                }),
              ),
              (
                title: 'ثمن و شرایط پرداخت',
                icon: Icons.payments_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 5;
                }),
              ),
              (
                title: 'شرایط فسخ معامله',
                icon: Icons.warning_amber_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 6;
                }),
              ),
              (
                title: 'مسئول هزینه‌های نقل و انتقال',
                icon: Icons.handshake_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 7;
                }),
              ),
              (
                title: 'نحوه انتقال مالکیت',
                icon: Icons.swap_horiz_rounded,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 8;
                }),
              ),
              (
                title: 'شرایط انجام معامله',
                icon: Icons.fact_check_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 9;
                }),
              ),
              (
                title: 'سایر توافقات حین معامله',
                icon: Icons.description_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 10;
                }),
              ),
              (
                title: 'حل اختلاف و امضاها',
                icon: Icons.balance_outlined,
                onTap: () => setState(() {
                  _showHome = false;
                  _currentStep = 11;
                }),
              ),
              (
                title: 'درباره من و تماس با ما',
                icon: Icons.info_outline_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AboutContactPage(),
                    ),
                  );
                },
              ),
            ]) ...[
              GlassCard(
                onTap: item.onTap,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 14,
                ),
                borderRadius: 18,
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stepTitleWidget(Step step) {
    return step.title;
  }

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();
    if (_showHome) {
      return _buildHomeView(context, steps);
    }

    final isLastStep = _currentStep == steps.length - 1;
    final currentStepObj = steps[_currentStep];
    final stepTitles = [
      'مشخصات عمومی',
      'مشخصات نمایشگاه اتومبیل',
      'مشخصات طرفین قرارداد',
      'مشخصات $_vehicleCategory',
      'تاریخ مواعد',
      'ثمن و شرایط پرداخت',
      'شرایط فسخ معامله',
      'مسئول هزینه‌های نقل و انتقال',
      'نحوه انتقال مالکیت',
      'شرایط انجام معامله',
      'سایر توافقات حین معامله',
      'حل اختلاف و امضاها',
    ];
    final stepTitle = _currentStep < stepTitles.length
        ? stepTitles[_currentStep]
        : 'مرحله ${_currentStep + 1}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بازگشت به خانه',
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => setState(() => _showHome = true),
        ),
        title: const Text('تنظیم مبایعه‌نامه'),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'حالت روشن' : 'حالت تاریک',
            icon: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            tooltip: 'بازبینی و امضا',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _openPreview,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: StepProgressHeader(
              title: stepTitle,
              currentStep: _currentStep + 1,
              totalSteps: steps.length,
            ),
          ),
          Expanded(
            child: ListView(
              physics: _isSigning
                  ? const NeverScrollableScrollPhysics()
                  : const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                160,
              ),
              children: [
                // بنر آیکون خطی مینیمال (بدون عکس آگهی‌محور)
                GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.08),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _vehicleCategory == 'خودرو'
                            ? Icons.directions_car_outlined
                            : Icons.two_wheeler_outlined,
                        size: 32,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _stepTitleWidget(currentStepObj),
                            const SizedBox(height: 2),
                            Text(
                              'مبایعه‌نامه $_vehicleCategory — اطلاعات را با دقت وارد کنید',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: currentStepObj.content,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: isLastStep ? 'بازبینی و امضا' : 'ادامه',
                  icon: isLastStep
                      ? Icons.verified_outlined
                      : Icons.chevron_right_rounded,
                  onPressed: () {
                    if (isLastStep) {
                      _openPreview();
                    } else {
                      setState(() => _currentStep++);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryOutlinedButton(
                  label: _currentStep == 0 ? 'بازگشت به خانه' : 'مرحله قبل',
                  icon: Icons.chevron_left_rounded,
                  onPressed: () {
                    if (_currentStep == 0) {
                      setState(() => _showHome = true);
                    } else {
                      setState(() => _currentStep--);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleQuickButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _VehicleQuickButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      border: Border.all(
        color: selected
            ? colorScheme.primary.withValues(alpha: 0.55)
            : colorScheme.outlineVariant.withValues(alpha: 0.6),
        width: selected ? 1.4 : 1,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurface,
                ),
          ),
        ],
      ),
    );
  }
}

class _RecentContractTile extends StatelessWidget {
  final String title;
  final String date;
  final String status;
  final bool isSigned;
  final IconData icon;
  final VoidCallback onTap;

  const _RecentContractTile({
    required this.title,
    required this.date,
    required this.status,
    required this.isSigned,
    required this.icon,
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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(date, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          StatusBadge(
            label: status,
            isSuccess: isSigned,
            isWarning: !isSigned,
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────
// تب ۲: مدیریت بندها و قوانین مبایعه‌نامه (افزودن / ویرایش / حذف)
// ───────────────────────────────────────────────────────────────

class ClausesManagerPage extends StatelessWidget {
  final List<ContractClause> clauses;
  final VoidCallback onChanged;

  const ClausesManagerPage({
    super.key,
    required this.clauses,
    required this.onChanged,
  });

  void _showClauseDialog(BuildContext context, {ContractClause? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(existing == null ? 'افزودن بند جدید' : 'ویرایش بند'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration:
                      const InputDecoration(labelText: 'عنوان بند / ماده'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 5,
                  decoration:
                      const InputDecoration(labelText: 'متن کامل بند'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                final body = bodyCtrl.text.trim();
                if (title.isEmpty || body.isEmpty) return;
                if (existing == null) {
                  clauses.add(
                    ContractClause(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: title,
                      body: body,
                    ),
                  );
                } else {
                  existing.title = title;
                  existing.body = body;
                }
                onChanged();
                Navigator.pop(ctx);
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = clauses.where((c) => c.enabled).length;
    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت بندهای مبایعه‌نامه')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showClauseDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('بند جدید'),
      ),
      body: clauses.isEmpty
          ? EmptyStateCard(
              icon: Icons.edit_note_outlined,
              title: 'هنوز بندی ثبت نشده است',
              subtitle:
                  'برای شخصی‌سازی مبایعه‌نامه، اولین بند قراردادی خود را اضافه کنید.',
              action: FilledButton.icon(
                onPressed: () => _showClauseDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('افزودن بند'),
              ),
            )
          : Column(
              children: [
                ProgressSummaryCard(
                  title: 'بندهای فعال در قرارداد',
                  done: activeCount,
                  total: clauses.length,
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      92,
                    ),
                    itemCount: clauses.length,
                    itemBuilder: (context, index) {
                      final clause = clauses[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          leading: Checkbox(
                            value: clause.enabled,
                            onChanged: (v) {
                              clause.enabled = v ?? true;
                              onChanged();
                            },
                          ),
                          title: Text(
                            clause.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              decoration: clause.enabled
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              clause.body,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, height: 1.45),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'ویرایش',
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () => _showClauseDialog(context,
                                    existing: clause),
                              ),
                              IconButton(
                                tooltip: 'حذف',
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                onPressed: () {
                                  clauses.removeAt(index);
                                  onChanged();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

// ───────────────────────────────────────────────────────────────
// تب ۳: چک‌لیست تعاملی فروشنده و خریدار
// ───────────────────────────────────────────────────────────────

class ChecklistPage extends StatelessWidget {
  final List<ChecklistItem> sellerItems;
  final List<ChecklistItem> buyerItems;
  final VoidCallback onChanged;

  const ChecklistPage({
    super.key,
    required this.sellerItems,
    required this.buyerItems,
    required this.onChanged,
  });

  void _addItem(BuildContext context, List<ChecklistItem> list, String role) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('افزودن مورد به چک‌لیست $role'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(labelText: 'عنوان مورد'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isEmpty) return;
                list.add(
                  ChecklistItem(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    text: text,
                  ),
                );
                onChanged();
                Navigator.pop(ctx);
              },
              child: const Text('افزودن'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<ChecklistItem> items,
    String role,
  ) {
    final doneCount = items.where((e) => e.checked).length;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        ProgressSummaryCard(
          title: 'پیشرفت چک‌لیست $role',
          done: doneCount,
          total: items.length,
          trailing: Wrap(
            spacing: 4,
            children: [
              IconButton(
                tooltip: 'بازنشانی',
                onPressed: doneCount == 0
                    ? null
                    : () {
                        for (final item in items) {
                          item.checked = false;
                        }
                        onChanged();
                      },
                icon: const Icon(Icons.refresh),
              ),
              IconButton.filledTonal(
                tooltip: 'مورد جدید',
                onPressed: () => _addItem(context, items, role),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyStateCard(
                  icon: Icons.checklist,
                  title: 'چک‌لیست $role خالی است',
                  subtitle: 'می‌توانید موارد دلخواه خود را اضافه کنید.',
                  action: FilledButton.icon(
                    onPressed: () => _addItem(context, items, role),
                    icon: const Icon(Icons.add),
                    label: const Text('افزودن مورد'),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: CheckboxListTile(
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.card,
                        ),
                        value: item.checked,
                        onChanged: (v) {
                          item.checked = v ?? false;
                          onChanged();
                        },
                        title: Text(
                          item.text,
                          style: TextStyle(
                            fontSize: 14,
                            decoration: item.checked
                                ? TextDecoration.lineThrough
                                : null,
                            color: item.checked
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onSurface,
                          ),
                        ),
                        secondary: IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () {
                            items.removeAt(index);
                            onChanged();
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('چک‌لیست معامله'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'چک‌لیست فروشنده'),
              Tab(text: 'چک‌لیست خریدار'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(context, sellerItems, 'فروشنده'),
            _buildList(context, buyerItems, 'خریدار'),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────
// تب ۴: قوانین معاملات خودرو/موتور + جدول خلاصه + پیشنهادات کاربران
// ───────────────────────────────────────────────────────────────

class LawsAndFeedbackPage extends StatefulWidget {
  final List<UserSuggestion> suggestions;
  final ValueChanged<UserSuggestion> onAddSuggestion;

  const LawsAndFeedbackPage({
    super.key,
    required this.suggestions,
    required this.onAddSuggestion,
  });

  @override
  State<LawsAndFeedbackPage> createState() => _LawsAndFeedbackPageState();
}

class _LawsAndFeedbackPageState extends State<LawsAndFeedbackPage> {
  final _suggestionCtrl = TextEditingController();
  String _selectedCategory = 'قوانین مبایعه‌نامه';

  @override
  void dispose() {
    _suggestionCtrl.dispose();
    super.dispose();
  }

  void _submitSuggestion() {
    final text = _suggestionCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً متن پیشنهاد را وارد کنید.')),
      );
      return;
    }
    widget.onAddSuggestion(
      UserSuggestion(
        category: _selectedCategory,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    final message =
        'پیشنهاد برای اپلیکیشن قولنامه من\nدسته‌بندی: $_selectedCategory\nمتن: $text\n(ارسال به تلگرام / اینستاگرام: @amirr_m1997)';
    Clipboard.setData(ClipboardData(text: message));
    _suggestionCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 5),
        content: Text(
          'پیشنهاد ثبت و کپی شد! برای ارسال، آن را در تلگرام یا اینستاگرام به @amirr_m1997 بفرستید.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('قوانین و پیشنهادات'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'قوانین'),
              Tab(text: 'خلاصه مواد'),
              Tab(text: 'پیشنهادات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // تب قوانین
            ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: lawCategories.length,
              itemBuilder: (context, index) {
                final cat = lawCategories[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(
                        cat.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      subtitle: Text(
                        cat.subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      children: cat.items
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                0,
                                AppSpacing.lg,
                                AppSpacing.md,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.content,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.55,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                );
              },
            ),
            // تب خلاصه مواد قانونی (واکنش‌گرا)
            ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: lawSummaryTable
                  .map(
                    (row) => KeyValueItemCard(
                      label: row.topic,
                      value: row.article,
                    ),
                  )
                  .toList(),
            ),
            // تب پیشنهادات
            ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'پیشنهاد برای بهبود قوانین یا چک‌لیست‌ها',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration:
                              const InputDecoration(labelText: 'بخش مربوطه'),
                          items: const [
                            DropdownMenuItem(
                                value: 'قوانین مبایعه‌نامه',
                                child: Text('قوانین مبایعه‌نامه')),
                            DropdownMenuItem(
                                value: 'چک‌لیست فروشنده',
                                child: Text('چک‌لیست فروشنده')),
                            DropdownMenuItem(
                                value: 'چک‌لیست خریدار',
                                child: Text('چک‌لیست خریدار')),
                            DropdownMenuItem(
                                value: 'سایر موارد', child: Text('سایر موارد')),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selectedCategory = v);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _suggestionCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'متن پیشنهاد شما',
                            hintText: 'مثلاً: اضافه شدن بند بررسی معاینه فنی...',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton.icon(
                          onPressed: _submitSuggestion,
                          icon: const Icon(Icons.send_outlined),
                          label: const Text('ثبت پیشنهاد'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (widget.suggestions.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.lightbulb_outline,
                    title: 'هنوز پیشنهادی ثبت نشده است',
                    subtitle:
                        'ایده‌های خود را برای کامل‌تر شدن قوانین و چک‌لیست‌ها اینجا ثبت کنید.',
                  )
                else
                  ...widget.suggestions.map(
                    (s) => Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          child: Icon(
                            Icons.lightbulb_outline,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(s.text),
                        subtitle: Text(s.category),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────
// ویجت امضای لمسی + صفحه پیش‌نمایش و خروجی PDF
// ───────────────────────────────────────────────────────────────

class SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final Color color;

  SignaturePainter({required this.strokes, this.color = Colors.black87});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SignaturePainter oldDelegate) => true;
}

class SignaturePad extends StatelessWidget {
  final String label;
  final List<List<Offset>> strokes;
  final VoidCallback onChanged;
  final ValueChanged<bool>? onSigningChanged;

  const SignaturePad({
    super.key,
    required this.label,
    required this.strokes,
    required this.onChanged,
    this.onSigningChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasSignature = strokes.isNotEmpty;
    return SignatureCard(
      label: label,
      hasSignature: hasSignature,
      onClear: () {
        strokes.clear();
        onChanged();
      },
      child: Listener(
        onPointerDown: (_) => onSigningChanged?.call(true),
        onPointerUp: (_) => onSigningChanged?.call(false),
        onPointerCancel: (_) => onSigningChanged?.call(false),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasSignature
                ? colorScheme.primary.withValues(alpha: 0.65)
                : colorScheme.outlineVariant,
            width: hasSignature ? 1.5 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Positioned(
                left: 24,
                right: 24,
                bottom: 42,
                child: Container(
                  height: 1,
                  color: Colors.black.withValues(alpha: 0.08),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  strokes.add([details.localPosition]);
                  onChanged();
                },
                onPanUpdate: (details) {
                  if (strokes.isNotEmpty) {
                    strokes.last.add(details.localPosition);
                    onChanged();
                  }
                },
                child: CustomPaint(
                  painter: SignaturePainter(strokes: strokes),
                  child: hasSignature
                      ? const SizedBox.expand()
                      : Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.draw_outlined,
                                size: 32,
                                color: Colors.black.withValues(alpha: 0.22),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'اینجا با انگشت یا قلم امضا کنید',
                                style: TextStyle(
                                  color: Colors.black.withValues(alpha: 0.38),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class ContractPreviewPage extends StatefulWidget {
  final String title;
  final String contractText;
  final List<PdfSignatureData> signatures;

  const ContractPreviewPage({
    super.key,
    required this.title,
    required this.contractText,
    required this.signatures,
  });

  @override
  State<ContractPreviewPage> createState() => _ContractPreviewPageState();
}

class _ContractPreviewPageState extends State<ContractPreviewPage> {
  bool _exporting = false;

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await printOrShareContractPdf(
        title: widget.title,
        contractText: widget.contractText,
        signatures: widget.signatures,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در ساخت PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _copyText() {
    Clipboard.setData(ClipboardData(text: widget.contractText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('متن کامل مبایعه‌نامه کپی شد.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final signedCount =
        widget.signatures.where((s) => s.strokes.isNotEmpty).length;
    final allSigned =
        widget.signatures.isNotEmpty && signedCount == widget.signatures.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('بازبینی و امضا'),
        actions: [
          IconButton(
            tooltip: 'کپی متن قرارداد',
            icon: const Icon(Icons.copy_outlined),
            onPressed: _copyText,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // کارت خلاصه قرارداد سبز نفتی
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                allSigned
                                    ? Icons.check_circle_rounded
                                    : Icons.pending_outlined,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                allSigned
                                    ? 'قرارداد تکمیل شد'
                                    : '$signedCount از ${widget.signatures.length} امضا ثبت شده',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.lock_outline_rounded,
                          color: Colors.white.withValues(alpha: 0.85),
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'خلاصه اطلاعات و امضاهای ثبت‌شده برای خروجی رسمی PDF',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // امضاهای ثبت‌شده با کارت شیشه‌ای
              const SectionTitle(title: 'امضاهای ثبت‌شده'),
              const SizedBox(height: AppSpacing.md),
              for (final entry in widget.signatures)
                SignatureCard(
                  label: '${entry.role}: ${entry.name}',
                  hasSignature: entry.strokes.isNotEmpty,
                  child: Container(
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 24,
                          child: Container(
                            height: 1,
                            color: Colors.black.withValues(alpha: 0.08),
                          ),
                        ),
                        entry.strokes.isEmpty
                            ? const Center(
                                child: Text(
                                  'امضا نشده',
                                  style: TextStyle(
                                    color: Colors.black38,
                                    fontSize: 12.5,
                                  ),
                                ),
                              )
                            : CustomPaint(
                                size: Size.infinite,
                                painter: SignaturePainter(
                                  strokes: entry.strokes,
                                ),
                              ),
                      ],
                    ),
                  ),
                ),

              // کارت کد قرارداد و QR
              GlassCard(
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.qr_code_2_rounded,
                        size: 40,
                        color: AppTheme.secondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'کد پیگیری قرارداد',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '۱۴۰۵-${(widget.contractText.hashCode.abs() % 90000 + 10000)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const StatusBadge(
                      label: 'آماده چاپ',
                      isSuccess: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // متن کامل قرارداد در کارت جمع‌شونده/شیشه‌ای
              const SectionTitle(title: 'متن کامل مبایعه‌نامه'),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: SelectableText(
                  widget.contractText,
                  style: const TextStyle(fontSize: 14, height: 1.9),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: _exporting ? 'در حال ساخت PDF...' : 'دریافت PDF',
                icon: Icons.download_rounded,
                loading: _exporting,
                onPressed: _exporting ? null : _exportPdf,
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryOutlinedButton(
                label: 'چاپ قرارداد',
                icon: Icons.print_outlined,
                onPressed: _exporting ? null : _exportPdf,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
