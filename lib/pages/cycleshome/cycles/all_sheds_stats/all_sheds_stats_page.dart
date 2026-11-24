import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../../../../isar_database/isar_service.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import 'all_sheds_stats_pdf.dart';

/// صفحة إحصائيات كل العنابر - جدول شامل Excel-like
class AllShedsStatsPage extends StatefulWidget {
  final Cycle cycle;

  const AllShedsStatsPage({super.key, required this.cycle});

  @override
  State<AllShedsStatsPage> createState() => _AllShedsStatsPageState();
}

class _AllShedsStatsPageState extends State<AllShedsStatsPage> {
  bool isLoading = true;
  bool _isExporting = false;

  // بيانات كل عنبر
  List<_ShedRow> shedRows = [];

  // الإجماليات
  int totalInitial = 0;
  int totalMortality = 0;
  int totalRemaining = 0;
  double totalFeed = 0;
  double totalWeight = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// تحميل إحصائيات كل العنابر
  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      final allStats = await IsarService().getHouseStatsForCycle(
        widget.cycle.id,
      );

      // تحليل التسكين لكل عنبر
      List<int> initialCounts = [];
      if (widget.cycle.initialBirdsPerHouse != null) {
        try {
          List<dynamic> list = jsonDecode(widget.cycle.initialBirdsPerHouse!);
          initialCounts = list.map((e) => e as int).toList();
        } catch (_) {}
      }

      // تجميع البيانات لكل عنبر
      Map<int, int> mortalityMap = {};
      Map<int, double> feedMap = {};
      Map<int, double> latestWeightMap = {};
      Map<int, DateTime> latestWeightDate = {};
      Map<int, int> daysRecordedMap = {};

      for (var stat in allStats) {
        // النافق
        mortalityMap[stat.houseNumber] =
            (mortalityMap[stat.houseNumber] ?? 0) + stat.mortality;

        // العلف
        feedMap[stat.houseNumber] =
            (feedMap[stat.houseNumber] ?? 0) + stat.feedIntake;

        // عدد الأيام المسجلة
        daysRecordedMap[stat.houseNumber] =
            (daysRecordedMap[stat.houseNumber] ?? 0) + 1;

        // آخر وزن
        if (stat.averageWeight != null && stat.averageWeight! > 0) {
          if (!latestWeightDate.containsKey(stat.houseNumber) ||
              stat.date.isAfter(latestWeightDate[stat.houseNumber]!)) {
            latestWeightDate[stat.houseNumber] = stat.date;
            latestWeightMap[stat.houseNumber] = stat.averageWeight!;
          }
        }
      }

      // حساب عمر الدورة الحالي
      final currentAge =
          DateTime.now().difference(widget.cycle.startDate).inDays + 1;
      final initialWeight = widget.cycle.initialChickWeight ?? 40.0;

      shedRows.clear();
      totalInitial = 0;
      totalMortality = 0;
      totalRemaining = 0;
      totalFeed = 0;
      totalWeight = 0;

