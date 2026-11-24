import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../isar_database/cycles/models/cycle.dart';
import '../../../isar_database/cycles/models/cycle_day.dart';
import '../../../isar_database/cycles/models/daily_house_stats.dart';
import 'package:dajn/isar_database/isar_service.dart';
import 'dialogs/weight_calculator_dialog.dart';
import '../../../isar_database/cycles/models/disease.dart';
// تم حذف import 'tabs/ventilation_tab.dart' - قسم التهوية محذوف
import 'tabs/diseases_tab.dart';
import 'tabs/medications_tab.dart';
import 'tabs/mortality_tab.dart';
import 'tabs/feed_tab.dart';
import 'utils/performance_calculator.dart';
import 'shed_days_page.dart'; // صفحة أيام العنبر الجديدة
import 'all_sheds_stats/all_sheds_stats_page.dart'; // صفحة إحصائيات كل العنابر
import 'package:share_plus/share_plus.dart';

class CycleDetailsPage extends StatefulWidget {
  final Cycle cycle;

  const CycleDetailsPage({super.key, required this.cycle});

  @override
  State<CycleDetailsPage> createState() => _CycleDetailsPageState();
}

class _CycleDetailsPageState extends State<CycleDetailsPage> {
  // General Tab Controllers
  late TextEditingController numberOfBirdsController;
  late TextEditingController
  weightAtSaleController; // Used for "Total Weight" display now
  late TextEditingController initialChickWeightController;

  // Cache for stats
  Map<int, Map<String, dynamic>> houseAggregates = {};
  double totalCurrentFarmWeight = 0;
  double totalCurrentFarmFeed = 0;
  double _epef = 0;
  double _fcr = 0;
  double _livabilityPct = 0;
  late Cycle _cycle; // Mutable cycle reference
  Timer? _autoSaveTimer; // مؤقت الحفظ التلقائي

  @override
  void initState() {
    super.initState();
    _cycle = widget.cycle; // Initialize mutable cycle
    numberOfBirdsController = TextEditingController(
      text: widget.cycle.numberOfBirds?.toString(),
    );
    // weightAtSaleController will display the CALCULATED total weight, or manual entry if we wanted.
    // But user asked to calculate it. We will use a separate variable for calculation
    // and maybe use this controller just for legacy "Weight at Sale" if they still want to edit it?
    // User said: "In the field where 'Weight at Sale' is written, I want Total Weight".
    // So I will make that field Read Only or just a display.
    weightAtSaleController = TextEditingController(
      text: widget.cycle.weightAtSale?.toString(),
    );
    initialChickWeightController = TextEditingController(
      text: widget.cycle.initialChickWeight?.toString(),
    );

    _loadHouseAggregates();

    // إضافة مستمعين للحفظ التلقائي
    numberOfBirdsController.addListener(_onFieldChanged);
    initialChickWeightController.addListener(_onFieldChanged);
  }

