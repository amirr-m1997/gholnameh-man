import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfSignatureData {
  final String role;
  final String name;
  final List<List<Offset>> strokes;

  const PdfSignatureData({
    required this.role,
    required this.name,
    required this.strokes,
  });
}

Future<void> printOrShareContractPdf({
  required String title,
  required String contractText,
  required List<PdfSignatureData> signatures,
}) async {
  pw.Font? baseFont;
  pw.Font? boldFont;

  // فونت‌های فارسی به‌صورت bundled در assetsِ اپ نگهداری می‌شوند و
  // در همه پلتفرم‌ها offline در دسترس هستند. به‌دلیل دمای offlineِ اپ،
  // هیچ fallbackِ شبکه‌ای (مانند PdfGoogleFonts) استفاده نمی‌کنیم؛ در صورت
  // عدم وجود فونت، با پیام واضح خطای می‌دهیم تا کاربر مطلع شود.
  try {
    final regularData = await rootBundle.load('assets/fonts/Vazirmatn-Regular.ttf');
    baseFont = pw.Font.ttf(regularData);
    try {
      final boldData = await rootBundle.load('assets/fonts/Vazirmatn-Bold.ttf');
      boldFont = pw.Font.ttf(boldData);
    } catch (_) {
      boldFont = baseFont;
    }
  } catch (e) {
    throw StateError(
      'فونت فارسی برای تولید PDF یافت نشد. اپ را از یک buildِ کامل بازراه‌اندازی کنید. ($e)',
    );
  }

  final doc = pw.Document(
    theme: baseFont != null
        ? pw.ThemeData.withFont(base: baseFont, bold: boldFont ?? baseFont)
        : null,
  );

  final paragraphs = contractText
      .split('\n')
      .map((e) => e.trimRight())
      .toList();

  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(26, 26, 26, 28),
        textDirection: pw.TextDirection.rtl,
        theme: baseFont != null
            ? pw.ThemeData.withFont(base: baseFont, bold: boldFont ?? baseFont)
            : null,
        buildBackground: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Padding(
            padding: const pw.EdgeInsets.all(14),
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey800, width: 1),
              ),
            ),
          ),
        ),
      ),
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 6),
        margin: const pw.EdgeInsets.only(top: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: PdfColors.grey400, width: 0.6),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'این قرارداد در ${context.pagesCount} صفحه تنظیم شده است.',
              style: const pw.TextStyle(
                fontSize: 8,
                color: PdfColors.grey800,
              ),
            ),
            pw.Text(
              'صفحه ${context.pageNumber} از ${context.pagesCount}',
              style: const pw.TextStyle(
                fontSize: 8,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
      ),
      header: (context) => pw.Container(
        padding: const pw.EdgeInsets.fromLTRB(12, 8, 12, 8),
        margin: const pw.EdgeInsets.only(bottom: 10),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: PdfColors.grey800, width: 1),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'سند رسمی معامله',
                  style: const pw.TextStyle(
                    fontSize: 7.5,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.Text(
                  'صفحه ${context.pageNumber} از ${context.pagesCount}',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey800,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'به نام خدا',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.Text(
                  'قولنامه من',
                  style: pw.TextStyle(
                    fontSize: 13.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
                pw.Text(
                  title,
                  style: const pw.TextStyle(
                    fontSize: 8.5,
                    color: PdfColors.grey800,
                  ),
                ),
              ],
            ),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey500, width: 0.6),
                borderRadius: pw.BorderRadius.circular(3),
              ),
              child: pw.Text(
                'نسخه چاپی',
                style: const pw.TextStyle(
                  fontSize: 7.5,
                  color: PdfColors.grey800,
                ),
              ),
            ),
          ],
        ),
      ),
      build: (context) => [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              for (final line in paragraphs)
                pw.Padding(
                  padding: pw.EdgeInsets.only(
                    top: line.trimLeft().startsWith('ماده ') ? 6 : 0,
                    bottom: 2.5,
                  ),
                  child: pw.Text(
                    line.isEmpty ? ' ' : line,
                    textAlign: pw.TextAlign.justify,
                    style: pw.TextStyle(
                      fontSize: line.trimLeft().startsWith('ماده ') ? 10 : 9.2,
                      fontWeight: line.trimLeft().startsWith('ماده ')
                          ? pw.FontWeight.bold
                          : pw.FontWeight.normal,
                      lineSpacing: 2.6,
                      color: PdfColors.black,
                    ),
                  ),
                ),
              pw.SizedBox(height: 12),
              // بخش توضیحات دستی برای نگارش با خودکار
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey600, width: 0.7),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'توضیحات دستی (جهت نگارش با خودکار در صورت نیاز):',
                      style: pw.TextStyle(
                        fontSize: 8.8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    for (int i = 0; i < 4; i++)
                      pw.Container(
                        height: 18,
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(
                            bottom: pw.BorderSide(
                              color: PdfColors.grey400,
                              width: 0.5,
                              style: pw.BorderStyle.dashed,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Divider(color: PdfColors.grey600, thickness: 0.7),
              pw.SizedBox(height: 6),
              pw.Text(
                'امضا و تایید طرفین قرارداد:',
                style: pw.TextStyle(
                  fontSize: 9.8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Wrap(
                spacing: 10,
                runSpacing: 10,
                children: signatures.map((sig) {
                  return pw.Container(
                    width: 245,
                    height: 88,
                    padding: const pw.EdgeInsets.all(6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey600, width: 0.7),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          '${sig.role}: ${sig.name}',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Expanded(
                          child: sig.strokes.isEmpty
                              ? pw.Center(
                                  child: pw.Text(
                                    'محل امضا',
                                    style: const pw.TextStyle(
                                      fontSize: 8,
                                      color: PdfColors.grey500,
                                    ),
                                  ),
                                )
                              : pw.CustomPaint(
                                  size: const PdfPoint(220, 56),
                                  painter: (canvas, size) {
                                    canvas
                                      ..setStrokeColor(PdfColors.black)
                                      ..setLineWidth(1.4)
                                      ..setLineCap(PdfLineCap.round)
                                      ..setLineJoin(PdfLineJoin.round);

                                    double minX = double.infinity;
                                    double maxX = double.negativeInfinity;
                                    double minY = double.infinity;
                                    double maxY = double.negativeInfinity;
                                    for (final stroke in sig.strokes) {
                                      for (final p in stroke) {
                                        if (p.dx < minX) minX = p.dx;
                                        if (p.dx > maxX) maxX = p.dx;
                                        if (p.dy < minY) minY = p.dy;
                                        if (p.dy > maxY) maxY = p.dy;
                                      }
                                    }
                                    final w = (maxX - minX).clamp(1.0, 10000.0);
                                    final h = (maxY - minY).clamp(1.0, 10000.0);
                                    final scaleX = (size.x - 10) / w;
                                    final scaleY = (size.y - 10) / h;
                                    final scale = scaleX < scaleY ? scaleX : scaleY;

                                    for (final stroke in sig.strokes) {
                                      if (stroke.length < 2) continue;
                                      final first = stroke.first;
                                      canvas.moveTo(
                                        (first.dx - minX) * scale + 5,
                                        size.y - ((first.dy - minY) * scale + 5),
                                      );
                                      for (int i = 1; i < stroke.length; i++) {
                                        final pt = stroke[i];
                                        canvas.lineTo(
                                          (pt.dx - minX) * scale + 5,
                                          size.y - ((pt.dy - minY) * scale + 5),
                                        );
                                      }
                                      canvas.strokePath();
                                    }
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              pw.SizedBox(height: 10),
            ],
          ),
        ),
      ],
    ),
  );

  await Printing.layoutPdf(
    name: '$title.pdf',
    onLayout: (format) async => doc.save(),
  );
}
