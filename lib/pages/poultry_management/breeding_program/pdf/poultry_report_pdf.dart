import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' as intl;

/// مولد تقارير PDF لنظام رعاية الدواجن
class PoultryReportPdf {
  /// دالة لإنشاء ملف PDF وإرجاع البيانات كـ Uint8List
  static Future<Uint8List> generateReport(Map<String, dynamic> logs) async {
    final doc = pw.Document();

    // تحميل الخط العربي (Amiri يدعم النص العربي بشكل كامل)
    final arabicFont = await PdfGoogleFonts.amiriRegular();
    final arabicFontBold = await PdfGoogleFonts.amiriBold();

    // تنظيم البيانات
    final sortedEntries = logs.entries.toList()
      ..sort((a, b) {
        final dayA = int.tryParse(a.value['day'].toString()) ?? 0;
        final dayB = int.tryParse(b.value['day'].toString()) ?? 0;
        return dayA.compareTo(dayB);
      });

    // عكس ترتيب الأعمدة للعربية (RTL)
    final headers = [
      'الأدوية والعلاجات',
      'رطوبة',
      'حرارة',
      'الوزن (جم)',
      'العلف (كجم)',
      'النافق',
      'التاريخ',
      'اليوم',
    ];

    final tableData = sortedEntries.map((entry) {
      final data = entry.value as Map<String, dynamic>;
      final dateStr = data['date'] != null
          ? intl.DateFormat('yyyy-MM-dd').format(DateTime.parse(data['date']))
          : '-';

      // تنسيق الأدوية
      String medsString = '-';
      if (data['meds'] != null) {
        if (data['meds'] is List) {
          final medsList = (data['meds'] as List);
          if (medsList.isNotEmpty) {
            medsString = medsList
                .map((m) {
                  final medMap = m as Map;
                  return '• ${medMap['name']} (${medMap['dose']})';
                })
                .join('\n');
          }
        } else if (data['meds'] is String) {
          medsString = data['meds'];
        }
      }

      // عكس ترتيب البيانات لتتوافق مع الأعمدة المعكوسة
      return [
        medsString,
        data['humidity']?.toString() ?? '-',
        data['temp']?.toString() ?? '-',
        data['weight'].toString(),
        data['feed'].toString(),
        data['mortality'].toString(),
        dateStr,
        data['day'].toString(),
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
                'تقرير دورة الدواجن',
                style: pw.TextStyle(fontSize: 24, font: arabicFontBold),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                'تم إنشاء التقرير بتاريخ: ${intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
                style: pw.TextStyle(
                  fontSize: 12,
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
              headerDecoration: const pw.BoxDecoration(color: PdfColors.orange),
              cellAlignment: pw.Alignment.center,
              cellAlignments: {
                0: pw.Alignment.centerRight,
              }, // الأدوية (أول عمود بعد العكس)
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
