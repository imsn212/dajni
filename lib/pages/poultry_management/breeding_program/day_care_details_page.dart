import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/day_care.dart';
import 'controllers/poultry_section_controller.dart';
import '../../poultry_anatomy/models/disease_model.dart';
import '../../poultry_anatomy/widgets/disease_card_widget.dart';

/// صفحة تعرض تفاصيل الرعاية ليوم محدد - نسخة محسّنة تفاعلية
/// تتيح إدخال البيانات الفعلية ومقارنتها بالمعايير المثالية
class DayCareDetailsPage extends StatefulWidget {
  final DayCare dayData; // بيانات اليوم (المثالية من JSON)
  final int birdsCount; // عدد الطيور الأصلي بالمزرعة
  final String breedName; // اسم السلالة

  const DayCareDetailsPage({
    super.key,
    required this.dayData,
    required this.birdsCount,
    required this.breedName,
  });

  @override
  State<DayCareDetailsPage> createState() => _DayCareDetailsPageState();
}

class _DayCareDetailsPageState extends State<DayCareDetailsPage> {
  final _controller = PoultrySectionController();

  // === حقول الإدخال ===
  final _feedController = TextEditingController();
  final _waterController = TextEditingController();
  final _mortalityController = TextEditingController();
  final _weightController = TextEditingController();
  final _tempController = TextEditingController();
  final _humidityController = TextEditingController();
  final _notesController = TextEditingController();

  // === الأدوية ===
  bool _medsGiven = false;
  List<Map<String, String>> _medications = [];
  String? _selectedRecommendedMed;

  // === حالة التحميل ===
  bool _isLoading = false;
  bool _isLoadingDiseases = false;

  // === الأمراض المتوقعة ===
  List<DiseaseModel> _expectedDiseases = [];

