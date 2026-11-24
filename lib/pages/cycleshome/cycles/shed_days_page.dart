import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:dajn/isar_database/isar_service.dart';
import '../../../isar_database/cycles/models/cycle_day.dart';
import '../../../isar_database/cycles/models/daily_house_stats.dart';
import '../../../isar_database/cycles/models/cycle.dart';
import 'day_details_page.dart';
import 'shed_summary/shed_summary_page.dart';

/// صفحة عرض أيام الدورة لعنبر محدد
/// تعرض قائمة من اليوم 1 إلى عدد أيام الدورة
class ShedDaysPage extends StatefulWidget {
  final int cycleId; // معرف الدورة
  final int shedIndex; // رقم العنبر (1, 2, 3, ...)
  final int cycleDays; // عدد أيام الدورة
  final String shedName; // اسم العنبر (اختياري)

  const ShedDaysPage({
    super.key,
    required this.cycleId,
    required this.shedIndex,
    required this.cycleDays,
    this.shedName = '',
  });

  @override
  State<ShedDaysPage> createState() => _ShedDaysPageState();
}

class _ShedDaysPageState extends State<ShedDaysPage> {
  // الأيام اللي تم تسجيل بيانات فيها
  Map<int, DailyHouseStats> recordedDays = {};
  bool isLoading = true;
  Cycle? cycle;
  int _displayDays = 35; // عدد الأيام المعروضة (قابل للزيادة)

  // ملخص البيانات
  int totalMortality = 0;
  int totalMorningMortality = 0;
  int totalEveningMortality = 0;
  double? lastWeight;
  String? lastMedication;
  DateTime? lastMedicationDate;

  @override
  void initState() {
    super.initState();
    _displayDays = widget.cycleDays;
    _loadData();
  }

  /// تحميل بيانات الدورة والأيام المسجلة
  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      // جلب بيانات الدورة
      cycle = await IsarService().getCycleById(widget.cycleId);

      // جلب كل إحصائيات العنبر
      final allStats = await IsarService().getHouseStatsForCycle(
        widget.cycleId,
      );

      // فلترة للعنبر الحالي فقط
      final shedStats = allStats
          .where((s) => s.houseNumber == widget.shedIndex)
          .toList();

      // تحويل لـ Map حسب رقم اليوم وحساب الإحصائيات
      recordedDays.clear();
      totalMortality = 0;
      totalMorningMortality = 0;
      totalEveningMortality = 0;
      lastWeight = null;
      lastMedication = null;
      lastMedicationDate = null;

