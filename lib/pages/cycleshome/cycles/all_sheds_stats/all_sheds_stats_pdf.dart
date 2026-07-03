import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' as intl;

/// مولد تقرير PDF لإحصائيات كل العنابر
/// يتبع نفس أسلوب ExpensesReportPdf الموجود بالمشروع
class AllShedsStatsPdf {
  /// إنشاء تقرير PDF لإحصائيات كل العنابر
  static Future<Uint8List> generateReport({
    required String cycleName,
    required List<Map<String, dynamic>> shedRows,
    required Map<String, dynamic> totals,
  }) async {
    final doc = pw.Document();

    // تحميل الخط العربي
    final arabicFont = await PdfGoogleFonts.amiriRegular();
    final arabicFontBold = await PdfGoogleFonts.amiriBold();

    // ترتيب الأعمدة RTL
    final headers = [
      'FCR',
      'العلف (كجم)',
      'إجمالي الوزن (كجم)',
      'متوسط الوزن (جم)',
      'المتبقي',
      'نسبة النافق %',
      'النافق',
      'التسكين',
      'العنبر',
    ];

    final tableData = shedRows.map((row) {
      return [
        row['fcr']?.toString() ?? '-',
        row['totalFeed']?.toString() ?? '-',
        row['totalWeight']?.toString() ?? '-',
        row['avgWeight']?.toString() ?? '-',
        row['remaining']?.toString() ?? '-',
        '${row['mortalityPct']}%',
        row['mortality']?.toString() ?? '0',
        row['initial']?.toString() ?? '0',
        'عنبر ${row['house']}',
      ];
    }).toList();

    // صف الإجمالي
    final totalMortalityPct = (totals['initial'] as int) > 0
        ? ((totals['mortality'] as int) / (totals['initial'] as int) * 100)
              .toStringAsFixed(1)
        : '0';

    final totalFcr = double.tryParse(totals['totalWeight']?.toString() ?? '0');
    final totalFeedVal = double.tryParse(
      totals['totalFeed']?.toString() ?? '0',
    );
    final fcrStr = (totalFcr != null && totalFcr > 0 && totalFeedVal != null)
        ? (totalFeedVal / totalFcr).toStringAsFixed(2)
        : '-';

    tableData.add([
      fcrStr,
      totals['totalFeed']?.toString() ?? '-',
      totals['totalWeight']?.toString() ?? '-',
      '-',
      totals['remaining']?.toString() ?? '-',
      '$totalMortalityPct%',
      totals['mortality']?.toString() ?? '0',
      totals['initial']?.toString() ?? '0',
      'الإجمالي',
    ]);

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
                'إحصائيات العنابر',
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
            pw.SizedBox(height: 20),

            // الجدول
            pw.TableHelper.fromTextArray(
              context: context,
              headers: headers,
              data: tableData,
              headerStyle: pw.TextStyle(
                font: arabicFontBold,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 10,
              ),
              cellStyle: pw.TextStyle(font: arabicFont, fontSize: 9),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blue800,
              ),
              cellAlignment: pw.Alignment.center,
              // تمييز صف الإجمالي
              oddCellStyle: pw.TextStyle(font: arabicFont, fontSize: 9),
            ),

            pw.SizedBox(height: 20),
            pw.Divider(),

            // ملخص إجمالي
            pw.Container(
              alignment: pw.Alignment.centerLeft,
              padding: const pw.EdgeInsets.all(10),
              color: PdfColors.grey200,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Text(
                    'FCR: $fcrStr',
                    style: pw.TextStyle(font: arabicFontBold, fontSize: 12),
                  ),
                  pw.Text(
                    'إجمالي الوزن: ${totals['totalWeight']} كجم',
                    style: pw.TextStyle(font: arabicFontBold, fontSize: 12),
                  ),
                  pw.Text(
                    'إجمالي النافق: ${totals['mortality']}',
                    style: pw.TextStyle(
                      font: arabicFontBold,
                      fontSize: 12,
                      color: PdfColors.red900,
                    ),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 30),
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
