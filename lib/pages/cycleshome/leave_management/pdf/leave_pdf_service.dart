import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/models/employee.dart';
import '../data/models/leave_record.dart';
import '../data/models/work_record.dart';
import 'package:intl/intl.dart' as intl;

class LeavePdfService {
  static Future<String> generateAndPrintLeaveReport({
    required Employee employee,
    required List<LeaveRecord> records,
    required List<WorkRecord> workRecords,
    required double balance,
  }) async {
    // تحميل الخطوط العربية من Google Fonts
    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();

    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Header(
                  level: 0,
                  textStyle: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'تقرير إجازات موظف',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        intl.DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        style: const pw.TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // Employee Info
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    children: [
                      _buildInfoRow('اسم الموظف:', employee.name),
                      pw.SizedBox(height: 5),
                      _buildInfoRow('المسمى الوظيفي:', employee.jobTitle),
                      pw.SizedBox(height: 5),
                      _buildInfoRow(
                        'تاريخ بداية العمل:',
                        intl.DateFormat(
                          'yyyy-MM-dd',
                        ).format(employee.startDate),
                      ),
                      pw.SizedBox(height: 5),
                      _buildInfoRow(
                        'رصيد الإجازات الحالي:',
                        '${balance.toStringAsFixed(2)} يوم',
                        isBalance: true,
                        balanceVal: balance,
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // Table Title
                pw.Text(
                  'سجل الإجازات:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),

                // Table
                pw.TableHelper.fromTextArray(
                  context: context,
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.blueGrey,
                  ),
                  cellHeight: 30,
                  cellAlignments: {
                    0: pw.Alignment.center,
                    1: pw.Alignment.center,
                    2: pw.Alignment.center,
                    3: pw.Alignment.centerRight,
                  },
                  headers: <String>[
                    'تاريخ البدء',
                    'تاريخ الانتهاء',
                    'المدة',
                    'ملاحظات',
                  ],
                  data: records.map((record) {
                    String notes = record.notes ?? '';
                    if (record.priorWorkDays != null &&
                        record.priorWorkDays! > 0) {
                      if (notes.isNotEmpty) notes += '\n';
                      notes += 'أيام عمل سابقة: ${record.priorWorkDays}';
                    }
                    return [
                      intl.DateFormat('yyyy-MM-dd').format(record.startDate),
                      record.endDate != null
                          ? intl.DateFormat(
                              'yyyy-MM-dd',
                            ).format(record.endDate!)
                          : 'مستمرة',
                      '${record.daysUsed?.toStringAsFixed(1) ?? '-'} يوم',
                      notes,
                    ];
                  }).toList(),
                ),

                pw.SizedBox(height: 20),

                // Work Records Title
                if (workRecords.isNotEmpty) ...[
                  pw.Text(
                    'سجل الحضور:',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),

                  // Work Records Table
                  pw.TableHelper.fromTextArray(
                    context: context,
                    border: pw.TableBorder.all(color: PdfColors.grey400),
                    headerStyle: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                    headerDecoration: const pw.BoxDecoration(
                      color: PdfColors.teal,
                    ),
                    cellHeight: 30,
                    cellAlignments: {
                      0: pw.Alignment.center,
                      1: pw.Alignment.center,
                      2: pw.Alignment.center,
                      3: pw.Alignment.centerRight,
                    },
                    headers: <String>[
                      'تاريخ البدء',
                      'تاريخ الانتهاء',
                      'المدة',
                      'ملاحظات',
                    ],
                    data: workRecords.map((record) {
                      return [
                        intl.DateFormat('yyyy-MM-dd').format(record.startDate),
                        intl.DateFormat('yyyy-MM-dd').format(record.endDate),
                        '${record.totalDays.toStringAsFixed(0)} يوم',
                        record.notes ?? '',
                      ];
                    }).toList(),
                  ),
                ],

                pw.Spacer(),
                pw.Divider(),
                pw.Center(
                  child: pw.Text(
                    'تم استخراج هذا التقرير آلياً من تطبيق داجني',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // 1. Get Documents Directory
    final dir = await getApplicationDocumentsDirectory();
    // Sanitize filename
    final safeName = employee.name.replaceAll(
      RegExp(r'[^\w\s\u0600-\u06FF]'),
      '',
    );
    final fileName =
        'تقرير_${safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${dir.path}/$fileName');

    // 2. Save the file
    await file.writeAsBytes(await doc.save());

    // 3. Open the file
    // This allows the user to view it and then decide to print or share
    await OpenFile.open(file.path);

    return file.path;
  }

  static pw.Widget _buildInfoRow(
    String label,
    String value, {
    bool isBalance = false,
    double balanceVal = 0,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text(
          value,
          style: isBalance
              ? pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: balanceVal < 0 ? PdfColors.red : PdfColors.blue,
                )
              : null,
        ),
      ],
    );
  }
}
