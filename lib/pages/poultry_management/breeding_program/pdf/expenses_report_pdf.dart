import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' as intl;

/// مولد تقارير التكاليف لنظام رعاية الدواجن
class ExpensesReportPdf {
  static Future<Uint8List> generateReport(
    List<Map<String, dynamic>> expenses,
  ) async {
    final doc = pw.Document();

    // تحميل الخط العربي
    final arabicFont = await PdfGoogleFonts.amiriRegular();
    final arabicFontBold = await PdfGoogleFonts.amiriBold();

    // حساب الإجمالي
    double totalCost = 0;
    for (var e in expenses) {
      totalCost += (e['amount'] as num).toDouble();
    }

    // عكس ترتيب الأعمدة للعربية (RTL)
    final headers = ['القيمة (جنية)', 'الملاحظات', 'نوع التكلفة', 'التاريخ'];

    final tableData = expenses.map((e) {
      return [
        (e['amount'] as num).toStringAsFixed(2),
        e['notes']?.toString() ?? '',
        e['type'].toString(),
        e['date'].toString(),
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return [
            // العنوان
            pw.Center(
              child: pw.Text(
                'تقرير تكاليف الدورة الحالية',
                style: pw.TextStyle(
                  fontSize: 22,
                  color: PdfColors.blue900,
                  font: arabicFontBold,
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                'تاريخ التقرير: ${intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey,
                  font: arabicFont,
                ),
              ),
            ),
            pw.SizedBox(height: 30),

            // الجدول
            pw.TableHelper.fromTextArray(
              context: context,
              headers: headers,
              data: tableData,
              headerStyle: pw.TextStyle(
                font: arabicFontBold,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              cellStyle: pw.TextStyle(font: arabicFont, fontSize: 10),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blue800,
              ),
              cellAlignment: pw.Alignment.center,
            ),

            pw.SizedBox(height: 20),
            pw.Divider(),

            // الإجمالي
            pw.Container(
              alignment: pw.Alignment.centerLeft,
              padding: const pw.EdgeInsets.all(10),
              color: PdfColors.grey200,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '${totalCost.toStringAsFixed(2)} جنية',
                    style: pw.TextStyle(
                      font: arabicFontBold,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 16,
                      color: PdfColors.red900,
                    ),
                  ),
                  pw.Text(
                    'إجمالي التكاليف:',
                    style: pw.TextStyle(
                      font: arabicFontBold,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 40),
            pw.Center(
              child: pw.Text(
                'تطبيق داجني - إدارة مزارع الدواجن',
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