  // === البيانات المحفوظة (للمقارنة) ===
  bool _hasSavedData = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    _loadExpectedDiseases();
  }

  /// تحميل البيانات المحفوظة إن وجدت
  Future<void> _loadSavedData() async {
    final logs = await _controller.getCycleLogs();
    final dayKey = widget.dayData.day.toString();

    if (logs.containsKey(dayKey)) {
      final data = logs[dayKey];
      setState(() {
        _hasSavedData = true;
        _mortalityController.text = data['mortality']?.toString() ?? '';
        _feedController.text =
            (data['feed_actual_kg'] ?? data['feed'])?.toString() ?? '';
        _waterController.text = data['water_actual_liters']?.toString() ?? '';
        _weightController.text =
            (data['weight_actual_grams'] ?? data['weight'])?.toString() ?? '';
        _tempController.text =
            (data['temp_actual'] ?? data['temp'])?.toString() ?? '';
        _humidityController.text =
            (data['humidity_actual'] ?? data['humidity'])?.toString() ?? '';
        _notesController.text =
            (data['user_notes'] ?? data['notes'])?.toString() ?? '';

        // تحميل الأدوية
        if (data['meds'] != null) {
          if (data['meds'] is List && (data['meds'] as List).isNotEmpty) {
            _medsGiven = true;
            _medications = List<Map<String, String>>.from(
              (data['meds'] as List).map((e) => Map<String, String>.from(e)),
            );
          } else if (data['meds'] is String &&
              data['meds'].toString().isNotEmpty) {
            _medsGiven = true;
            _medications = [
              {'name': data['meds'].toString(), 'dose': '-', 'duration': '-'},
            ];
          }
        }
      });
    }
  }

  /// تحميل الأمراض المتوقعة حسب عمر اليوم
  Future<void> _loadExpectedDiseases() async {
    setState(() => _isLoadingDiseases = true);
    try {
      final diseaseMaps = await _controller.getDiseasesForAge(
        widget.dayData.day,
      );
      final diseases = diseaseMaps
          .map((d) => DiseaseModel.fromJson(d))
          .toList();
      if (mounted) {
        setState(() {
          _expectedDiseases = diseases;
          _isLoadingDiseases = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingDiseases = false);
    }
  }

  /// حساب عدد الطيور الحالي (بعد طرح النافق)
  int get _currentBirdsCount {
    final mortality = int.tryParse(_mortalityController.text) ?? 0;
    return (widget.birdsCount - mortality).clamp(0, widget.birdsCount);
  }

  /// حساب إجمالي النافق التراكمي
  Future<int> _getTotalMortality() async {
    final logs = await _controller.getCycleLogs();
    int total = 0;
    for (int d = 1; d <= widget.dayData.day; d++) {
      final dayLog = logs[d.toString()];
      if (dayLog != null) {
        total += (dayLog['mortality'] as num?)?.toInt() ?? 0;
      }
    }
    // إضافة النافق الحالي لو لسه متحفظش
    total += int.tryParse(_mortalityController.text) ?? 0;
    return total;
  }

  @override
  void dispose() {
    _feedController.dispose();
    _waterController.dispose();
    _mortalityController.dispose();
    _weightController.dispose();
    _tempController.dispose();
    _humidityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// حفظ البيانات
  Future<void> _saveData() async {
    setState(() => _isLoading = true);

    final data = {
      'day': widget.dayData.day,
      'mortality': int.tryParse(_mortalityController.text) ?? 0,
      'feed_actual_kg': double.tryParse(_feedController.text) ?? 0.0,
      'water_actual_liters': double.tryParse(_waterController.text) ?? 0.0,
      'weight_actual_grams': double.tryParse(_weightController.text) ?? 0.0,
      'temp_actual': double.tryParse(_tempController.text) ?? 0.0,
      'humidity_actual': double.tryParse(_humidityController.text) ?? 0.0,
      'meds': _medsGiven ? _medications : [],
      'user_notes': _notesController.text,
      'date': DateTime.now().toIso8601String(),
    };

    await _controller.saveDayDetails(widget.dayData.day, data);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _hasSavedData = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم حفظ بيانات اليوم بنجاح'),
          backgroundColor: Color(0xFF27AE60),
        ),
      );
    }
  }

  // ===================== بناء الواجهة =====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.dayData.day} يوم - ${widget.breedName}'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        actions: [
          if (_hasSavedData)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.check_circle, color: Colors.white),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDayHeader(),
            const SizedBox(height: 16),
            _buildQuickStats(),
            const SizedBox(height: 16),
            if (widget.dayData.criticalWarnings.isNotEmpty)
              _buildCriticalWarningCard(),
            if (widget.dayData.criticalWarnings.isNotEmpty)
              const SizedBox(height: 16),
            _buildKpiSection(),
            const SizedBox(height: 20),
            _buildDataEntrySection(),
            const SizedBox(height: 20),
            _buildMedicationsSection(),
            const SizedBox(height: 20),
            _buildIdealDataSection(),
            const SizedBox(height: 20),
            _buildSaveButton(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ========== بطاقة رأس اليوم ==========
  Widget _buildDayHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF39C12), Color(0xFFFFA726)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.calendarDays,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تفاصيل يوم ${widget.dayData.day}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'معلومات مفصلة، مؤشرات يومية، ومقارنة مع المعايير المثالية.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildHeaderBadge('السلالة', widget.breedName),
              _buildHeaderBadge('اليوم', '${widget.dayData.day}'),
              _buildHeaderBadge('عدد الطيور', '${widget.birdsCount}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ========== بطاقة الإحصائيات السريعة ==========
  Widget _buildQuickStats() {
    final feedActual = double.tryParse(_feedController.text) ?? 0;
    final waterActual = double.tryParse(_waterController.text) ?? 0;
    final mortalityActual = int.tryParse(_mortalityController.text) ?? 0;
    final weightActual = double.tryParse(_weightController.text) ?? 0;
    final tempActual = double.tryParse(_tempController.text) ?? 0;
    final humidityActual = double.tryParse(_humidityController.text) ?? 0;

    final stats = <Widget>[];
    if (feedActual > 0) {
      stats.add(
        _buildStatCard(
          title: 'فرق العلف',
          value:
              '${_formatValue(feedActual - ((widget.dayData.feedAmountPerBird * widget.birdsCount) / 1000), 1)} كجم',
          subtitle: 'قيمة الفعلية مقابل المثالية',
          color: const Color(0xFF8E44AD),
        ),
      );
    }
    if (waterActual > 0) {
      stats.add(
        _buildStatCard(
          title: 'فرق المياه',
          value:
              '${_formatValue(waterActual - ((widget.dayData.waterAmountPerBird * widget.birdsCount) / 1000), 1)} لتر',
          subtitle: 'المياه الفعلية مقارنة بالمثالي',
          color: const Color(0xFF2980B9),
        ),
      );
    }
    if (mortalityActual > 0) {
      final mortalityRate = (mortalityActual / widget.birdsCount) * 100;
      stats.add(
        _buildStatCard(
          title: 'معدل النفوق',
          value: '${mortalityRate.toStringAsFixed(1)}%',
          subtitle: 'من إجمالي القطيع',
          color: const Color(0xFFE74C3C),
        ),
      );
    }
    if (weightActual > 0) {
      stats.add(
        _buildStatCard(
          title: 'فرق الوزن',
          value:
              '${_formatValue(weightActual - widget.dayData.idealBodyWeightGrams, 0)} جم',
          subtitle: 'متوسط الطائر مقابل المثالي',
          color: const Color(0xFF27AE60),
        ),
      );
    }
    if (tempActual > 0) {
      stats.add(
        _buildStatCard(
          title: 'فرق الحرارة',
          value:
              '${_formatValue(tempActual - widget.dayData.temperatureCelsius, 1)}°C',
          subtitle: 'فرق عن درجة الحرارة المثالية',
          color: const Color(0xFFF39C12),
        ),
      );
    }
    if (humidityActual > 0) {
      stats.add(
        _buildStatCard(
          title: 'فرق الرطوبة',
          value:
              '${_formatValue(humidityActual - widget.dayData.humidityPercentage, 1)}%',
          subtitle: 'فرق عن نسبة الرطوبة المثالية',
          color: const Color(0xFF16A085),
        ),
      );
    }

    if (stats.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('لمحة يومية سريعة', LucideIcons.activity),
            const SizedBox(height: 10),
            const Text(
              'أدخل بيانات اليوم لمشاهدة مقارنة فورية بين الواقع والمعايير المثالية.',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('احصائيات اليوم', LucideIcons.barChart3),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: stats,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(color: color.withOpacity(0.8), fontSize: 11),
          ),
        ],
      ),
    );
  }

  String _formatValue(double value, int decimals) {
    if (value == 0) return '0';
    final sign = value > 0 ? '+' : '-';
    return '$sign${value.abs().toStringAsFixed(decimals)}';
  }

  // ========== 1. بطاقة الملخص ==========
  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _summaryItem(
                'العمر',
                '${widget.dayData.day} يوم',
                Icons.calendar_today,
              ),
              Container(height: 40, width: 1, color: Colors.white54),
              _summaryItem('السلالة', widget.breedName, Icons.pets),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white38),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _summaryItem(
                'العدد الأصلي',
                '${widget.birdsCount}',
                Icons.groups,
              ),
              _summaryItem(
                'العدد الحالي (تقدير)',
                '${_currentBirdsCount}',
                Icons.trending_down,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ========== 2. تحذيرات حرجة ==========
  Widget _buildCriticalWarningCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFA000)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber, color: Color(0xFFFF8F00), size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تنبيه مهم لهذا اليوم:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE65100),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.dayData.criticalWarnings,
                  style: const TextStyle(
                    color: Color(0xFFBF360C),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== 3. المؤشرات (KPIs) ==========
  Widget _buildKpiSection() {
    // نحسب القيم لو في بيانات مدخلة
    final feedActual = double.tryParse(_feedController.text) ?? 0;
    final waterActual = double.tryParse(_waterController.text) ?? 0;
    final mortalityActual = int.tryParse(_mortalityController.text) ?? 0;
    final weightActual = double.tryParse(_weightController.text) ?? 0;
    final tempActual = double.tryParse(_tempController.text) ?? 0;
    final humidityActual = double.tryParse(_humidityController.text) ?? 0;

    final metrics = <Widget>[];

    if (feedActual > 0) {
      final comp = widget.dayData.evaluateFeed(feedActual, _currentBirdsCount);
      metrics.add(_kpiItem('العلف', comp));
    }
    if (waterActual > 0) {
      final comp = widget.dayData.evaluateWater(
        waterActual,
        _currentBirdsCount,
      );
      metrics.add(_kpiItem('المياه', comp));
    }
    if (weightActual > 0) {
      final comp = widget.dayData.evaluateWeight(weightActual);
      metrics.add(_kpiItem('الوزن', comp));
    }
    if (tempActual > 0) {
      final comp = widget.dayData.evaluateTemperature(tempActual);
      metrics.add(_kpiItem('الحرارة', comp));
    }
    if (humidityActual > 0) {
      final comp = widget.dayData.evaluateHumidity(humidityActual);
      metrics.add(_kpiItem('الرطوبة', comp));
    }
    if (mortalityActual > 0) {
      final comp = widget.dayData.evaluateMortality(
        mortalityActual,
        widget.birdsCount,
      );
      metrics.add(_kpiItem('النفوق', comp));
    }

    if (metrics.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.grey),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'أدخل بياناتك أدناه لمشاهدة مؤشرات الأداء ومقارنتها بالمعايير المثالية',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('مؤشرات أداء المزرعة', LucideIcons.barChart3),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: metrics,
        ),
      ],
    );
  }

  Widget _kpiItem(String title, DayMetricComparison comp) {
    Color statusColor;
    switch (comp.status) {
      case MetricStatus.excellent:
        statusColor = const Color(0xFF27AE60);
      case MetricStatus.good:
        statusColor = const Color(0xFF2ECC71);
      case MetricStatus.warning:
        statusColor = const Color(0xFFF39C12);
      case MetricStatus.danger:
        statusColor = const Color(0xFFE74C3C);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
          Text(comp.statusIcon, style: const TextStyle(fontSize: 20)),
          Text(
            comp.message,
            style: TextStyle(fontSize: 10, color: Colors.grey[700]),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ========== 4. قسم الإدخال اليومي ==========
  Widget _buildDataEntrySection() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.edit3, color: Color(0xFFF39C12)),
                const SizedBox(width: 8),
                const Text(
                  'تسجيل البيانات اليومية',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                if (_hasSavedData)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF27AE60),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'محفوظ',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'أدخل البيانات الفعلية لمقارنتها بالمعايير المثالية',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const Divider(height: 24),

            // العلف
            _buildInputWithComparison(
              label: 'كمية العلف المسحوبة',
              hint: 'بالكيلوجرام',
              controller: _feedController,
              icon: LucideIcons.wheat,
              idealValue:
                  '${((widget.dayData.feedAmountPerBird * widget.birdsCount) / 1000).toStringAsFixed(1)} كجم',
              onChanged: () => setState(() {}),
            ),

            const SizedBox(height: 12),

            // المياه
            _buildInputWithComparison(
              label: 'كمية المياه المسحوبة',
              hint: 'باللتر',
              controller: _waterController,
              icon: LucideIcons.droplets,
              idealValue:
                  '${((widget.dayData.waterAmountPerBird * widget.birdsCount) / 1000).toStringAsFixed(1)} لتر',
              onChanged: () => setState(() {}),
            ),

            const SizedBox(height: 12),

            // النافق
            _buildInputWithComparison(
              label: 'النافق',
              hint: 'عدد الطيور',
              controller: _mortalityController,
              icon: LucideIcons.skull,
              idealValue: '0',
              isInt: true,
              onChanged: () => setState(() {}),
            ),

            const SizedBox(height: 12),

            // الوزن
            _buildInputWithComparison(
              label: 'الوزن المتوسط',
              hint: 'جرام / طائر',
              controller: _weightController,
              icon: LucideIcons.scale,
              idealValue: '${widget.dayData.idealBodyWeightGrams} جم',
              onChanged: () => setState(() {}),
            ),

            const SizedBox(height: 12),

            // الحرارة والرطوبة في صف واحد
            Row(
              children: [
                Expanded(
                  child: _buildInputWithComparison(
                    label: 'الحرارة الفعلية',
                    hint: '°C',
                    controller: _tempController,
                    icon: LucideIcons.thermometer,
                    idealValue: '${widget.dayData.temperatureCelsius}°C',
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInputWithComparison(
                    label: 'الرطوبة الفعلية',
                    hint: '%',
                    controller: _humidityController,
                    icon: LucideIcons.cloud,
                    idealValue: '${widget.dayData.humidityPercentage}%',
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ملاحظات
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'ملاحظات إضافية',
                hintText: 'أي ملاحظات عن اليوم...',
                prefixIcon: const Icon(LucideIcons.stickyNote, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputWithComparison({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required String idealValue,
    bool isInt = false,
    required VoidCallback onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFFF39C12)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: controller,
                  keyboardType: isInt
                      ? TextInputType.number
                      : const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => onChanged(),
                  decoration: InputDecoration(
                    hintText: hint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF39C12).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'المثالي:\n$idealValue',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFE65100),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ========== 5. قسم الأدوية التفاعلي ==========
  Widget _buildMedicationsSection() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.pill, color: Color(0xFF2ECC71)),
                const SizedBox(width: 8),
                const Text(
                  'الأدوية والتحصينات',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                Switch(
                  value: _medsGiven,
                  onChanged: (val) => setState(() => _medsGiven = val),
                  activeColor: const Color(0xFF2ECC71),
                ),
              ],
            ),
            Text(
              _medsGiven
                  ? 'تم إعطاء أدوية/تحصينات اليوم'
                  : 'لم يتم إعطاء أدوية اليوم',
              style: TextStyle(
                fontSize: 12,
                color: _medsGiven ? const Color(0xFF27AE60) : Colors.grey,
              ),
            ),
            if (_medsGiven) ...[
              const Divider(height: 20),

              // الأدوية المقترحة من JSON
              if (widget.dayData.recommendedMedications.isNotEmpty) ...[
                const Text(
                  'اختر من الأدوية المقترحة:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      hint: const Text('اختر دواء...'),
                      value: _selectedRecommendedMed,
                      items: widget.dayData.recommendedMedications.map((med) {
                        return DropdownMenuItem<String>(
                          value: med.name,
                          child: Text(
                            '${med.name} (${med.type})',
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedRecommendedMed = val;
                            _medications.add({
                              'name': val,
                              'dose': '-',
                              'duration': '-',
                              'source': 'مقترح',
                            });
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // زر إضافة دواء يدوي
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showAddMedicationDialog,
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('إضافة دواء/تحصين يدوي'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2ECC71),
                    side: const BorderSide(color: Color(0xFF2ECC71)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),

              // قائمة الأدوية المضافة
              if (_medications.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'الأدوية المسجلة:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                ..._medications.asMap().entries.map((entry) {
                  final index = entry.key;
                  final med = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    color: Colors.green[50],
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.green[200]!),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(
                        LucideIcons.pill,
                        color: Color(0xFF27AE60),
                        size: 20,
                      ),
                      title: Text(
                        med['name'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: med['source'] == 'مقترح'
                          ? const Text(
                              'من قائمة الأدوية المقترحة',
                              style: TextStyle(fontSize: 11),
                            )
                          : Text(
                              'الجرعة: ${med['dose']} | المدة: ${med['duration']} أيام',
                              style: const TextStyle(fontSize: 11),
                            ),
                      trailing: IconButton(
                        icon: const Icon(
                          LucideIcons.trash2,
                          color: Colors.red,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() => _medications.removeAt(index));
                        },
                      ),
                    ),
                  );
                }).toList(),
              ],
            ],
          ],
        ),
      ),
    );
  }

  void _showAddMedicationDialog() {
    final nameController = TextEditingController();
    final doseController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.pill, color: Color(0xFF2ECC71)),
            SizedBox(width: 8),
            Text('إضافة دواء جديد'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الدواء',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: doseController,
              decoration: const InputDecoration(
                labelText: 'الجرعة (مثال: 1 مل/لتر)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: durationController,
              decoration: const InputDecoration(
                labelText: 'المدة (عدد الأيام)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                setState(() {
                  _medications.add({
                    'name': nameController.text,
                    'dose': doseController.text.isNotEmpty
                        ? doseController.text
                        : '-',
                    'duration': durationController.text.isNotEmpty
                        ? durationController.text
                        : '-',
                    'source': 'يدوي',
                  });
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
            ),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  // ========== 6. البيانات المثالية (مرجعية) ==========
  Widget _buildIdealDataSection() {
    final totalFeed =
        (widget.dayData.feedAmountPerBird * widget.birdsCount) / 1000;
    final totalWater =
        (widget.dayData.waterAmountPerBird * widget.birdsCount) / 1000;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.grey[50],
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: const Icon(LucideIcons.bookOpen, color: Colors.grey),
        title: const Text(
          'البيانات المرجعية (المثالية)',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // التغذية
                _infoCard(
                  icon: LucideIcons.wheat,
                  title: 'التغذية',
                  color: Colors.orange[100]!,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('النوع', widget.dayData.feedType),
                      _infoRow(
                        'للطائر',
                        '${widget.dayData.feedAmountPerBird} جم',
                      ),
                      _infoRow(
                        'الإجمالي',
                        '${totalFeed.toStringAsFixed(1)} كجم',
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // المياه
                _infoCard(
                  icon: LucideIcons.droplets,
                  title: 'المياه',
                  color: Colors.blue[100]!,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(
                        'للطائر',
                        '${widget.dayData.waterAmountPerBird} مل',
                      ),
                      _infoRow(
                        'الإجمالي',
                        '${totalWater.toStringAsFixed(1)} لتر',
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // بيئة العنبر
                _infoCard(
                  icon: LucideIcons.thermometer,
                  title: 'بيئة العنبر',
                  color: Colors.green[100]!,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip('${widget.dayData.temperatureCelsius}°C', 'حرارة'),
                      _chip('${widget.dayData.humidityPercentage}%', 'رطوبة'),
                      _chip('${widget.dayData.lightingHours} س', 'إضاءة'),
                      _chip(
                        '${widget.dayData.stockingDensityPerM2} ط/م²',
                        'كثافة',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // التهوية
                _infoCard(
                  icon: LucideIcons.wind,
                  title: 'التهوية',
                  color: Colors.teal[100]!,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('النوع', widget.dayData.ventilation.type),
                      if (widget.dayData.ventilation.airPerBirdM3Hr > 0)
                        _infoRow(
                          'الهواء/طائر',
                          '${widget.dayData.ventilation.airPerBirdM3Hr} م³/س',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // التحصينات
                if (widget.dayData.vaccinations.isNotEmpty)
                  _infoCard(
                    icon: LucideIcons.syringe,
                    title: 'التحصينات المقررة',
                    color: Colors.purple[100]!,
                    child: Text(
                      widget.dayData.vaccinations,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                // الوزن المثالي
                _infoCard(
                  icon: LucideIcons.scale,
                  title: 'الوزن المثالي',
                  color: Colors.grey[200]!,
                  child: Text(
                    '${widget.dayData.idealBodyWeightGrams} جم / طائر',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),

                // الأمراض المتوقعة
                if (_isLoadingDiseases)
                  const Center(child: CircularProgressIndicator())
                else if (_expectedDiseases.isNotEmpty)
                  _infoCard(
                    icon: LucideIcons.alertTriangle,
                    title: 'أمراض متوقعة (${_expectedDiseases.length})',
                    color: Colors.red[100]!,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _expectedDiseases.map((disease) {
                        return InkWell(
                          onTap: () => DiseaseCardWidget.showDetailsDirectly(
                            context,
                            disease,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.red[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.alertTriangle,
                                  size: 16,
                                  color: Colors.red[700],
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    disease.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red[800],
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  LucideIcons.chevronLeft,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  )
                else if (widget.dayData.expectedDiseases.isNotEmpty)
                  _infoCard(
                    icon: LucideIcons.alertTriangle,
                    title: 'أمراض متوقعة',
                    color: Colors.red[50]!,
                    child: Text(
                      widget.dayData.expectedDiseases,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== 7. زر الحفظ ==========
  Widget _buildSaveButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _saveData,
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.save),
      label: Text(
        _isLoading ? 'جاري الحفظ...' : 'حفظ بيانات اليوم',
        style: const TextStyle(fontSize: 16),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2ECC71),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
      ),
    );
  }

  // ===================== مساعدات =====================

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFFF39C12)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required Widget child,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.black54, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }
}
