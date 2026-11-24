import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../../../../isar_database/isar_service.dart';
import '../../../../isar_database/cycles/models/daily_house_stats.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import 'shed_summary_pdf.dart';

/// صفحة ملخص العنبر - عرض البيانات اليومية في جداول Excel-like
class ShedSummaryPage extends StatefulWidget {
  final int cycleId;
  final int shedIndex;
  final String shedName;

  const ShedSummaryPage({
    super.key,
    required this.cycleId,
    required this.shedIndex,
    this.shedName = '',
  });

  @override
  State<ShedSummaryPage> createState() => _ShedSummaryPageState();
}

class _ShedSummaryPageState extends State<ShedSummaryPage> {
  bool isLoading = true;
  Cycle? cycle;
  List<_DayRow> dayRows = [];
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// تحميل البيانات اليومية للعنبر
  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      cycle = await IsarService().getCycleById(widget.cycleId);
      final allStats = await IsarService().getHouseStatsForCycle(
        widget.cycleId,
      );

      // فلترة للعنبر الحالي فقط
      final shedStats =
          allStats.where((s) => s.houseNumber == widget.shedIndex).toList()
            ..sort((a, b) => a.date.compareTo(b.date));

      dayRows.clear();

      if (cycle != null) {
        // حساب النافق التراكمي
        int cumulativeMortality = 0;

        for (var stat in shedStats) {
          final dayNumber = stat.date.difference(cycle!.startDate).inDays + 1;
          if (dayNumber > 0) {
            cumulativeMortality += stat.mortality;

            // تحليل الأدوية
            String medsDisplay = '';
            if (stat.medications != null && stat.medications!.isNotEmpty) {
              try {
                final meds = jsonDecode(stat.medications!);
                if (meds is List && meds.isNotEmpty) {
                  medsDisplay = meds
                      .map((m) {
                        if (m is Map) {
                          String tradeName = m['tradeName']?.toString() ?? m['name']?.toString() ?? '';
                          String activeIngredient = m['activeIngredient']?.toString() ?? '';
                          String s = tradeName;
                          if (activeIngredient.isNotEmpty && tradeName.isNotEmpty) {
                            s += " ($activeIngredient)";
                          } else if (activeIngredient.isNotEmpty) {
                            s = activeIngredient;
                          }
                          if (s.isEmpty) s = 'بدون اسم';
                          if (m['dose'] != null &&
                              m['dose'].toString().isNotEmpty) {
                            s += ' (${m['dose']})';
                          }
                          return s;
                        }
                        return '';
                      })
                      .where((s) => s.isNotEmpty)
                      .join(', ');
                }
              } catch (_) {}
            }

            dayRows.add(
              _DayRow(
                dayNumber: dayNumber,
                date: stat.date,
                mortality: stat.mortality,
                cumulativeMortality: cumulativeMortality,
                morningMortality: stat.morningMortality ?? 0,
                eveningMortality: stat.eveningMortality ?? 0,
                averageWeight: stat.averageWeight,
                feedIntake: stat.feedIntake,
                temp: stat.temp,
                humidity: stat.humidity,
                medications: medsDisplay,
                notes: stat.notes ?? '',
                statId: stat.id,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('خطأ في تحميل ملخص العنبر: $e');
    }

    if (mounted) setState(() => isLoading = false);
  }

  /// تصدير البيانات إلى PDF
  /// تصدير البيانات إلى PDF
  Future<void> _exportPdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final title = widget.shedName.isNotEmpty
          ? widget.shedName
          : 'عنبر ${widget.shedIndex}';

      final pdfBytes = await ShedSummaryPdf.generateReport(
        shedName: title,
        cycleName: cycle?.name ?? '',
        dayRows: dayRows
            .map(
              (r) => {
                'day': r.dayNumber,
                'date': DateFormat('yyyy-MM-dd').format(r.date),
                'mortality': r.mortality,
                'cumulativeMortality': r.cumulativeMortality,
                'morningMortality': r.morningMortality,
                'eveningMortality': r.eveningMortality,
                'weight': r.averageWeight?.round() ?? '-',
                'feed': r.feedIntake > 0
                    ? r.feedIntake.toStringAsFixed(1)
                    : '-',
                'temp': r.temp?.toStringAsFixed(1) ?? '-',
                'humidity': r.humidity?.toStringAsFixed(0) ?? '-',
                'medications': r.medications,
              },
            )
            .toList(),
      );

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final safeTitle = title.replaceAll(RegExp(r'[^\w\s\u0600-\u06FF]'), '');
      final file = File('${directory.path}/${safeTitle}_$timestamp.pdf');
      await file.writeAsBytes(pdfBytes);

      if (!mounted) return;
      _showSuccessDialog(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تصدير PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    if (mounted) setState(() => _isExporting = false);
  }

  void _showSuccessDialog(String path) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.checkCircle, color: Colors.green),
            SizedBox(width: 10),
            Text('تم حفظ التقرير بنجاح'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تم حفظ الملف في المسار التالي:'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(path, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              OpenFile.open(path);
              Navigator.pop(context);
            },
            icon: const Icon(LucideIcons.fileText),
            label: const Text('فتح الملف'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF39C12),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.shedName.isNotEmpty
        ? 'ملخص ${widget.shedName}'
        : 'ملخص عنبر ${widget.shedIndex}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          // زر تصدير PDF
          IconButton(
            onPressed: _isExporting ? null : _exportPdf,
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(LucideIcons.fileText),
            tooltip: 'تصدير PDF',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dayRows.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                // ملخص سريع
                _buildQuickSummary(),

                // الجدول الرئيسي
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(8),
                      child: _buildDataTable(),
                    ),
                  ),
                ),