      for (int i = 0; i < initialCounts.length; i++) {
        final houseIdx = i + 1;
        final initial = initialCounts[i];
        final mortality = mortalityMap[houseIdx] ?? 0;
        final remaining = initial - mortality;
        final avgWeight = latestWeightMap[houseIdx] ?? initialWeight;
        final feed = feedMap[houseIdx] ?? 0.0;
        final houseWeight = (remaining * avgWeight) / 1000; // كجم
        final daysRecorded = daysRecordedMap[houseIdx] ?? 0;

        // نسبة النافق
        final mortalityPct = initial > 0 ? (mortality / initial * 100) : 0.0;

        // معامل التحويل (FCR)
        double fcr = 0;
        if (houseWeight > 0) {
          fcr = feed / houseWeight;
        }

        totalInitial += initial;
        totalMortality += mortality;
        totalRemaining += remaining;
        totalFeed += feed;
        totalWeight += houseWeight;

        shedRows.add(
          _ShedRow(
            houseNumber: houseIdx,
            initialBirds: initial,
            mortality: mortality,
            mortalityPct: mortalityPct,
            remaining: remaining,
            avgWeight: avgWeight,
            totalWeight: houseWeight,
            totalFeed: feed,
            fcr: fcr,
            daysRecorded: daysRecorded,
            age: currentAge,
          ),
        );
      }
    } catch (e) {
      debugPrint('خطأ في تحميل إحصائيات العنابر: $e');
    }

    if (mounted) setState(() => isLoading = false);
  }

  /// تصدير إلى PDF
  /// تصدير إلى PDF
  Future<void> _exportPdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final pdfBytes = await AllShedsStatsPdf.generateReport(
        cycleName: widget.cycle.name,
        shedRows: shedRows
            .map(
              (r) => {
                'house': r.houseNumber,
                'initial': r.initialBirds,
                'mortality': r.mortality,
                'mortalityPct': r.mortalityPct.toStringAsFixed(1),
                'remaining': r.remaining,
                'avgWeight': r.avgWeight.round(),
                'totalWeight': r.totalWeight.toStringAsFixed(1),
                'totalFeed': r.totalFeed.toStringAsFixed(1),
                'fcr': r.fcr.toStringAsFixed(2),
                'daysRecorded': r.daysRecorded,
                'age': r.age,
              },
            )
            .toList(),
        totals: {
          'initial': totalInitial,
          'mortality': totalMortality,
          'remaining': totalRemaining,
          'totalFeed': totalFeed.toStringAsFixed(1),
          'totalWeight': totalWeight.toStringAsFixed(1),
        },
      );

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final safeName = widget.cycle.name.replaceAll(
        RegExp(r'[^\w\s\u0600-\u06FF]'),
        '',
      );
      final file = File('${directory.path}/Stats_${safeName}_$timestamp.pdf');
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
    return Scaffold(
      appBar: AppBar(
        title: Text('إحصائيات العنابر - ${widget.cycle.name}'),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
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
          : shedRows.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                // ملخص إجمالي
                _buildTotalSummary(),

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

                // زر التصدير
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
            'لا توجد عنابر مسجلة',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  /// ملخص إجمالي
  Widget _buildTotalSummary() {
    final totalMortalityPct = totalInitial > 0
        ? (totalMortality / totalInitial * 100).toStringAsFixed(1)
        : '0';
    final totalFcr = totalWeight > 0
        ? (totalFeed / totalWeight).toStringAsFixed(2)
        : '-';

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'الإجمالي',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _totalStat('التسكين', '$totalInitial'),
              _totalStat('النافق', '$totalMortality ($totalMortalityPct%)'),
              _totalStat('المتبقي', '$totalRemaining'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _totalStat(
                'إجمالي الوزن',
                '${totalWeight.toStringAsFixed(1)} كجم',
              ),
              _totalStat('إجمالي العلف', '${totalFeed.toStringAsFixed(1)} كجم'),
              _totalStat('FCR', totalFcr),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalStat(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        const SizedBox(height: 2),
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
        const Color(0xFF2196F3).withOpacity(0.12),
      ),
      headingTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: Color(0xFF1976D2),
      ),
      dataTextStyle: const TextStyle(fontSize: 12),
      columnSpacing: 20,
      horizontalMargin: 12,
      border: TableBorder.all(
        color: Colors.grey[300]!,
        width: 1,
        borderRadius: BorderRadius.circular(8),
      ),
      columns: const [
        DataColumn(label: Text('العنبر')),
        DataColumn(label: Text('التسكين'), numeric: true),
        DataColumn(label: Text('النافق'), numeric: true),
        DataColumn(label: Text('نسبة النافق %'), numeric: true),
        DataColumn(label: Text('المتبقي'), numeric: true),
        DataColumn(label: Text('متوسط الوزن (جم)'), numeric: true),
        DataColumn(label: Text('إجمالي الوزن (كجم)'), numeric: true),
        DataColumn(label: Text('العلف (كجم)'), numeric: true),
        DataColumn(label: Text('FCR'), numeric: true),
        DataColumn(label: Text('أيام مسجلة'), numeric: true),
      ],
      rows: [
        // صفوف العنابر
        ...shedRows.map((row) {
          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (row.mortalityPct > 10) return Colors.red[50];
              if (row.houseNumber.isOdd) return Colors.grey[50];
              return null;
            }),
            cells: [
              DataCell(
                Text(
                  'عنبر ${row.houseNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataCell(Text('${row.initialBirds}')),
              DataCell(
                Text(
                  '${row.mortality}',
                  style: TextStyle(
                    color: row.mortality > 0 ? Colors.red : Colors.grey,
                  ),
                ),
              ),
              DataCell(
                Text(
                  '${row.mortalityPct.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: row.mortalityPct > 5 ? Colors.red : Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              DataCell(
                Text(
                  '${row.remaining}',
                  style: const TextStyle(color: Colors.green),
                ),
              ),
              DataCell(Text('${row.avgWeight.round()}')),
              DataCell(Text(row.totalWeight.toStringAsFixed(1))),
              DataCell(Text(row.totalFeed.toStringAsFixed(1))),
              DataCell(
                Text(
                  row.fcr.toStringAsFixed(2),
                  style: TextStyle(
                    color: row.fcr > 2.0 ? Colors.orange : Colors.green,
                  ),
                ),
              ),
              DataCell(Text('${row.daysRecorded}')),
            ],
          );
        }),
        // صف الإجمالي
        DataRow(
          color: WidgetStateProperty.all(
            const Color(0xFF2196F3).withOpacity(0.08),
          ),
          cells: [
            const DataCell(
              Text(
                'الإجمالي',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            DataCell(
              Text(
                '$totalInitial',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(
              Text(
                '$totalMortality',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
            DataCell(
              Text(
                totalInitial > 0
                    ? '${(totalMortality / totalInitial * 100).toStringAsFixed(1)}%'
                    : '-',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(
              Text(
                '$totalRemaining',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            const DataCell(Text('-')), // لا يوجد متوسط عام
            DataCell(
              Text(
                totalWeight.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(
              Text(
                totalFeed.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(
              Text(
                totalWeight > 0
                    ? (totalFeed / totalWeight).toStringAsFixed(2)
                    : '-',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataCell(Text('-')),
          ],
        ),
      ],
    );
  }

  /// زر تصدير PDF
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
          backgroundColor: const Color(0xFF2196F3),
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

/// نموذج بيانات صف عنبر
class _ShedRow {
  final int houseNumber;
  final int initialBirds;
  final int mortality;
  final double mortalityPct;
  final int remaining;
  final double avgWeight;
  final double totalWeight;
  final double totalFeed;
  final double fcr;
  final int daysRecorded;
  final int age;

  _ShedRow({
    required this.houseNumber,
    required this.initialBirds,
    required this.mortality,
    required this.mortalityPct,
    required this.remaining,
    required this.avgWeight,
    required this.totalWeight,
    required this.totalFeed,
    required this.fcr,
    required this.daysRecorded,
    required this.age,
  });
}
