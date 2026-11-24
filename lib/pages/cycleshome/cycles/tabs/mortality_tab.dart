import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import '../../../../isar_database/cycles/models/daily_house_stats.dart';
import 'package:dajn/isar_database/isar_service.dart';

/// تبويب النافق - يعرض سجل النافق مع إمكانية إضافة صباحي/مسائي
class MortalityTab extends StatefulWidget {
  final Cycle cycle;
  final int numberOfHouses;

  const MortalityTab({
    super.key,
    required this.cycle,
    required this.numberOfHouses,
  });

  @override
  State<MortalityTab> createState() => _MortalityTabState();
}

class _MortalityTabState extends State<MortalityTab> {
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
        for (var stat in allStats) {
          if (stat.mortality > 0) {
            final dateKey = stat.date.toIso8601String().split('T')[0];
            if (!groupedByDate.containsKey(dateKey)) {
              groupedByDate[dateKey] = [];
            }
            groupedByDate[dateKey]!.add(stat);
          }
        }

        final sortedDates = groupedByDate.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddMortalityDialog,
            label: const Text('إضافة نافق'),
            icon: const Icon(LucideIcons.skull),
            backgroundColor: Colors.red[400],
          ),
          body: sortedDates.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    final dateStr = sortedDates[index];
                    final stats = groupedByDate[dateStr]!;
                    final date = DateTime.parse(dateStr);
                    return _buildDateCard(date, stats);
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.skull, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لا يوجد نافق مسجل',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildDateCard(DateTime date, List<DailyHouseStats> stats) {
    // حساب الإجمالي
    int totalMortality = 0;
    for (var stat in stats) {
      totalMortality += stat.mortality;
    }

    // ترتيب السجلات حسب رقم العنبر
    stats.sort((a, b) => a.houseNumber.compareTo(b.houseNumber));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () => _showDayDetailsDialog(date, stats),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان والإجمالي
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      LucideIcons.skull,
                      color: Colors.red[400],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE d MMMM', 'ar').format(date),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'إجمالي النافق: $totalMortality',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const Divider(height: 24),
              // تفاصيل العنابر
              ...stats.map((stat) {
                final morning = stat.morningMortality ?? 0;
                final evening = stat.eveningMortality ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${stat.houseNumber}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'عنبر ${stat.houseNumber}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const Spacer(),
                      if (morning > 0)
                        Text(
                          '☀️ $morning',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.amber[800],
                          ),
                        ),
                      if (morning > 0 && evening > 0) const SizedBox(width: 8),
                      if (evening > 0)
                        Text(
                          '🌙 $evening',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.indigo[800],
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        '(${stat.mortality})', // Total for this house
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  /// عرض تفاصيل يوم معين
  void _showDayDetailsDialog(DateTime date, List<DailyHouseStats> stats) {
    // حساب الإجماليات
    int totalMortality = 0;
    int totalMorning = 0;
    int totalEvening = 0;

    for (var stat in stats) {
      totalMortality += stat.mortality;
      totalMorning += stat.morningMortality ?? 0;
      totalEvening += stat.eveningMortality ?? 0;
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // العنوان
              // العنوان والإجماليات
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.skull, color: Colors.red[400]),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'نافق ${DateFormat('d MMMM', 'ar').format(date)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red[700],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _shareMortalityData(date, stats),
                          icon: Icon(
                            Icons.share,
                            color: Colors.red[400],
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'مشاركة',
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // الإجماليات
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _totalSummaryItem(
                          'الإجمالي',
                          '$totalMortality',
                          Colors.red,
                        ),
                        _totalSummaryItem(
                          'صباحي ☀️',
                          '$totalMorning',
                          Colors.amber[800]!,
                        ),
                        _totalSummaryItem(
                          'مسائي 🌙',
                          '$totalEvening',
                          Colors.indigo[800]!,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // قائمة التفاصيل
              Flexible(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  shrinkWrap: true,
                  itemCount: stats.length,
                  itemBuilder: (context, index) {
                    final stat = stats[index];
                    return _buildMortalityDetailCard(stat);
                  },
                ),
              ),

              // أزرار الإجراءات
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await _deleteDayMortality(date);
                            },
                            icon: const Icon(Icons.delete, size: 18),
                            label: const Text('حذف اليوم'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: BorderSide(color: Colors.red[200]!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showAddMortalityDialog(
                                editDate: date,
                                existingStats: stats,
                              );
                            },
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('تعديل'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[400],
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _shareMortalityData(date, stats),
                        icon: const Icon(Icons.share, size: 18),
                        label: const Text('مشاركة'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green[700],
                          side: BorderSide(color: Colors.green[300]!),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMortalityDetailCard(DailyHouseStats stat) {
    final morning = stat.morningMortality ?? 0;
    final evening = stat.eveningMortality ?? 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // رقم العنبر
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${stat.houseNumber}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'عنبر ${stat.houseNumber}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              // الإجمالي للعنبر
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${stat.mortality}',
                  style: TextStyle(
                    color: Colors.red[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (morning > 0 || evening > 0) ...[
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: _houseDetailItem(
                    'صباحي ☀️',
                    '$morning',
                    Colors.amber[800]!,
                  ),
                ),
                Container(width: 1, height: 24, color: Colors.grey[300]),
                Expanded(
                  child: _houseDetailItem(
                    'مسائي 🌙',
                    '$evening',
                    Colors.indigo[800]!,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _totalSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _houseDetailItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Future<void> _shareMortalityData(
    DateTime date,
    List<DailyHouseStats> stats,
  ) async {
    final dateStr = DateFormat('EEEE d MMMM yyyy', 'ar').format(date);
    final buffer = StringBuffer();
    buffer.writeln('📊 *تقرير النافق اليومي*');
    buffer.writeln('📅 التاريخ: $dateStr');
    buffer.writeln('━━━━━━━━━━━━━━━');

    int total = 0;
    stats.sort((a, b) => a.houseNumber.compareTo(b.houseNumber));

    for (var stat in stats) {
      if (stat.mortality > 0) {
        buffer.writeln('🏠 عنبر ${stat.houseNumber}: ${stat.mortality}');
        final morning = stat.morningMortality ?? 0;
        final evening = stat.eveningMortality ?? 0;
        if (morning > 0 || evening > 0) {
          buffer.writeln('   (ص: $morning | م: $evening)');
        }
        total += stat.mortality;
      }
    }

    buffer.writeln('━━━━━━━━━━━━━━━');
    buffer.writeln('📊 الإجمالي: $total');

    try {
      await Share.share(buffer.toString(), subject: 'تقرير النافق - $dateStr');
    } catch (e) {
      debugPrint('Error sharing: $e');
    }
  }

  /// حذف نافق يوم كامل
  Future<void> _deleteDayMortality(DateTime date) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          'هل تريد حذف نافق ${DateFormat('d MMMM', 'ar').format(date)}؟',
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
          stat.mortality > 0) {
        await IsarService().saveDailyHouseStats(
          stat.copyWith(mortality: 0, mortalityType: null),
        );
      }
    }

    if (mounted) setState(() {});
  }

  /// إظهار حوار إضافة/تعديل النافق
  void _showAddMortalityDialog({
    DateTime? editDate,
    List<DailyHouseStats>? existingStats,
  }) {
    DateTime selectedDate = editDate ?? DateTime.now();
    String? selectedMortalityType; // صباحي أو مسائي
    int houseCount = widget.numberOfHouses > 0 ? widget.numberOfHouses : 1;

    List<TextEditingController> controllers = List.generate(
      houseCount,
      (i) => TextEditingController(),
    );

    // تعبئة القيم الموجودة للتعديل
    if (existingStats != null) {
      for (var stat in existingStats) {
        if (stat.houseNumber <= houseCount && stat.mortality > 0) {
          controllers[stat.houseNumber - 1].text = stat.mortality.toString();
          selectedMortalityType ??= stat.mortalityType;
        }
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
              Icon(LucideIcons.skull, color: Colors.red[400]),
              const SizedBox(width: 10),
              Text(editDate != null ? 'تعديل النافق' : 'إضافة نافق'),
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
                        color: Colors.red[400],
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

                  // اختيار نوع النافق (صباحي/مسائي)
                  const Text(
                    'نوع النافق *',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _mortalityTypeButton(
                          label: 'صباحي ☀️',
                          type: 'morning',
                          isSelected: selectedMortalityType == 'morning',
                          color: Colors.amber,
                          onTap: () => setDialogState(
                            () => selectedMortalityType = 'morning',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _mortalityTypeButton(
                          label: 'مسائي 🌙',
                          type: 'evening',
                          isSelected: selectedMortalityType == 'evening',
                          color: Colors.indigo,
                          onTap: () => setDialogState(
                            () => selectedMortalityType = 'evening',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // حقول العنابر
                  const Text(
                    'عدد النافق لكل عنبر:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(
                    houseCount,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(
                        controller: controllers[i],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'عنبر ${i + 1}',
                          suffixText: 'طائر',
                          prefixIcon: const Icon(LucideIcons.skull, size: 18),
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
              onPressed: selectedMortalityType == null
                  ? null
                  : () async {
                      await _saveMortality(
                        ctx,
                        selectedDate,
                        selectedMortalityType!,
                        controllers,
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                foregroundColor: Colors.white,
              ),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mortalityTypeButton({
    required String label,
    required String type,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : Colors.grey[600],
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  /// حفظ النافق
  Future<void> _saveMortality(
    BuildContext ctx,
    DateTime selectedDate,
    String mortalityType,
    List<TextEditingController> controllers,
  ) async {
    bool anyData = false;
    final db = IsarService();

    for (int i = 0; i < controllers.length; i++) {
      final val = int.tryParse(controllers[i].text) ?? 0;
      if (val > 0) {
        anyData = true;

        // البحث عن سجل موجود
        final existingList = await db.getHouseStatsForCycle(widget.cycle.id);
        DailyHouseStats? existing;
        try {
          existing = existingList.firstWhere(
            (e) =>
                e.date.year == selectedDate.year &&
                e.date.month == selectedDate.month &&
                e.date.day == selectedDate.day &&
                e.houseNumber == (i + 1),
          );
        } catch (_) {
          existing = null;
        }

        // تحديد القيم الجديدة
        int? newMorning = existing?.morningMortality;
        int? newEvening = existing?.eveningMortality;

        if (mortalityType == 'morning') {
          newMorning = val;
        } else {
          newEvening = val;
        }

        // حساب الإجمالي
        final totalCalc = (newMorning ?? 0) + (newEvening ?? 0);

        final newStats = DailyHouseStats(
          id: existing?.id ?? Isar.autoIncrement,
          houseNumber: i + 1,
          date: selectedDate,
          mortality: totalCalc, // الإجمالي المحدث
          mortalityType: mortalityType, // نحتفظ بآخر نوع تم تعديله (اختياري)
          morningMortality: newMorning,
          eveningMortality: newEvening,
          feedIntake: existing?.feedIntake ?? 0.0,
          feedStarter: existing?.feedStarter,
          feedGrower: existing?.feedGrower,
          feedFinisher: existing?.feedFinisher,
          feedSource: existing?.feedSource,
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
            content: const Text('تم حفظ النافق بنجاح'),
            backgroundColor: Colors.green[400],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