                // زر تصدير PDF
                _buildExportButton(),
              ],
            ),
    );
  }

  /// حالة فارغة
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.table, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'لا توجد بيانات مسجلة لهذا العنبر',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
          const SizedBox(height: 8),
          Text(
            'قم بتسجيل بيانات يومية أولاً',
            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  /// ملخص سريع أعلى الصفحة
  Widget _buildQuickSummary() {
    final totalMortality = dayRows.isNotEmpty
        ? dayRows.last.cumulativeMortality
        : 0;
    final lastWeight = dayRows
        .lastWhere(
          (r) => r.averageWeight != null && r.averageWeight! > 0,
          orElse: () => dayRows.first,
        )
        .averageWeight;
    final totalFeed = dayRows.fold<double>(0, (sum, r) => sum + r.feedIntake);
    final daysRecorded = dayRows.length;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF39C12), Colors.orangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _quickStat(LucideIcons.calendar, 'الأيام', '$daysRecorded'),
          _quickStat(LucideIcons.skull, 'إجمالي النافق', '$totalMortality'),
          _quickStat(
            LucideIcons.scale,
            'آخر وزن',
            lastWeight != null ? '${lastWeight.round()} جم' : '-',
          ),
          _quickStat(
            LucideIcons.wheat,
            'إجمالي العلف',
            '${totalFeed.toStringAsFixed(1)} كجم',
          ),
        ],
      ),
    );
  }

  Widget _quickStat(IconData icon, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// جدول البيانات الرئيسي (Excel-like)
  Widget _buildDataTable() {
    return DataTable(
      headingRowColor: WidgetStateProperty.all(
        const Color(0xFFF39C12).withOpacity(0.15),
      ),
      headingTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: Color(0xFFF39C12),
      ),
      dataTextStyle: const TextStyle(fontSize: 12),
      columnSpacing: 16,
      horizontalMargin: 12,
      border: TableBorder.all(
        color: Colors.grey[300]!,
        width: 1,
        borderRadius: BorderRadius.circular(8),
      ),
      columns: const [
        DataColumn(label: Text('اليوم')),
        DataColumn(label: Text('التاريخ')),
        DataColumn(label: Text('النافق'), numeric: true),
        DataColumn(label: Text('☀️ صباحي'), numeric: true),
        DataColumn(label: Text('🌙 مسائي'), numeric: true),
        DataColumn(label: Text('تراكمي'), numeric: true),
        DataColumn(label: Text('الوزن (جم)'), numeric: true),
        DataColumn(label: Text('العلف (كجم)'), numeric: true),
        DataColumn(label: Text('الحرارة °م'), numeric: true),
        DataColumn(label: Text('الرطوبة %'), numeric: true),
        DataColumn(label: Text('الأدوية')),
      ],
      rows: dayRows.map((row) {
        final dateStr = DateFormat('MM/dd').format(row.date);
        return DataRow(
          color: WidgetStateProperty.resolveWith<Color?>((states) {
            if (row.mortality > 10) {
              return Colors.red[50];
            }
            if (row.dayNumber.isOdd) {
              return Colors.grey[50];
            }
            return null;
          }),
          cells: [
            DataCell(
              Text(
                '${row.dayNumber}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(Text(dateStr)),
            DataCell(
              Text(
                row.mortality > 0 ? '${row.mortality}' : '-',
                style: TextStyle(
                  color: row.mortality > 0 ? Colors.red : Colors.grey,
                  fontWeight: row.mortality > 10
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            DataCell(
              Text(
                row.morningMortality > 0 ? '${row.morningMortality}' : '-',
                style: TextStyle(
                  color: row.morningMortality > 0 ? Colors.orange : Colors.grey,
                ),
              ),
            ),
            DataCell(
              Text(
                row.eveningMortality > 0 ? '${row.eveningMortality}' : '-',
                style: TextStyle(
                  color: row.eveningMortality > 0 ? Colors.indigo : Colors.grey,
                ),
              ),
            ),
            DataCell(
              Text(
                '${row.cumulativeMortality}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            DataCell(
              Text(
                row.averageWeight != null && row.averageWeight! > 0
                    ? '${row.averageWeight!.round()}'
                    : '-',
                style: TextStyle(
                  color: row.averageWeight != null ? Colors.blue : Colors.grey,
                ),
              ),
            ),
            DataCell(
              Text(
                row.feedIntake > 0 ? row.feedIntake.toStringAsFixed(1) : '-',
              ),
            ),
            DataCell(
              Text(row.temp != null ? row.temp!.toStringAsFixed(1) : '-'),
            ),
            DataCell(
              Text(row.humidity != null ? '${row.humidity!.round()}' : '-'),
            ),
            DataCell(
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(
                  row.medications.isNotEmpty ? row.medications : '-',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: row.medications.isNotEmpty
                        ? Colors.teal
                        : Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  /// زر تصدير PDF أسفل الصفحة
  Widget _buildExportButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: ElevatedButton.icon(
        onPressed: _isExporting ? null : _exportPdf,
        icon: _isExporting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(LucideIcons.download),
        label: Text(_isExporting ? 'جاري التصدير...' : 'تصدير البيانات PDF'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF39C12),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// نموذج بيانات صف في الجدول
class _DayRow {
  final int dayNumber;
  final DateTime date;
  final int mortality;
  final int cumulativeMortality;
  final int morningMortality;
  final int eveningMortality;
  final double? averageWeight;
  final double feedIntake;
  final double? temp;
  final double? humidity;
  final String medications;
  final String notes;
  final int statId;

  _DayRow({
    required this.dayNumber,
    required this.date,
    required this.mortality,
    required this.cumulativeMortality,
    required this.morningMortality,
    required this.eveningMortality,
    this.averageWeight,
    required this.feedIntake,
    this.temp,
    this.humidity,
    required this.medications,
    required this.notes,
    required this.statId,
  });
}
