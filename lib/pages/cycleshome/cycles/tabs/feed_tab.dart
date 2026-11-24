import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import '../../../../isar_database/cycles/models/daily_house_stats.dart';
import 'package:dajn/isar_database/isar_service.dart';

/// تبويب العلف المستهلك - يعرض سجل استهلاك العلف بتصميم محسن
class FeedTab extends StatefulWidget {
  final Cycle cycle;
  final int numberOfHouses;

  const FeedTab({super.key, required this.cycle, required this.numberOfHouses});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DailyHouseStats>>(
      future: IsarService().getHouseStatsForCycle(widget.cycle.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allStats = snapshot.data ?? [];

        // تجميع البيانات حسب التاريخ
        final Map<String, List<DailyHouseStats>> groupedByDate = {};
        double grandTotal = 0;
        double starterTotal = 0;
        double growerTotal = 0;
        double finisherTotal = 0;

        for (var stat in allStats) {
          if (stat.feedIntake > 0) {
            final dateKey = stat.date.toIso8601String().split('T')[0];
            if (!groupedByDate.containsKey(dateKey)) {
              groupedByDate[dateKey] = [];
            }
            groupedByDate[dateKey]!.add(stat);
            grandTotal += stat.feedIntake;
            starterTotal += stat.feedStarter ?? 0;
            growerTotal += stat.feedGrower ?? 0;
            finisherTotal += stat.feedFinisher ?? 0;
          }
        }

        final sortedDates = groupedByDate.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddFeedDialog,
            label: const Text('إضافة علف'),
            icon: const Icon(LucideIcons.wheat),
            backgroundColor: Colors.amber[700],
          ),
          body: Column(
            children: [
              // ملخص الإجمالي
              if (grandTotal > 0)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber[600]!, Colors.amber[400]!],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            LucideIcons.wheat,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'إجمالي العلف: ${grandTotal.toStringAsFixed(1)} كجم',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildFeedSummaryItem('بادي', starterTotal),
                          _buildFeedSummaryItem('نامي', growerTotal),
                          _buildFeedSummaryItem('ناهي', finisherTotal),
                        ],
                      ),
                    ],
                  ),
                ),

              // قائمة الأيام
              Expanded(
                child: sortedDates.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: sortedDates.length,
                        itemBuilder: (context, index) {
                          final dateStr = sortedDates[index];
                          final stats = groupedByDate[dateStr]!;
                          final date = DateTime.parse(dateStr);
                          return _buildDateCard(date, stats, index);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedSummaryItem(String label, double value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          '${value.toStringAsFixed(1)} كجم',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.wheat, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لا يوجد علف مسجل',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildDateCard(DateTime date, List<DailyHouseStats> stats, int index) {
    // حساب الإجمالي اليومي
    double dailyTotal = 0;
    for (var stat in stats) {
      dailyTotal += stat.feedIntake;
    }

    // حساب يوم الدورة
    final dayOfCycle = date.difference(widget.cycle.startDate).inDays + 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => _showFeedDetailsDialog(date, stats),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(LucideIcons.wheat, color: Colors.amber[700]),
                ),
                const SizedBox(width: 16),

                // Date & Day Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE d MMMM', 'ar').format(date),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'يوم $dayOfCycle',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Total Amount
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${dailyTotal.toStringAsFixed(1)} كجم',
                      style: TextStyle(
                        color: Colors.amber[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const Row(
                      children: [
                        Text(
                          'اضغط للتفاصيل',
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 10,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// عرض تفاصيل العلف في نافذة منبثقة (Dialog)
  void _showFeedDetailsDialog(DateTime date, List<DailyHouseStats> stats) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.amber[700],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      LucideIcons.wheat,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('EEEE d MMMM', 'ar').format(date),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'تفاصيل استهلاك العلف',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              // Content List
              Flexible(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  shrinkWrap: true,
                  itemCount: stats.length,
                  separatorBuilder: (c, i) => const SizedBox(height: 12),
                  itemBuilder: (c, i) {
                    final stat = stats[i];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[200]!),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row: House # and Total
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.amber[50],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${stat.houseNumber}',
                                      style: TextStyle(
                                        color: Colors.amber[800],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'عنبر ${stat.houseNumber}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.amber[100]!),
                                ),
                                child: Text(
                                  '${stat.feedIntake.toStringAsFixed(1)} كجم',
                                  style: TextStyle(
                                    color: Colors.amber[800],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),

                          // Feed Breakdown
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if ((stat.feedStarter ?? 0) > 0)
                                _buildInfoChip(
                                  'بادي',
                                  userWeight: stat.feedStarter!,
                                ),
                              if ((stat.feedGrower ?? 0) > 0)
                                _buildInfoChip(
                                  'نامي',
                                  userWeight: stat.feedGrower!,
                                ),
                              if ((stat.feedFinisher ?? 0) > 0)
                                _buildInfoChip(
                                  'ناهي',
                                  userWeight: stat.feedFinisher!,
                                ),
                            ],
                          ),

                          // Source Footer
                          if (stat.feedSource != null &&
                              stat.feedSource!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.business,
                                    size: 16,
                                    color: Colors.blueGrey[400],
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'المصدر: ${stat.feedSource}',
                                      style: TextStyle(
                                        color: Colors.blueGrey[700],
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Actions
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showAddFeedDialog(
                            editDate: date,
                            existingStats: stats,
                          );
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('تعديل البيانات'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _deleteDayFeed(date);
                        },
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('حذف اليوم'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          foregroundColor: Colors.red,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'إغلاق',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, {required double userWeight}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label:',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(width: 4),
          Text(
            '$userWeight',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Text(' كجم', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }

  /// حذف علف يوم كامل
  Future<void> _deleteDayFeed(DateTime date) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          'هل تريد حذف علف ${DateFormat('d MMMM', 'ar').format(date)}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final allStats = await IsarService().getHouseStatsForCycle(widget.cycle.id);
    for (var stat in allStats) {
      if (stat.date.year == date.year &&
          stat.date.month == date.month &&
          stat.date.day == date.day &&
          stat.feedIntake > 0) {
        await IsarService().saveDailyHouseStats(
          stat.copyWith(
            feedIntake: 0,
            feedStarter: 0,
            feedGrower: 0,
            feedFinisher: 0,
            feedSource: null,
          ),
        );
      }
    }

    if (mounted) setState(() {});
  }

  /// إظهار حوار إضافة/تعديل العلف
  void _showAddFeedDialog({
    DateTime? editDate,
    List<DailyHouseStats>? existingStats,
  }) {
    DateTime selectedDate = editDate ?? DateTime.now();
    String selectedFeedType = 'بادي';
    int houseCount = widget.numberOfHouses > 0 ? widget.numberOfHouses : 1;

    List<TextEditingController> controllers = List.generate(
      houseCount,
      (i) => TextEditingController(),
    );
    final sourceController =
        TextEditingController(); // Controller for Feed Source

    // تعبئة القيم الموجودة للتعديل - البداية بـ "بادي" افتراضياً
    // سيتم التحديث في updateControllersForType داخل الـ builder
    if (existingStats != null) {
      for (var stat in existingStats) {
        if (stat.houseNumber <= houseCount) {
          double val = stat.feedStarter ?? 0;
          if (val > 0) {
            controllers[stat.houseNumber - 1].text = val.toStringAsFixed(1);
          }
          if (stat.feedSource != null && stat.feedSource!.isNotEmpty) {
            sourceController.text = stat.feedSource!;
          }
        }
      }
    }

    // دالة مساعدة لتحديث القيم عند تغيير النوع
    void updateControllersForType(String type) {
      for (int i = 0; i < houseCount; i++) {
        double val = 0;
        if (existingStats != null) {
          try {
            final stat = existingStats.firstWhere(
              (s) => s.houseNumber == (i + 1),
            );
            if (type == 'بادي') {
              val = stat.feedStarter ?? 0;
            } else if (type == 'نامي') {
              val = stat.feedGrower ?? 0;
            } else if (type == 'ناهي') {
              val = stat.feedFinisher ?? 0;
            }
          } catch (_) {}
        }
        // إذا كانت القيمة 0، نعرض نص فارغ للتسهيل
        controllers[i].text = val > 0 ? val.toStringAsFixed(1) : '';
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(LucideIcons.wheat, color: Colors.amber[700]),
              const SizedBox(width: 10),
              Text(editDate != null ? 'تعديل العلف' : 'إضافة علف'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اختيار التاريخ
                  Card(
                    child: ListTile(
                      title: Text(
                        DateFormat('yyyy-MM-dd').format(selectedDate),
                      ),
                      subtitle: const Text('تاريخ التسجيل'),
                      leading: Icon(
                        Icons.calendar_month,
                        color: Colors.amber[700],
                      ),
                      trailing: editDate != null
                          ? const Icon(Icons.lock, size: 16, color: Colors.grey)
                          : null,
                      onTap: editDate != null
                          ? null
                          : () async {
                              final p = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (p != null) {
                                setDialogState(() => selectedDate = p);
                              }
                            },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Feed Source Input
                  TextField(
                    controller: sourceController,
                    decoration: InputDecoration(
                      labelText: 'مصدر العلف / المورد',
                      prefixIcon: Icon(
                        Icons.business,
                        color: Colors.amber[700],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // اختيار نوع العلف
                  const Text(
                    'نوع العلف:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['بادي', 'نامي', 'ناهي']
                        .map(
                          (type) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: InkWell(
                                onTap: () {
                                  setDialogState(() {
                                    selectedFeedType = type;
                                    updateControllersForType(type);
                                  });
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selectedFeedType == type
                                        ? Colors.amber[100]
                                        : Colors.grey[100],
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selectedFeedType == type
                                          ? Colors.amber[700]!
                                          : Colors.grey[300]!,
                                      width: selectedFeedType == type ? 2 : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      type,
                                      style: TextStyle(
                                        color: selectedFeedType == type
                                            ? Colors.amber[700]
                                            : Colors.grey[600],
                                        fontWeight: selectedFeedType == type
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),

                  // حقول العنابر
                  const Text(
                    'كمية العلف لكل عنبر (كجم):',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(
                    houseCount,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(
                        controller: controllers[i],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'عنبر ${i + 1}',
                          suffixText: 'كجم',
                          prefixIcon: Icon(
                            LucideIcons.wheat,
                            size: 18,
                            color: Colors.amber[700],
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _saveFeed(
                  ctx,
                  selectedDate,
                  selectedFeedType,
                  controllers,
                  sourceController.text,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[700],
                foregroundColor: Colors.white,
              ),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    // Initialize controllers with existing data for the default selectedFeedType
    updateControllersForType(selectedFeedType);
  }

  /// حفظ العلف
  Future<void> _saveFeed(
    BuildContext ctx,
    DateTime selectedDate,
    String selectedFeedType,
    List<TextEditingController> controllers,
    String? source,
  ) async {
    bool anyData = false;
    final db = IsarService();
    final existingList = await db.getHouseStatsForCycle(widget.cycle.id);

    for (int i = 0; i < controllers.length; i++) {
      final houseNum = i + 1;
      final val = double.tryParse(controllers[i].text) ?? 0;

      DailyHouseStats? existing;
      try {
        existing = existingList.firstWhere(
          (e) =>
              e.date.year == selectedDate.year &&
              e.date.month == selectedDate.month &&
              e.date.day == selectedDate.day &&
              e.houseNumber == houseNum,
        );
      } catch (_) {
        existing = null;
      }

      // We should update if:
      // 1. New value > 0 (Adding/Updating)
      // 2. Existing record exists (Might be updating to 0)
      if (val > 0 || existing != null) {
        anyData = true;

        // تحديد القيم الجديدة حسب النوع
        double? newStarter = existing?.feedStarter;
        double? newGrower = existing?.feedGrower;
        double? newFinisher = existing?.feedFinisher;

        // If val is 0, we are effectively clearing this type for this house
        // (assuming user cleared the field)
        if (selectedFeedType == 'بادي') {
          newStarter = val;
        } else if (selectedFeedType == 'نامي') {
          newGrower = val;
        } else if (selectedFeedType == 'ناهي') {
          newFinisher = val;
        }

        // حساب الإجمالي
        final totalFeed =
            (newStarter ?? 0) + (newGrower ?? 0) + (newFinisher ?? 0);

        // Refined Logic for Source:
        String? newSourceStr = existing?.feedSource;
        if (source != null && source.isNotEmpty) {
          if (newSourceStr == null || newSourceStr.isEmpty) {
            newSourceStr = source;
          } else {
            // Split unique sources
            final parts = newSourceStr.split(' - ').toSet();
            parts.add(source);
            newSourceStr = parts.join(' - ');
          }
        }

        final newStats = DailyHouseStats(
          id: existing?.id ?? Isar.autoIncrement,
          houseNumber: houseNum,
          date: selectedDate,
          feedIntake: totalFeed, // الإجمالي المحدث
          feedStarter: newStarter,
          feedGrower: newGrower,
          feedFinisher: newFinisher,
          feedSource: newSourceStr,
          mortality: existing?.mortality ?? 0,
          mortalityType: existing?.mortalityType,
          morningMortality: existing?.morningMortality,
          eveningMortality: existing?.eveningMortality,
          averageWeight: existing?.averageWeight,
          weightDetails: existing?.weightDetails,
          medications: existing?.medications,
          temp: existing?.temp,
          minTemp: existing?.minTemp,
          maxTemp: existing?.maxTemp,
          humidity: existing?.humidity,
          pressure: existing?.pressure,
          fansCount: existing?.fansCount,
          timerFansCount: existing?.timerFansCount,
          fanCapacity: existing?.fanCapacity,
          timerOnSeconds: existing?.timerOnSeconds,
          timerCycleSeconds: existing?.timerCycleSeconds,
          waterConsumption: existing?.waterConsumption,
          notes: existing?.notes,
        );

        await db.saveDailyHouseStatsWithDate(
          newStats,
          widget.cycle.id,
          selectedDate,
        );
      }
    }

    if (anyData) {
      if (ctx.mounted) Navigator.pop(ctx);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('تم حفظ العلف بنجاح'),
            backgroundColor: Colors.green[400],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      if (ctx.mounted) Navigator.pop(ctx);
    }
  }
}