      if (cycle != null) {
        DateTime? latestWeightDate;
        DateTime? latestMedDate;

        for (var stat in shedStats) {
          final dayNumber = stat.date.difference(cycle!.startDate).inDays + 1;
          if (dayNumber > 0) {
            recordedDays[dayNumber] = stat;
            totalMortality += stat.mortality;
            totalMorningMortality += stat.morningMortality ?? 0;
            totalEveningMortality += stat.eveningMortality ?? 0;

            // آخر وزن مسجل
            if (stat.averageWeight != null && stat.averageWeight! > 0) {
              if (latestWeightDate == null ||
                  stat.date.isAfter(latestWeightDate)) {
                latestWeightDate = stat.date;
                lastWeight = stat.averageWeight;
              }
            }

            // آخر دواء مستخدم
            if (stat.medications != null && stat.medications!.isNotEmpty) {
              try {
                final meds = jsonDecode(stat.medications!);
                if (meds is List && meds.isNotEmpty) {
                  if (latestMedDate == null ||
                      stat.date.isAfter(latestMedDate)) {
                    latestMedDate = stat.date;
                    lastMedicationDate = stat.date;
                    final firstMed = meds.first;
                    if (firstMed is Map) {
                      lastMedication = firstMed['tradeName']?.toString() ?? 
                                     firstMed['name']?.toString() ?? 
                                     firstMed['activeIngredient']?.toString();
                    }
                  }
                }
              } catch (_) {}
            }
          }
        }
      }
    } catch (e) {
      debugPrint('خطأ في تحميل بيانات العنبر: $e');
    }

    if (mounted) setState(() => isLoading = false);
  }

  /// حالة اليوم: complete, partial, warning, empty
  String _getDayStatus(int dayNumber) {
    if (!recordedDays.containsKey(dayNumber)) {
      return 'empty'; // لم يسجل
    }

    final stat = recordedDays[dayNumber]!;

    // تحذير إذا النافق عالي أو فيه مرض
    if (stat.mortality > 10) {
      return 'warning'; // 🔴
    }

    // بيانات ناقصة: لا يوجد وزن أو علف
    if (stat.averageWeight == null && stat.feedIntake == 0) {
      return 'partial'; // 🟡
    }

    return 'complete'; // 🟢
  }

  /// تحديد لون كارت اليوم حسب الحالة
  Color _getDayColor(int dayNumber) {
    final status = _getDayStatus(dayNumber);
    switch (status) {
      case 'warning':
        return Colors.red[100]!;
      case 'partial':
        return Colors.amber[100]!;
      case 'complete':
        return Colors.green[100]!;
      default:
        return Colors.grey[200]!;
    }
  }

  /// تحديد لون الأيقونة حسب الحالة
  Color _getDayIconColor(int dayNumber) {
    final status = _getDayStatus(dayNumber);
    switch (status) {
      case 'warning':
        return Colors.red;
      case 'partial':
        return Colors.amber[700]!;
      case 'complete':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  /// أيقونة اليوم
  IconData _getDayIcon(int dayNumber) {
    final status = _getDayStatus(dayNumber);
    switch (status) {
      case 'warning':
        return LucideIcons.alertTriangle;
      case 'partial':
        return LucideIcons.alertCircle;
      case 'complete':
        return LucideIcons.checkCircle;
      default:
        return LucideIcons.circle;
    }
  }

  /// فحص إذا اليوم فيه دواء
  bool _hasMedication(int dayNumber) {
    if (!recordedDays.containsKey(dayNumber)) return false;
    final stat = recordedDays[dayNumber]!;
    if (stat.medications == null || stat.medications!.isEmpty) return false;
    try {
      final meds = jsonDecode(stat.medications!);
      return meds is List && meds.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// إضافة يوم جديد
  void _addNewDay() {
    setState(() {
      _displayDays++;
    });
    // تحديث مدة الدورة في قاعدة البيانات
    if (cycle != null) {
      final updatedCycle = cycle!.copyWith(cycleDays: _displayDays);
      IsarService().updateCycle(updatedCycle);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة اليوم $_displayDays'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.shedName.isNotEmpty
        ? widget.shedName
        : 'عنبر ${widget.shedIndex}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Summary Card - بطاقة الملخص
                _buildSummaryCard(),

                // دليل الألوان
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _legendItem(Colors.grey[200]!, 'لم يسجل'),
                      const SizedBox(width: 8),
                      _legendItem(Colors.green[100]!, '🟢 مكتمل'),
                      const SizedBox(width: 8),
                      _legendItem(Colors.amber[100]!, '🟡 ناقص'),
                      const SizedBox(width: 8),
                      _legendItem(Colors.red[100]!, '🔴 تحذير'),
                    ],
                  ),
                ),

                // شبكة الأيام + زر الإضافة
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        // شبكة الأيام
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                childAspectRatio: 1,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                          itemCount: _displayDays,
                          itemBuilder: (context, index) {
                            final dayNumber = index + 1;
                            final hasData = recordedDays.containsKey(dayNumber);
                            final hasMed = _hasMedication(dayNumber);

                            return InkWell(
                              onTap: () => _openDayDetails(dayNumber),
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                decoration: BoxDecoration(
                                  color: _getDayColor(dayNumber),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: hasData
                                        ? _getDayIconColor(dayNumber)
                                        : Colors.grey[400]!,
                                    width: hasData ? 2 : 1,
                                  ),
                                  boxShadow: hasData
                                      ? [
                                          BoxShadow(
                                            color: _getDayIconColor(
                                              dayNumber,
                                            ).withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            _getDayIcon(dayNumber),
                                            size: 18,
                                            color: _getDayIconColor(dayNumber),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '$dayNumber',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: hasData
                                                  ? _getDayIconColor(dayNumber)
                                                  : Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // أيقونة الدواء
                                    if (hasMed)
                                      const Positioned(
                                        top: 2,
                                        left: 2,
                                        child: Text(
                                          '💊',
                                          style: TextStyle(fontSize: 10),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        // زر إضافة يوم جديد
                        InkWell(
                          onTap: _addNewDay,
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue, width: 2),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.plus,
                                  color: Colors.blue,
                                  size: 24,
                                ),
                                Text(
                                  'يوم',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // أزرار الأدوية والأمراض
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: LucideIcons.pill,
                                label: 'الأدوية',
                                color: Colors.teal,
                                onTap: _showMedicationsList,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                icon: LucideIcons.bug,
                                label: 'الأمراض',
                                color: Colors.red[400]!,
                                onTap: _showDiseasesList,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// بطاقة الملخص
  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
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
      child: Column(
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShedSummaryPage(
                    cycleId: widget.cycleId,
                    shedIndex: widget.shedIndex,
                    shedName: widget.shedName.isNotEmpty
                        ? widget.shedName
                        : 'عنبر ${widget.shedIndex}',
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    LucideIcons.table,
                    color: Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'ملخص العنبر',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    LucideIcons.chevronLeft,
                    color: Colors.white70,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _summaryItem(
                icon: LucideIcons.skull,
                label: 'إجمالي النافق',
                value:
                    '$totalMortality (☀️$totalMorningMortality | 🌙$totalEveningMortality)',
              ),
              _summaryItem(
                icon: LucideIcons.scale,
                label: 'آخر وزن',
                value: lastWeight != null ? '${lastWeight!.round()} جم' : '-',
              ),
              _summaryItem(
                icon: LucideIcons.pill,
                label: 'آخر دواء',
                value: lastMedication ?? '-',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// عرض قائمة الأدوية
  void _showMedicationsList() {
    final medications = <Map<String, dynamic>>[];

    for (var entry in recordedDays.entries) {
      final stat = entry.value;
      if (stat.medications != null && stat.medications!.isNotEmpty) {
        try {
          final meds = jsonDecode(stat.medications!);
          if (meds is List) {
            for (var med in meds) {
              if (med is Map) {
                medications.add({
                  'day': entry.key,
                  'date': stat.date,
                  ...Map<String, dynamic>.from(med),
                });
              }
            }
          }
        } catch (_) {}
      }
    }

    // Sort by day descending
    medications.sort((a, b) => (b['day'] as int).compareTo(a['day'] as int));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(LucideIcons.pill, color: Colors.teal),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أدوية العنبر',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.teal[800],
                          ),
                        ),
                        Text(
                          '${medications.length} دواء مسجل',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.teal[600],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.teal),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: medications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.pill,
                              size: 48,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا توجد أدوية مسجلة',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: medications.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final med = medications[index];
                          final dateStr = (med['date'] as DateTime)
                              .toString()
                              .split(' ')[0];

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.teal.withOpacity(0.1),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.teal.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.teal[50],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          'اليوم ${med['day']}',
                                          style: TextStyle(
                                            color: Colors.teal[700],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        dateStr,
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        Expanded(
                                          child: Text(
                                            med['tradeName'] ?? med['name'] ?? med['activeIngredient'] ?? 'غير معروف',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      if (med['type'] != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orange[50],
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: Colors.orange[100]!,
                                            ),
                                          ),
                                          child: Text(
                                            med['type'].toString(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.orange[800],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: [
                                      if (med['dose'] != null &&
                                          med['dose'].toString().isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              LucideIcons.beaker,
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'الجرعة: ${med['dose']}',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[800],
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (med['reason'] != null &&
                                          med['reason'].toString().isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              LucideIcons.stethoscope,
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'السبب: ${med['reason']}',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[800],
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  if (med['notes'] != null &&
                                      med['notes'].toString().isNotEmpty) ...[
                                    const Divider(height: 16),
                                    Text(
                                      med['notes'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// عرض قائمة الأمراض
  void _showDiseasesList() async {
    // جلب الأمراض من قاعدة البيانات
    final diseases = await IsarService().getDiseasesForCycle(widget.cycleId);
    final shedDiseases = diseases
        .where((d) => d.houseNumber == widget.shedIndex)
        .toList();

    // Sort by infection age descending
    shedDiseases.sort(
      (a, b) => (b.infectionAge ?? 0).compareTo(a.infectionAge ?? 0),
    );

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(LucideIcons.bug, color: Colors.red[800]),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أمراض العنبر',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.red[800],
                          ),
                        ),
                        Text(
                          '${shedDiseases.length} حالات مسجلة',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red[600],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: shedDiseases.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.bug,
                              size: 48,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا توجد أمراض مسجلة',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: shedDiseases.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final disease = shedDiseases[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.1),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              disease.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            if (disease.category != null)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 4,
                                                ),
                                                child: Text(
                                                  disease.category!,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.purple[700],
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red[50],
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: Colors.red[100]!,
                                          ),
                                        ),
                                        child: Text(
                                          'عمر: ${disease.infectionAge ?? "?"}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red[800],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Details Grid
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: [
                                      if (disease.treatment != null &&
                                          disease.treatment!.isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              LucideIcons.pill,
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'العلاج: ${disease.treatment}',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[800],
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (disease.response != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getResponseColor(
                                              disease.response!,
                                            ).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            _getResponseText(disease.response!),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: _getResponseColor(
                                                disease.response!,
                                              ),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),

                                  if (disease.description != null &&
                                      disease.description!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      disease.description!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getResponseColor(String response) {
    switch (response) {
      case 'success':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getResponseText(String response) {
    switch (response) {
      case 'success':
        return 'نجح';
      case 'medium':
        return 'تحسن';
      case 'failed':
        return 'فشل';
      default:
        return response;
    }
  }

  /// فتح صفحة تفاصيل اليوم
  Future<void> _openDayDetails(int dayNumber) async {
    if (cycle == null) return;

    // حساب تاريخ اليوم من تاريخ بداية الدورة
    final dayDate = cycle!.startDate.add(Duration(days: dayNumber - 1));

    // الانتقال لصفحة تفاصيل اليوم
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DayDetailsPage(
          cycleId: widget.cycleId,
          shedIndex: widget.shedIndex,
          dayNumber: dayNumber,
          dayDate: dayDate,
          existingData: recordedDays[dayNumber],
        ),
      ),
    );

    // إعادة تحميل البيانات لو رجع بنتيجة
    if (result == true) {
      _loadData();
    }
  }

  /// ويدجت عنصر دليل الألوان
  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: Colors.grey[400]!),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ],
    );
  }
}