  /// معالجة تغيير الحقول - حفظ تلقائي بعد 500ms
  void _onFieldChanged() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 500), () {
      _updateGeneralInfo();
    });
  }

  Future<void> _loadHouseAggregates() async {
    final allStats = await IsarService().getHouseStatsForCycle(widget.cycle.id);

    // 1. Calculate Mortality & Find Latest Weight per House
    Map<int, int> mortalityMap = {};
    Map<int, double> latestWeightMap = {};
    Map<int, DateTime> latestWeightDate = {};
    Map<int, double> feedMap = {};

    for (var stat in allStats) {
      // Mortality Accumulation
      // Note: mortality is int (not nullable) in new model, so no need for null check if defaults to 0
      mortalityMap[stat.houseNumber] =
          (mortalityMap[stat.houseNumber] ?? 0) + stat.mortality;

      // Feed Accumulation per House
      // feedIntake is double (not nullable) in new model, defaults to 0.0
      feedMap[stat.houseNumber] =
          (feedMap[stat.houseNumber] ?? 0) + stat.feedIntake;

      // Latest Weight Logic
      // averageWeight is nullable
      if (stat.averageWeight != null && stat.averageWeight! > 0) {
        if (!latestWeightDate.containsKey(stat.houseNumber) ||
            stat.date.isAfter(latestWeightDate[stat.houseNumber]!)) {
          latestWeightDate[stat.houseNumber] = stat.date;
          latestWeightMap[stat.houseNumber] = stat.averageWeight!;
        }
      }
    }

    // 2. Parse Initial Counts
    List<int> initialCounts = [];
    if (widget.cycle.initialBirdsPerHouse != null) {
      try {
        List<dynamic> list = jsonDecode(widget.cycle.initialBirdsPerHouse!);
        initialCounts = list.map((e) => e as int).toList();
      } catch (e) {
        // Ignore json decoding error
      }
    }

    // 3. Aggregate
    houseAggregates.clear();
    double tempTotalWeight = 0;
    double tempTotalFeed = 0; // Temp feed var

    // Calculate total feed from allStats directly
    for (var stat in allStats) {
      tempTotalFeed += stat.feedIntake;
    }
    double initialChickWeight =
        double.tryParse(initialChickWeightController.text) ??
        40.0; // Default 40g

    for (int i = 0; i < initialCounts.length; i++) {
      int houseIdx = i + 1;
      int initial = initialCounts[i];
      int mort = mortalityMap[houseIdx] ?? 0;
      int remaining = initial - mort;

      // Calc weight for this house
      // If no weight recorded, use initialChickWeight
      double avgWeight = latestWeightMap[houseIdx] ?? initialChickWeight;
      // Total weight in house (grams)
      double houseTotalWeight = remaining * avgWeight;

      tempTotalWeight += houseTotalWeight;

      houseAggregates[houseIdx] = {
        'initial': initial,
        'mortality': mort,
        'remaining': remaining,
        'avgWeight': avgWeight,
        'houseTotalWeight': houseTotalWeight,
        'totalFeed': feedMap[houseIdx] ?? 0.0,
      };
    }

    totalCurrentFarmWeight = tempTotalWeight;
    totalCurrentFarmFeed = tempTotalFeed;

    // --- EPEF Calculations ---
    int totalInitialBirds = 0;
    int totalMortality = 0;
    for (var count in initialCounts) {
      totalInitialBirds += count;
    }
    // If initialBirdsPerHouse didn't work, use totals
    if (totalInitialBirds == 0 && widget.cycle.numberOfBirds != null) {
      totalInitialBirds = widget.cycle.numberOfBirds!;
    }

    for (var mort in mortalityMap.values) {
      totalMortality += mort;
    }

    _livabilityPct = PerformanceCalculator.calculateLivability(
      initialBirds: totalInitialBirds,
      mortality: totalMortality,
    );

    // FCR = Total Feed (kg) / Total Live Weight (kg)
    // totalCurrentFarmWeight is in Grams (based on logic above), so convert to KG
    _fcr = PerformanceCalculator.calculateFCR(
      totalFeed: totalCurrentFarmFeed,
      totalLiveWeight: totalCurrentFarmWeight / 1000.0,
    );

    // EPEF
    // Age = Use sale age if set, otherwise use days since start
    double ageDays;
    if (_cycle.saleStartAge != null &&
        _cycle.saleDuration != null &&
        _cycle.saleDuration! > 0) {
      // Average Sale Age = Start + (Duration - 1) / 2
      ageDays = _cycle.saleStartAge! + (_cycle.saleDuration! - 1) / 2.0;
    } else {
      ageDays = DateTime.now().difference(_cycle.startDate).inDays + 1.0;
    }
    if (ageDays < 1) ageDays = 1;

    // Avg Weight in Kg
    // Farm Average Weight = totalCurrentFarmWeight / (totalInitialBirds - totalMortality)
    int totalRemaining = totalInitialBirds - totalMortality;
    double avgWeightKg = 0;
    if (totalRemaining > 0) {
      avgWeightKg = (totalCurrentFarmWeight / totalRemaining) / 1000.0;
    }

    _epef = PerformanceCalculator.calculateEPEF(
      livabilityPercent: _livabilityPct,
      avgWeightKg: avgWeightKg,
      ageDays: ageDays,
      fcr: _fcr,
    );

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    numberOfBirdsController.removeListener(_onFieldChanged);
    initialChickWeightController.removeListener(_onFieldChanged);
    numberOfBirdsController.dispose();
    weightAtSaleController.dispose();
    initialChickWeightController.dispose();
    super.dispose();
  }

  /// Show dialog to set sale age for EPEF calculation
  void _showSaleAgeDialog() {
    final startAgeController = TextEditingController(
      text: (_cycle.saleStartAge ?? 35).toString(),
    );
    final durationController = TextEditingController(
      text: (_cycle.saleDuration ?? 1).toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.calendar, color: Colors.blue),
            SizedBox(width: 8),
            Text('متوسط عمر البيع', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: startAgeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'عمر بداية البيع (يوم)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(LucideIcons.calendarRange),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'مدة البيع (عدد الأيام)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(LucideIcons.timer),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'مثال: إذا كان البيع من عمر 35 لمدة 3 أيام، سيكون المتوسط = 36 يوم',
                style: TextStyle(fontSize: 11, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final startAge = int.tryParse(startAgeController.text);
              final duration = int.tryParse(durationController.text);

              if (startAge != null && duration != null && duration > 0) {
                final nav = Navigator.of(ctx); // Capture before await
                final updatedCycle = _cycle.copyWith(
                  saleStartAge: startAge,
                  saleDuration: duration,
                );
                await IsarService().updateCycle(updatedCycle);
                _cycle = updatedCycle;
                _loadHouseAggregates();
                nav.pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateGeneralInfo() async {
    final updatedCycle = widget.cycle.copyWith(
      numberOfBirds: int.tryParse(numberOfBirdsController.text),
      weightAtSale: double.tryParse(weightAtSaleController.text),
      initialChickWeight: double.tryParse(initialChickWeightController.text),
    );

    await IsarService().updateCycle(updatedCycle);

    // Reload to refresh calculations if initial weight changed
    _loadHouseAggregates();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث المعلومات العامة')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.cycle.name),
          backgroundColor: const Color(0xFFF39C12),
          foregroundColor: Colors.white,
          centerTitle: true,
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'عام'),
              Tab(text: 'النافق'),
              Tab(text: 'متوسط الوزن'),
              Tab(text: 'العلف المستهلك'),
              Tab(text: 'الأدوية'),
              Tab(text: 'الأمراض'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildGeneralTab(),
            MortalityTab(
              cycle: widget.cycle,
              numberOfHouses: widget.cycle.numberOfHouses ?? 0,
            ),
            _buildDailyRecordTab(
              RecordType.weight,
              'سجل الأوزان',
              LucideIcons.scale,
            ),
            FeedTab(
              cycle: widget.cycle,
              numberOfHouses: widget.cycle.numberOfHouses ?? 0,
            ),
            MedicationsTab(
              cycle: widget.cycle,
              numberOfHouses: widget.cycle.numberOfHouses ?? 0,
            ),
            DiseasesTab(
              cycle: widget.cycle,
              numberOfHouses: widget.cycle.numberOfHouses ?? 0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneralTab() {
    // Format total averageWeight: if > 1000 kg, show tons? Or just KG.
    // Calculations involved Grams * Count = Grams.
    double weightInKg = totalCurrentFarmWeight / 1000.0;
    String weightDisplay = '${weightInKg.toStringAsFixed(1)} كجم';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCard(
            title: 'المعلومات الأساسية',
            children: [
              // Layout Request: Houses Check, Weight BELOW it.
              _buildReadOnlyField(
                label: 'عدد العنابر',
                value: '${widget.cycle.numberOfHouses ?? 1}',
                icon: Icons.home_work,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: initialChickWeightController,
                label: 'وزن الكتكوت عند الاستلام (جم)',
                icon: LucideIcons.scale,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: numberOfBirdsController,
                label: 'إجمالي عدد التسكين',
                icon: LucideIcons.users,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              // Replaced "Weight at Sale" with "Total Weight" (Read Only / Calculated)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.scale, color: Colors.green),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'إجمالي الوزن الحالي (تقديري)',
                          style: TextStyle(fontSize: 12, color: Colors.green),
                        ),
                        Text(
                          weightDisplay,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              // Total Feed Display
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.wheat, color: Colors.orange),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'إجمالي العلف المستهلك',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                        Text(
                          '${totalCurrentFarmFeed.toStringAsFixed(1)} كجم',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              // EPEF Card - Interactive
              InkWell(
                onTap: _showSaleAgeDialog,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    border: Border.all(color: Colors.blue),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(LucideIcons.barChart2, color: Colors.blue),
                          const SizedBox(width: 8),
                          const Text(
                            'معامل الكفاءة الأوروبي (EPEF)',
                            style: TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                          const Spacer(),
                          Text(
                            _epef.toStringAsFixed(0),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      Divider(color: Colors.blue.withOpacity(0.3)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text(
                                'المعامل (FCR)',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                _fcr.toStringAsFixed(2),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text(
                                'الحيوية %',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                '${_livabilityPct.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (houseAggregates.isNotEmpty) ...[
            const Text(
              'احصائيات العنابر',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.60,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: houseAggregates.length,
              itemBuilder: (context, index) {
                int houseIdx = index + 1;
                if (!houseAggregates.containsKey(houseIdx)) {
                  return const SizedBox();
                }
                final data = houseAggregates[houseIdx]!;
                final avgWeight = data['avgWeight'] as double;
                final remaining = data['remaining'] as int;
                final totalWeight =
                    (avgWeight * remaining) / 1000; // Convert to kg
                return Card(
                  elevation: 3,
                  shadowColor: Colors.orange.withOpacity(0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    // تم تغيير الضغط ليفتح صفحة أيام العنبر بدلاً من الديالوج
                    onTap: () => _openShedDaysPage(houseIdx),
                    child: Column(
                      children: [
                        // Header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFF39C12), Colors.orangeAccent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'عنبر $houseIdx',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const Icon(
                                LucideIcons.home,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                        // Body
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // Info Rows
                                _buildIconStatRow(
                                  LucideIcons.users,
                                  'تسكين',
                                  '${data['initial']}',
                                  Colors.blueGrey,
                                ),
                                _buildIconStatRow(
                                  LucideIcons.skull,
                                  'نافق',
                                  '${data['mortality']}',
                                  Colors.red,
                                ),
                                _buildIconStatRow(
                                  LucideIcons.checkCircle,
                                  'متبقي',
                                  '${data['remaining']}',
                                  Colors.green,
                                ),
                                const Divider(height: 8),
                                _buildIconStatRow(
                                  LucideIcons.scale,
                                  'متوسط',
                                  '${avgWeight.round()} جم',
                                  Colors.blue,
                                ),
                                _buildIconStatRow(
                                  LucideIcons.dumbbell,
                                  'إجمالي',
                                  '${totalWeight.toStringAsFixed(1)} كجم',
                                  const Color(0xFFF39C12),
                                ),
                                _buildIconStatRow(
                                  LucideIcons.wheat,
                                  'علف',
                                  '${(data['totalFeed'] as double).toStringAsFixed(1)} كجم',
                                  Colors.brown,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // زر عرض إحصائيات كل العنابر
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AllShedsStatsPage(cycle: widget.cycle),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.table),
                label: const Text('عرض إحصائيات كل العنابر'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // تم حذف زر حفظ التغييرات - الحفظ تلقائي الآن
        ],
      ),
    );
  }

  Widget _statRow(
    String label,
    String value, {
    bool isBad = false,
    bool isGood = false,
  }) {
    Color color = Colors.black87;
    if (isBad) color = Colors.red;
    if (isGood) color = Colors.green;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildIconStatRow(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // --- فتح صفحة أيام العنبر ---
  // --- فتح صفحة أيام العنبر ---
  /// الانتقال لصفحة أيام العنبر عند الضغط على كارت العنبر
  void _openShedDaysPage(int houseNumber) async {
    // حساب عمر الدورة الحالي
    final ageDays =
        DateTime.now().difference(widget.cycle.startDate).inDays + 1;

    // تحديد عدد الأيام المعروضة: نستخدم مدة الدورة المخططة
    // إلا إذا كان عمر الدورة الحالي أكبر منها (مثلاً الدورة استمرت أكثر من المتوقع)
    int displayDays = widget.cycle.cycleDays;
    if (ageDays > displayDays) {
      displayDays = ageDays;
    }

    // تأكيد أن العدد لا يقل عن 1 لتجنب الأخطاء
    if (displayDays < 1) displayDays = 1;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShedDaysPage(
          cycleId: widget.cycle.id,
          shedIndex: houseNumber,
          cycleDays: displayDays,
          shedName: 'عنبر $houseNumber',
        ),
      ),
    );
    if (result == true && mounted) {
      _loadHouseAggregates();
    }
  }

  void _showHouseDetailsDialog(int houseNumber) async {
    final allStats = await IsarService().getHouseStatsForCycle(widget.cycle.id);

    // Filter stats for this house only
    final houseStats =
        allStats.where((s) => s.houseNumber == houseNumber).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    // Calculate cycle age for each record
    final startDate = widget.cycle.startDate;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'بيانات عنبر $houseNumber',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF39C12),
                ),
              ),
              const Divider(),
              if (houseStats.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('لا توجد بيانات مسجلة لهذا العنبر'),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFF39C12).withOpacity(0.2),
                        ),
                        columnSpacing: 20,
                        columns: const [
                          DataColumn(
                            label: Text(
                              'اليوم',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'النافق',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'العلف',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الوزن',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الأدوية',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                        rows: houseStats.map((stat) {
                          final dayAge =
                              stat.date.difference(startDate).inDays + 1;
                          String medsDisplay = '-';
                          if (stat.medications != null &&
                              stat.medications!.isNotEmpty) {
                            try {
                              final json = jsonDecode(stat.medications!);
                              if (json is Map) {
                                // Show name and dose
                                medsDisplay = json['name'] ?? '';
                                if (json['dose'] != null &&
                                    json['dose'].toString().isNotEmpty) {
                                  medsDisplay += ' (${json['dose']})';
                                }
                              } else if (json is List) {
                                // Multiple meds - show all names with doses
                                medsDisplay = json
                                    .map((m) {
                                      String s = m['name'] ?? '';
                                      if (m['dose'] != null &&
                                          m['dose'].toString().isNotEmpty) {
                                        s += ' (${m['dose']})';
                                      }
                                      return s;
                                    })
                                    .join(', ');
                              } else {
                                medsDisplay = stat.medications!;
                              }
                            } catch (e) {
                              medsDisplay = stat.medications!;
                            }
                          }
                          return DataRow(
                            cells: [
                              DataCell(Text('يوم $dayAge')),
                              DataCell(
                                Text(
                                  stat.mortality > 0
                                      ? '${stat.mortality}'
                                      : '-',
                                  style: TextStyle(
                                    color: stat.mortality > 0
                                        ? Colors.red
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  stat.feedIntake > 0
                                      ? '${stat.feedIntake}'
                                      : '-',
                                ),
                              ),
                              DataCell(
                                Text(
                                  stat.averageWeight != null &&
                                          stat.averageWeight! > 0
                                      ? '${stat.averageWeight!.round()}'
                                      : '-',
                                ),
                              ),
                              DataCell(
                                Text(
                                  medsDisplay,
                                  style: TextStyle(
                                    color: medsDisplay != '-'
                                        ? Colors.purple
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF39C12),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('إغلاق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Medications Day Details Dialog ---
  void _showMedsDayDialog(DateTime date, List<DailyHouseStats> stats) {
    final houseCount = widget.cycle.numberOfHouses ?? 1;

    // Collect all medications by time for each house
    Map<String, Map<int, List<Map<String, dynamic>>>> medsByTimeAndHouse = {};

    for (var stat in stats) {
      if (stat.medications == null || stat.medications!.isEmpty) continue;

      try {
        final json = jsonDecode(stat.medications!);
        List<Map<String, dynamic>> medsList = [];

        if (json is List) {
          medsList = List<Map<String, dynamic>>.from(json);
        } else if (json is Map) {
          medsList.add(Map<String, dynamic>.from(json));
        }

        for (var med in medsList) {
          final time = med['time'] ?? '00:00';
          if (!medsByTimeAndHouse.containsKey(time)) {
            medsByTimeAndHouse[time] = {};
          }
          if (!medsByTimeAndHouse[time]!.containsKey(stat.houseNumber)) {
            medsByTimeAndHouse[time]![stat.houseNumber] = [];
          }
          medsByTimeAndHouse[time]![stat.houseNumber]!.add(med);
        }
      } catch (e) {
        // Ignore parse errors
      }
    }

    // Sort times
    final sortedTimes = medsByTimeAndHouse.keys.toList()..sort();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
            maxWidth: MediaQuery.of(context).size.width * 0.95,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 32),
                  Text(
                    'أدوية يوم ${DateFormat('d MMMM', 'ar').format(date)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9C27B0),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const Divider(),
              if (sortedTimes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('لا توجد أدوية مسجلة لهذا اليوم'),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: sortedTimes.map((time) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Time header
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF9C27B0,
                                  ).withOpacity(0.1),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(8),
                                    topRight: Radius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time,
                                      size: 18,
                                      color: Color(0xFF9C27B0),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'الساعة $time',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF9C27B0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Houses grid
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: List.generate(houseCount, (i) {
                                    final houseIdx = i + 1;
                                    final meds =
                                        medsByTimeAndHouse[time]?[houseIdx] ??
                                        [];

                                    if (meds.isEmpty) {
                                      return SizedBox(
                                        width: 110,
                                        child: Chip(
                                          label: Text(
                                            'عنبر $houseIdx: -',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          backgroundColor: Colors.grey.shade100,
                                        ),
                                      );
                                    }

                                    return GestureDetector(
                                      onTap: () => _showEditMedDialog(
                                        ctx,
                                        date,
                                        houseIdx,
                                        time,
                                        meds,
                                        stats,
                                      ),
                                      child: SizedBox(
                                        width: 160,
                                        child: Card(
                                          color: Colors.purple.shade50,
                                          child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'عنبر $houseIdx',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    const Icon(
                                                      Icons.edit,
                                                      size: 14,
                                                      color: Colors.purple,
                                                    ),
                                                  ],
                                                ),
                                                ...meds.map(
                                                  (med) => Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 4,
                                                        ),
                                                    child: Text(
                                                      '${med['name']} (${med['dose'] ?? 'بدون جرعة'})',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _deleteDateRecord(date, RecordType.meds);
                      },
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 18,
                      ),
                      label: const Text(
                        'حذف اليوم',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showAddMedsDialog();
                      },
                      icon: const Icon(Icons.add, size: 18),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C27B0),
                        foregroundColor: Colors.white,
                      ),
                      label: const Text('إضافة دواء'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWeightDetailsDialog(DateTime date, List<DailyHouseStats> stats) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 550),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // الهيدر
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF7E6), // برتقالي فاتح جداً
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.scale, color: Color(0xFFF39C12)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'أوزان ${DateFormat('d MMMM', 'ar').format(date)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE67E22),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _shareWeightData(date, stats),
                          icon: const Icon(
                            Icons.share,
                            color: Color(0xFFF39C12),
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
                  ],
                ),
              ),

              // قائمة التفاصيل
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: stats.map((stat) {
                      // استخراج التفاصيل من الحقل الجديد أو الملاحظات (للتوافق القديم)
                      Map<String, dynamic>? details;
                      try {
                        if (stat.weightDetails != null) {
                          details = jsonDecode(stat.weightDetails!);
                        } else if (stat.notes != null &&
                            stat.notes!.startsWith('{')) {
                          details = jsonDecode(stat.notes!);
                        }
                      } catch (_) {}

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'عنبر ${stat.houseNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFFF39C12),
                                ),
                              ),
                              const Divider(),
                              if (details != null) ...[
                                _detailRow(
                                  'عدد الوزنات:',
                                  '${details['numberOfWeighings']}',
                                ),
                                _detailRow(
                                  'الفراخ/وزنة:',
                                  '${details['birdsPerWeighing']}',
                                ),
                                _detailRow(
                                  'إجمالي الطيور:',
                                  '${details['totalBirds']}',
                                ),
                                const Divider(height: 12),
                                if (details['individualWeights'] is List) ...[
                                  const Text(
                                    'تفاصيل الوزنات (جم):',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 4,
                                    children:
                                        (details['individualWeights'] as List)
                                            .map(
                                              (w) => Chip(
                                                label: Text('$w'),
                                                backgroundColor:
                                                    Colors.grey.shade200,
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                            )
                                            .toList(),
                                  ),
                                  const Divider(height: 12),
                                ],
                                _detailRow(
                                  'إجمالي الوزن:',
                                  // تحويل الجرام إلى كجم
                                  '${((details['totalWeight'] as num) / 1000).toStringAsFixed(1)} كجم',
                                  isBold: true,
                                ),
                                _detailRow(
                                  'متوسط الوزن:',
                                  '${(details['averageWeight'] is num) ? (details['averageWeight'] as num).toStringAsFixed(0) : details['averageWeight']} جم',
                                  isBold: true,
                                  color: Colors.green,
                                ),
                              ] else ...[
                                _detailRow(
                                  'متوسط الوزن:',
                                  '${(stat.averageWeight ?? 0).toStringAsFixed(0)} جم',
                                  isBold: true,
                                ),
                                const Text(
                                  'لا تتوفر تفاصيل إضافية',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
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
                            onPressed: () {
                              Navigator.pop(ctx);
                              _deleteDateRecord(date, RecordType.weight);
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
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF39C12),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('إغلاق'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _shareWeightData(date, stats),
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

  Future<void> _shareWeightData(
    DateTime date,
    List<DailyHouseStats> stats,
  ) async {
    final dateStr = DateFormat('EEEE d MMMM yyyy', 'ar').format(date);
    final buffer = StringBuffer();
    buffer.writeln('⚖️ *تقرير الوزن اليومي*');
    buffer.writeln('📅 التاريخ: $dateStr');
    buffer.writeln('━━━━━━━━━━━━━━━');

    double totalFarmAvgWeight = 0;
    int countWithWeight = 0;
    stats.sort((a, b) => a.houseNumber.compareTo(b.houseNumber));

    for (var stat in stats) {
      if ((stat.averageWeight ?? 0) > 0) {
        buffer.writeln('🏠 *عنبر ${stat.houseNumber}*');

        // محاولة استخراج التفاصيل من الحقل الجديد أو الملاحظات
        Map<String, dynamic>? details;
        try {
          if (stat.weightDetails != null) {
            details = jsonDecode(stat.weightDetails!);
          } else if (stat.notes != null && stat.notes!.startsWith('{')) {
            details = jsonDecode(stat.notes!);
          }
        } catch (_) {}

        if (details != null) {
          buffer.writeln('   🔹 عدد الوزنات: ${details['numberOfWeighings']}');
          buffer.writeln('   🔹 طيور/وزنة: ${details['birdsPerWeighing']}');
          buffer.writeln('   🔹 إجمالي الطيور: ${details['totalBirds']}');

          if (details['individualWeights'] is List &&
              (details['individualWeights'] as List).isNotEmpty) {
            final List<dynamic> weights = details['individualWeights'];
            buffer.writeln('   🔹 الأوزان (جم): ${weights.join(' - ')}');
          }

          final totalWeightKg = (details['totalWeight'] is num)
              ? (details['totalWeight'] as num) / 1000.0
              : 0.0;
          buffer.writeln(
            '   🔹 إجمالي الوزن: ${totalWeightKg.toStringAsFixed(1)} كجم',
          );
          buffer.writeln(
            '   🔸 المتوسط: ${(details['averageWeight'] is num) ? (details['averageWeight'] as num).round() : details['averageWeight']} جم',
          );
        } else {
          buffer.writeln('   🔸 المتوسط: ${stat.averageWeight!.round()} جم');
        }

        buffer.writeln('---------------');
        totalFarmAvgWeight += stat.averageWeight!;
        countWithWeight++;
      }
    }

    if (countWithWeight > 0) {
      buffer.writeln(
        '📊 *متوسط المزرعة: ${(totalFarmAvgWeight / countWithWeight).round()} جم*',
      );
    }

    buffer.writeln('━━━━━━━━━━━━━━━');
    buffer.writeln('تطبيق داجني Imsn');

    try {
      await Share.share(buffer.toString(), subject: 'تقرير الوزن - $dateStr');
    } catch (e) {
      debugPrint('Error sharing: $e');
    }
  }

  Widget _detailRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 15 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // --- Edit Med Dialog for a specific house and time ---
  void _showEditMedDialog(
    BuildContext parentCtx,
    DateTime date,
    int houseNumber,
    String time,
    List<Map<String, dynamic>> meds,
    List<DailyHouseStats> allStats,
  ) {
    // Find the stat for this house
    final stat = allStats.firstWhere(
      (s) => s.houseNumber == houseNumber,
      orElse: () => DailyHouseStats(date: date, houseNumber: houseNumber),
    );

    // Get the first medication to edit (we'll show one at a time for now)
    final med = meds.isNotEmpty ? meds.first : <String, dynamic>{};

    TextEditingController nameCtrl = TextEditingController(
      text: med['name'] ?? '',
    );
    TextEditingController doseCtrl = TextEditingController(
      text: med['dose'] ?? '',
    );

    // Parse time
    List<String> timeParts = time.split(':');
    TimeOfDay selectedTime = TimeOfDay(
      hour: int.tryParse(timeParts[0]) ?? 0,
      minute: int.tryParse(timeParts.length > 1 ? timeParts[1] : '0') ?? 0,
    );

    showDialog(
      context: parentCtx,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('تعديل دواء عنبر $houseNumber'),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(selectedTime.format(context)),
                    subtitle: const Text('وقت الإعطاء'),
                    leading: const Icon(Icons.access_time),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (t != null) setDialogState(() => selectedTime = t);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم الدواء',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: doseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الجرعة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () async {
                  // Delete this medication from the list
                  if (stat.medications != null) {
                    try {
                      List<Map<String, dynamic>> medsList = [];
                      final existingMeds = jsonDecode(stat.medications!);
                      if (existingMeds is List) {
                        medsList = List<Map<String, dynamic>>.from(
                          existingMeds,
                        );
                      } else if (existingMeds is Map) {
                        medsList.add(Map<String, dynamic>.from(existingMeds));
                      }

                      // Remove meds with this time
                      medsList.removeWhere((m) => m['time'] == time);

                      await IsarService().saveDailyHouseStatsWithDate(
                        DailyHouseStats(
                          id: stat.id,
                          date: date,
                          houseNumber: houseNumber,
                          feedIntake: stat.feedIntake,
                          mortality: stat.mortality,
                          averageWeight: stat.averageWeight,
                          medications: medsList.isEmpty
                              ? null
                              : jsonEncode(medsList),
                          notes: stat.notes,
                        ),
                        widget.cycle.id,
                        date,
                      );

                      if (ctx.mounted) Navigator.pop(ctx);
                      if (parentCtx.mounted) Navigator.pop(parentCtx);
                      if (mounted) setState(() {});
                    } catch (e) {
                      // Ignore errors
                    }
                  }
                },
                icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                label: const Text('حذف', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.isEmpty) return;

                  final newTimeStr =
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';

                  List<Map<String, dynamic>> medsList = [];
                  if (stat.medications != null) {
                    try {
                      final existingMeds = jsonDecode(stat.medications!);
                      if (existingMeds is List) {
                        medsList = List<Map<String, dynamic>>.from(
                          existingMeds,
                        );
                      } else if (existingMeds is Map) {
                        medsList.add(Map<String, dynamic>.from(existingMeds));
                      }
                    } catch (e) {
                      // Ignore
                    }
                  }

                  // Remove old med with this time and add updated one
                  medsList.removeWhere((m) => m['time'] == time);
                  medsList.add({
                    'name': nameCtrl.text,
                    'dose': doseCtrl.text,
                    'time': newTimeStr,
                    'datetime': DateTime(
                      date.year,
                      date.month,
                      date.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    ).toIso8601String(),
                  });

                  await IsarService().saveDailyHouseStatsWithDate(
                    DailyHouseStats(
                      id: stat.id,
                      date: date,
                      houseNumber: houseNumber,
                      feedIntake: stat.feedIntake,
                      mortality: stat.mortality,
                      averageWeight: stat.averageWeight,
                      medications: jsonEncode(medsList),
                      notes: stat.notes,
                    ),
                    widget.cycle.id,
                    date,
                  );

                  if (ctx.mounted) Navigator.pop(ctx);
                  if (parentCtx.mounted) Navigator.pop(parentCtx);
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.save, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C27B0),
                  foregroundColor: Colors.white,
                ),
                label: const Text('حفظ التعديلات'),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- Advanced Weight Calculator Dialog ---
  void _showWeightCalculatorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => WeightCalculatorDialog(
        cycle: widget.cycle,
        onSave: () {
          _loadHouseAggregates();
          setState(() {});
        },
      ),
    );
  }

  Widget _buildDailyRecordTab(RecordType type, String title, IconData icon) {
    return FutureBuilder<List<DailyHouseStats>>(
      future: IsarService().getHouseStatsForCycle(widget.cycle.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allStats = snapshot.data ?? [];
        final Map<String, List<DailyHouseStats>> groupedByDate = {};

        for (var stat in allStats) {
          bool hasData = false;
          switch (type) {
            case RecordType.feed:
              hasData = stat.feedIntake > 0;
              break;
            case RecordType.mortality:
              hasData = stat.mortality > 0;
              break;
            case RecordType.weight:
              hasData = stat.averageWeight != null && stat.averageWeight! > 0;
              break;
            default:
              break;
          }
          if (hasData) {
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
            onPressed: () {
              if (type == RecordType.weight) {
                _showWeightCalculatorDialog(context);
              } else {
                _showAddRecordDialog(context, type);
              }
            },
            label: Text(
              type == RecordType.feed
                  ? 'إضافة العلف المستهلك'
                  : type == RecordType.mortality
                  ? 'إضافة النافق'
                  : 'إضافة متوسط الوزن',
            ),
            icon: const Icon(Icons.add),
            backgroundColor: const Color(0xFFF39C12),
          ),
          body: sortedDates.isEmpty
              ? _buildEmptyState(title, icon)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    final dateStr = sortedDates[index];
                    final stats = groupedByDate[dateStr]!;
                    final date = DateTime.parse(dateStr);

                    // Calc Header Summary
                    double total = 0;
                    for (var s in stats) {
                      if (type == RecordType.feed) {
                        total += s.feedIntake;
                      }
                      if (type == RecordType.mortality) {
                        total += s.mortality;
                      }
                      if (type == RecordType.weight) {
                        total += (s.averageWeight ?? 0);
                      }
                    }
                    if (type == RecordType.weight && stats.isNotEmpty) {
                      total /= stats.length;
                    }

                    String summaryText = '';
                    if (type == RecordType.feed) {
                      summaryText = '${total.toStringAsFixed(1)} كجم';
                    }
                    if (type == RecordType.mortality) {
                      summaryText = '${total.toInt()} طائر';
                    }
                    if (type == RecordType.weight) {
                      summaryText = '${total.toStringAsFixed(1)} جم (متوسط)';
                    }

                    // Special layout for Weight to allow tapping for details
                    if (type == RecordType.weight) {
                      // Calculate daily weight gain
                      String gainText = '';
                      if (index > 0) {
                        final prevDateStr = sortedDates[index - 1];
                        final prevStats = groupedByDate[prevDateStr]!;
                        double prevTotal = 0;
                        for (var s in prevStats) {
                          prevTotal += (s.averageWeight ?? 0);
                        }
                        if (prevStats.isNotEmpty) {
                          prevTotal /= prevStats.length;
                        }

                        final daysDiff = date
                            .difference(DateTime.parse(prevDateStr))
                            .inDays;
                        if (daysDiff > 0 && prevTotal > 0) {
                          final dailyGain = (total - prevTotal) / daysDiff;
                          gainText =
                              ' | زيادة: ${dailyGain.toStringAsFixed(1)} جم/يوم';
                        }
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(
                              0xFFF39C12,
                            ).withOpacity(0.1),
                            child: Icon(
                              icon,
                              color: const Color(0xFFF39C12),
                              size: 18,
                            ),
                          ),
                          title: Text(
                            DateFormat('EEEE, d MMMM', 'ar').format(date),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                summaryText,
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (gainText.isNotEmpty)
                                Text(
                                  gainText.replaceFirst(' | ', ''),
                                  style: TextStyle(
                                    color: Colors.blue[700],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey,
                          ),
                          onTap: () => _showWeightDetailsDialog(date, stats),
                        ),
                      );
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(
                            0xFFF39C12,
                          ).withOpacity(0.1),
                          child: Icon(
                            icon,
                            color: const Color(0xFFF39C12),
                            size: 18,
                          ),
                        ),
                        title: Text(
                          DateFormat('EEEE, d MMMM', 'ar').format(date),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          summaryText,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        children: [
                          const Divider(height: 1),
                          ...stats.map((s) {
                            String val = '-';
                            if (type == RecordType.feed) {
                              val = '${s.feedIntake} كجم';
                            }
                            if (type == RecordType.mortality) {
                              val = '${s.mortality} طائر';
                            }
                            if (type == RecordType.weight) {
                              val = '${s.averageWeight} جم';
                            }

                            return ListTile(
                              dense: true,
                              title: Text('عنبر ${s.houseNumber}'),
                              trailing: Text(
                                val,
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                // Edit Button
                                TextButton.icon(
                                  onPressed: () => _showAddRecordDialog(
                                    context,
                                    type,
                                    editDate:
                                        date, // Pass date to trigger Edit Mode
                                    existingStats: stats,
                                  ),
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'تعديل',
                                    style: TextStyle(color: Colors.blue),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Delete Button
                                TextButton.icon(
                                  onPressed: () => _deleteDateRecord(date, type),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'حذف',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  // --- Meds Tab ---
  // (Left largely as is, just ensuring strict context checks)
  Widget _buildMedsTab() {
    return FutureBuilder<List<DailyHouseStats>>(
      future: IsarService().getHouseStatsForCycle(widget.cycle.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allStats = snapshot.data ?? [];
        final Map<String, List<DailyHouseStats>> groupedByDate = {};
        for (var s in allStats) {
          if (s.medications != null && s.medications!.isNotEmpty) {
            final d = s.date.toIso8601String().split('T')[0];
            if (!groupedByDate.containsKey(d)) groupedByDate[d] = [];
            groupedByDate[d]!.add(s);
          }
        }
        final sortedDates = groupedByDate.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddMedsDialog,
            label: const Text('إضافة دواء'),
            icon: const Icon(Icons.medication),
            backgroundColor: const Color(0xFFF39C12),
          ),
          body: sortedDates.isEmpty
              ? _buildEmptyState('سجل الأدوية', LucideIcons.pill)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    final dateStr = sortedDates[index];
                    final stats = groupedByDate[dateStr]!;
                    final date = DateTime.parse(dateStr);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          LucideIcons.pill,
                          color: Colors.purple,
                        ),
                        title: Text(
                          DateFormat('EEEE, d MMMM', 'ar').format(date),
                        ),
                        subtitle: Text('${stats.length} عنابر تلقت علاج'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showMedsDayDialog(date, stats),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  void _showImagePreview(String path) {
    showDialog(
      context: context,
      builder: (_) => Dialog(child: Image.file(File(path))),
    );
  }

  Widget _buildEmptyState(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'لا توجد سجلات $title',
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  // --- Add/Edit Record Dialog (Feed / Mortality / Weight) ---
  void _showAddRecordDialog(
    BuildContext context,
    RecordType type, {
    DateTime? editDate,
    List<DailyHouseStats>? existingStats,
  }) {
    DateTime selectedDate = editDate ?? DateTime.now();
    int houseCount = widget.cycle.numberOfHouses ?? 1;
    String selectedFeedType = 'بادي'; // default

    List<TextEditingController> controllers = List.generate(
      houseCount,
      (i) => TextEditingController(),
    );

    // Pre-fill if editing
    if (existingStats != null) {
      for (var stat in existingStats) {
        if (stat.houseNumber <= houseCount) {
          double? val;
          if (type == RecordType.feed) val = stat.feedIntake;
          if (type == RecordType.mortality) {
            val = stat.mortality.toDouble();
          }
          if (type == RecordType.weight) val = stat.averageWeight;

          if (val != null && val > 0) {
            controllers[stat.houseNumber - 1].text = (val % 1 == 0)
                ? val.toInt().toString()
                : val.toString();
          }
        }
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          String title = '';
          String label = '';
          switch (type) {
            case RecordType.feed:
              title = 'العلف المستهلك';
              label = 'كجم';
              break;
            case RecordType.mortality:
              title = 'النافق';
              label = 'طائر';
              break;
            case RecordType.weight:
              title = 'الوزن';
              label = 'جرام';
              break;
            default:
              break;
          }

          String opTitle = editDate != null ? 'تعديل' : 'إضافة';

          return AlertDialog(
            title: Text('$opTitle $title'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        DateFormat('yyyy-MM-dd').format(selectedDate),
                      ),
                      leading: const Icon(Icons.calendar_month),
                      // Disable date picker if editing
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
                      trailing: editDate != null
                          ? const Icon(Icons.lock, size: 16, color: Colors.grey)
                          : null,
                    ),
                    if (type == RecordType.feed) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'نوع العلف:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: DropdownButtonFormField<String>(
                          value: selectedFeedType,
                          items: ['بادي', 'نامي', 'ناهي']
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedFeedType = val);
                            }
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    ...List.generate(
                      houseCount,
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: controllers[i],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'عنبر ${i + 1}',
                            suffixText: label,
                            border: const OutlineInputBorder(),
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
                  bool anyData = false;
                  final db = IsarService();

                  for (int i = 0; i < houseCount; i++) {
                    // Look up ANY existing stat for this date/house to preserve other fields (e.g. meds)
                    var existingList = await db.getHouseStatsForCycle(
                      widget.cycle.id,
                    );
                    var existing = existingList.firstWhere(
                      (e) =>
                          e.date.year == selectedDate.year &&
                          e.date.month == selectedDate.month &&
                          e.date.day == selectedDate.day &&
                          e.houseNumber == (i + 1),
                      orElse: () => DailyHouseStats(
                        date: selectedDate,
                        houseNumber: i + 1,
                      ),
                    );

                    // Parse Input
                    double? val;
                    if (controllers[i].text.isNotEmpty) {
                      val = double.tryParse(controllers[i].text);
                    }

                    //Logic:
                    // If Editing: We overwrite the specific field.
                    // If Adding: We overwrite the specific field (User intent: "I am settings feed for today").
                    // If user clears field: val is null -> We might want to set DB to null or 0?
                    // Let's assume 0 or null. The controller is empty -> null.

                    double? feed = existing.feedIntake;
                    int? mort = existing.mortality;
                    double? weight = existing.averageWeight;

                    if (type == RecordType.feed) feed = val;
                    if (type == RecordType.mortality) mort = val?.toInt();
                    if (type == RecordType.weight) weight = val;

                    // Save if there is new input OR existing data
                    if (val != null ||
                        feed != null ||
                        mort != null ||
                        weight != null ||
                        existing.medications != null) {
                      anyData = true;
                      await db.saveDailyHouseStatsWithDate(
                        DailyHouseStats(
                          id: existing.id,
                          date: selectedDate,
                          houseNumber: i + 1,
                          // الحقل المحدَّث فقط بيتغير، الباقي كله بيتحفظ
                          feedIntake: feed ?? 0.0,
                          mortality: mort ?? 0,
                          averageWeight: weight,
                          // ✅ نحمل كل الحقول الموجودة عشان متترقش
                          mortalityType: existing.mortalityType,
                          morningMortality: existing.morningMortality,
                          eveningMortality: existing.eveningMortality,
                          feedStarter: existing.feedStarter,
                          feedGrower: existing.feedGrower,
                          feedFinisher: existing.feedFinisher,
                          feedSource: existing.feedSource,
                          weightDetails: existing.weightDetails,
                          medications: existing.medications,
                          temp: existing.temp,
                          minTemp: existing.minTemp,
                          maxTemp: existing.maxTemp,
                          humidity: existing.humidity,
                          waterConsumption: existing.waterConsumption,
                          fansCount: existing.fansCount,
                          timerFansCount: existing.timerFansCount,
                          fanCapacity: existing.fanCapacity,
                          timerOnSeconds: existing.timerOnSeconds,
                          timerCycleSeconds: existing.timerCycleSeconds,
                          pressure: existing.pressure,
                          notes: existing.notes,
                        ),
                        widget.cycle.id,
                        selectedDate,
                      );
                    }
                  }

                  if (anyData) {
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      _loadHouseAggregates(); // Refresh totals
                      setState(() {});
                    }
                  }
                },
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- Add Meds Dialog ---
  void _showAddMedsDialog() {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    int houseCount = widget.cycle.numberOfHouses ?? 1;
    List<bool> selectedHouses = List.generate(houseCount, (i) => true);

    TextEditingController nameCtrl = TextEditingController();
    TextEditingController doseCtrl = TextEditingController();
    String? imagePath;

    final picker = ImagePicker();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('إضافة دواء / لقاح'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        DateFormat('yyyy-MM-dd').format(selectedDate),
                      ),
                      leading: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final p = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (p != null) setDialogState(() => selectedDate = p);
                      },
                    ),
                    ListTile(
                      title: Text(selectedTime.format(context)),
                      subtitle: const Text('وقت الإعطاء'),
                      leading: const Icon(Icons.access_time),
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (t != null) setDialogState(() => selectedTime = t);
                      },
                    ),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم الدواء',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: doseCtrl,
                      decoration: const InputDecoration(
                        labelText: 'الجرعة (مثال: 1سم/لتر)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final XFile? image = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (image != null) {
                              setDialogState(() => imagePath = image.path);
                            }
                          },
                          icon: const Icon(Icons.image),
                          label: const Text('صورة (اختياري)'),
                        ),
                        if (imagePath != null) ...[
                          const SizedBox(width: 10),
                          const Icon(Icons.check_circle, color: Colors.green),
                          TextButton(
                            onPressed: () =>
                                setDialogState(() => imagePath = null),
                            child: const Text('حذف'),
                          ),
                        ],
                      ],
                    ),
                    const Divider(),
                    const Text(
                      'تحديد العنابر:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Wrap(
                      children: List.generate(houseCount, (i) {
                        return FilterChip(
                          label: Text('عنبر ${i + 1}'),
                          selected: selectedHouses[i],
                          onSelected: (v) =>
                              setDialogState(() => selectedHouses[i] = v),
                        );
                      }),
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
                  if (nameCtrl.text.isEmpty) return;

                  // Construct JSON with time
                  final medData = {
                    'name': nameCtrl.text,
                    'dose': doseCtrl.text,
                    'time':
                        '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                    'image': imagePath,
                  };

                  final db = IsarService();
                  bool saved = false;

                  // Create full datetime with selected date and time
                  final fullDateTime = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day,
                    selectedTime.hour,
                    selectedTime.minute,
                  );

                  // Add datetime to med data
                  medData['datetime'] = fullDateTime.toIso8601String();

                  for (int i = 0; i < houseCount; i++) {
                    if (selectedHouses[i]) {
                      // Save for house i+1
                      var existingList = await db.getHouseStatsForCycle(
                        widget.cycle.id,
                      );
                      var existing = existingList.firstWhere(
                        (e) =>
                            e.date.year == selectedDate.year &&
                            e.date.month == selectedDate.month &&
                            e.date.day == selectedDate.day &&
                            e.houseNumber == (i + 1),
                        orElse: () => DailyHouseStats(
                          date: selectedDate,
                          houseNumber: i + 1,
                        ),
                      );

                      // Merge with existing medications as a list
                      List<Map<String, dynamic>> medsList = [];
                      if (existing.medications != null &&
                          existing.medications!.isNotEmpty) {
                        try {
                          final existingMeds = jsonDecode(
                            existing.medications!,
                          );
                          if (existingMeds is List) {
                            medsList = List<Map<String, dynamic>>.from(
                              existingMeds,
                            );
                          } else if (existingMeds is Map) {
                            medsList.add(
                              Map<String, dynamic>.from(existingMeds),
                            );
                          }
                        } catch (e) {
                          // Ignore parse errors
                        }
                      }
                      medsList.add(medData);

                      await db.saveDailyHouseStatsWithDate(
                        DailyHouseStats(
                          id: existing.id,
                          date: selectedDate,
                          houseNumber: i + 1,
                          feedIntake: existing.feedIntake,
                          mortality: existing.mortality,
                          averageWeight: existing.averageWeight,
                          medications: jsonEncode(medsList),
                          notes: existing.notes,
                        ),
                        widget.cycle.id,
                        selectedDate,
                      );
                      saved = true;
                    }
                  }

                  if (saved) {
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) setState(() {});
                  }
                },
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteDateRecord(DateTime date, RecordType type) async {
    // نحدد اسم النوع للرسالة
    String typeLabel;
    switch (type) {
      case RecordType.feed:
        typeLabel = 'العلف';
        break;
      case RecordType.mortality:
        typeLabel = 'النافق';
        break;
      case RecordType.meds:
        typeLabel = 'الأدوية';
        break;
      case RecordType.weight:
        typeLabel = 'الأوزان';
        break;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف السجل'),
        content: Text(
          'هل أنت متأكد من حذف سجل $typeLabel لهذا اليوم؟\n'
          'البيانات الأخرى المسجلة في نفس التاريخ لن تتأثر.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final db = IsarService();
    final allStats = await db.getHouseStatsForCycle(widget.cycle.id);

    // فلترة سجلات هذا التاريخ فقط
    final dayStats = allStats.where((s) =>
        s.date.year == date.year &&
        s.date.month == date.month &&
        s.date.day == date.day).toList();

    for (final stat in dayStats) {
      // نبني سجلاً جديداً يحتفظ بكل البيانات ما عدا النوع المحذوف
      DailyHouseStats updated;

      switch (type) {
        case RecordType.feed:
          updated = DailyHouseStats(
            id: stat.id,
            houseNumber: stat.houseNumber,
            date: stat.date,
            // نمسح بيانات العلف فقط
            feedIntake: 0,
            feedStarter: null,
            feedGrower: null,
            feedFinisher: null,
            feedSource: null,
            // الباقي يتحفظ كما هو
            mortality: stat.mortality,
            mortalityType: stat.mortalityType,
            morningMortality: stat.morningMortality,
            eveningMortality: stat.eveningMortality,
            averageWeight: stat.averageWeight,
            weightDetails: stat.weightDetails,
            medications: stat.medications,
            temp: stat.temp,
            minTemp: stat.minTemp,
            maxTemp: stat.maxTemp,
            humidity: stat.humidity,
            waterConsumption: stat.waterConsumption,
            fansCount: stat.fansCount,
            timerFansCount: stat.timerFansCount,
            fanCapacity: stat.fanCapacity,
            timerOnSeconds: stat.timerOnSeconds,
            timerCycleSeconds: stat.timerCycleSeconds,
            pressure: stat.pressure,
            notes: stat.notes,
          );
          break;

        case RecordType.mortality:
          updated = DailyHouseStats(
            id: stat.id,
            houseNumber: stat.houseNumber,
            date: stat.date,
            // نمسح بيانات النافق فقط
            mortality: 0,
            mortalityType: null,
            morningMortality: null,
            eveningMortality: null,
            // الباقي يتحفظ كما هو
            feedIntake: stat.feedIntake,
            feedStarter: stat.feedStarter,
            feedGrower: stat.feedGrower,
            feedFinisher: stat.feedFinisher,
            feedSource: stat.feedSource,
            averageWeight: stat.averageWeight,
            weightDetails: stat.weightDetails,
            medications: stat.medications,
            temp: stat.temp,
            minTemp: stat.minTemp,
            maxTemp: stat.maxTemp,
            humidity: stat.humidity,
            waterConsumption: stat.waterConsumption,
            fansCount: stat.fansCount,
            timerFansCount: stat.timerFansCount,
            fanCapacity: stat.fanCapacity,
            timerOnSeconds: stat.timerOnSeconds,
            timerCycleSeconds: stat.timerCycleSeconds,
            pressure: stat.pressure,
            notes: stat.notes,
          );
          break;

        case RecordType.meds:
          updated = DailyHouseStats(
            id: stat.id,
            houseNumber: stat.houseNumber,
            date: stat.date,
            // نمسح الأدوية فقط
            medications: null,
            // الباقي يتحفظ كما هو
            mortality: stat.mortality,
            mortalityType: stat.mortalityType,
            morningMortality: stat.morningMortality,
            eveningMortality: stat.eveningMortality,
            feedIntake: stat.feedIntake,
            feedStarter: stat.feedStarter,
            feedGrower: stat.feedGrower,
            feedFinisher: stat.feedFinisher,
            feedSource: stat.feedSource,
            averageWeight: stat.averageWeight,
            weightDetails: stat.weightDetails,
            temp: stat.temp,
            minTemp: stat.minTemp,
            maxTemp: stat.maxTemp,
            humidity: stat.humidity,
            waterConsumption: stat.waterConsumption,
            fansCount: stat.fansCount,
            timerFansCount: stat.timerFansCount,
            fanCapacity: stat.fanCapacity,
            timerOnSeconds: stat.timerOnSeconds,
            timerCycleSeconds: stat.timerCycleSeconds,
            pressure: stat.pressure,
            notes: stat.notes,
          );
          break;

        case RecordType.weight:
          updated = DailyHouseStats(
            id: stat.id,
            houseNumber: stat.houseNumber,
            date: stat.date,
            // نمسح بيانات الوزن فقط
            averageWeight: null,
            weightDetails: null,
            // الباقي يتحفظ كما هو
            mortality: stat.mortality,
            mortalityType: stat.mortalityType,
            morningMortality: stat.morningMortality,
            eveningMortality: stat.eveningMortality,
            feedIntake: stat.feedIntake,
            feedStarter: stat.feedStarter,
            feedGrower: stat.feedGrower,
            feedFinisher: stat.feedFinisher,
            feedSource: stat.feedSource,
            medications: stat.medications,
            temp: stat.temp,
            minTemp: stat.minTemp,
            maxTemp: stat.maxTemp,
            humidity: stat.humidity,
            waterConsumption: stat.waterConsumption,
            fansCount: stat.fansCount,
            timerFansCount: stat.timerFansCount,
            fanCapacity: stat.fanCapacity,
            timerOnSeconds: stat.timerOnSeconds,
            timerCycleSeconds: stat.timerCycleSeconds,
            pressure: stat.pressure,
            notes: stat.notes,
          );
          break;
      }

      // هل الصف فاضي تماماً بعد الحذف؟
      final isEmpty = updated.mortality == 0 &&
          updated.feedIntake == 0 &&
          updated.averageWeight == null &&
          (updated.medications == null || updated.medications!.isEmpty) &&
          (updated.notes == null || updated.notes!.isEmpty) &&
          updated.temp == null &&
          updated.minTemp == null &&
          updated.maxTemp == null &&
          updated.waterConsumption == null &&
          updated.humidity == null;

      if (isEmpty) {
        // نحذف الصف كله لأنه مفيش فيه بيانات
        await db.statsRepo.deleteHouseStats(stat.id);
      } else {
        // نحدّث الصف مع الحقول المتبقية فقط
        await db.saveDailyHouseStats(updated);
      }
    }

    _loadHouseAggregates();
    if (mounted) setState(() {});
  }

  // Helpers
  Widget _buildCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFF39C12)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF39C12)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum RecordType { feed, mortality, meds, weight }
