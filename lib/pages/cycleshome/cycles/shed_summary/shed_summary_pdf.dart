import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' as intl;
import 'package:flutter/services.dart' show rootBundle;

/// مولد تقرير PDF لملخص العنبر
/// يتبع نفس أسلوب PoultryReportPdf الموجود بالمشروع
class ShedSummaryPdf {
  /// إنشاء تقرير PDF لملخص العنبر
  static Future<Uint8List> generateReport({
    required String shedName,
    required String cycleName,
    required List<Map<String, dynamic>> dayRows,
  }) async {
    final doc = pw.Document();

    // تحميل الخط العربي (Amiri يدعم النص العربي بشكل كامل) من المجلد المحلي
    final regularFontData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
    final arabicFont = pw.Font.ttf(regularFontData);

    final boldFontData = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
    final arabicFontBold = pw.Font.ttf(boldFontData);

    // ترتيب الأعمدة RTL (من اليمين لليسار)
    final headers = [
      'الأدوية',
      'رطوبة %',
      'حرارة °م',
      'العلف (كجم)',
      'الوزن (جم)',
      'تراكمي',
      'النافق',
      'التاريخ',
      'اليوم',
    ];

    final tableData = dayRows.map((row) {
      return [
        row['medications']?.toString() ?? '-',
        row['humidity']?.toString() ?? '-',
        row['temp']?.toString() ?? '-',
        row['feed']?.toString() ?? '-',
        row['weight']?.toString() ?? '-',
        row['cumulativeMortality']?.toString() ?? '0',
        row['mortality']?.toString() ?? '0',
        row['date']?.toString() ?? '-',
        row['day']?.toString() ?? '-',
      ];
    }).toList();

    // حساب الإحصائيات
    int totalMortality = 0;
    for (var row in dayRows) {
      totalMortality += (row['mortality'] as int?) ?? 0;
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return [
            // العنوان
            pw.Center(
              child: pw.Text(
                'ملخص $shedName',
                style: pw.TextStyle(fontSize: 22, font: arabicFontBold),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.Text(
                'الدورة: $cycleName',
                style: pw.TextStyle(
                  fontSize: 14,
                  color: PdfColors.grey700,
                  font: arabicFont,
                ),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Center(
              child: pw.Text(
                'تاريخ التقرير: ${intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey,
                  font: arabicFont,
                ),
              ),
            ),
            pw.SizedBox(height: 16),

            // ملخص سريع
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.orange50,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Text(
                    'إجمالي النافق: $totalMortality',
                    style: pw.TextStyle(font: arabicFontBold, fontSize: 12),
                  ),
                  pw.Text(
                    'عدد الأيام المسجلة: ${dayRows.length}',
                    style: pw.TextStyle(font: arabicFontBold, fontSize: 12),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // الجدول
            pw.TableHelper.fromTextArray(
              context: context,
              headers: headers,
              data: tableData,
              headerStyle: pw.TextStyle(
                font: arabicFontBold,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9,
              ),
              cellStyle: pw.TextStyle(font: arabicFont, fontSize: 8),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.orange),
              cellAlignment: pw.Alignment.center,
              cellAlignments: {
                0: pw.Alignment.centerRight, // الأدوية
              },
            ),

            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.Center(
              child: pw.Text(
                'تم استخراج التقرير بواسطة تطبيق داجني',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey,
                  font: arabicFont,
                ),
              ),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }
}
