// day_analysis_page.dart — V5 (Light Theme + Initial Temp)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/ventilation_controller.dart';
import '../services/ventilation_advisor.dart';
import '../models/barn_data.dart';
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../ventilation_solutions/ventilation_solutions_db.dart';
import 'solutions_page.dart';
import '../ventilation_simulation/widgets/viz_page.dart';

class DayAnalysisPage extends StatefulWidget {
  final int day;
  final double? initialMaxTemp;
  final double? initialMinTemp;
  final double? initialHumidity;

  const DayAnalysisPage({
    super.key,
    required this.day,
    this.initialMaxTemp,
    this.initialMinTemp,
    this.initialHumidity,
  });

  @override
  State<DayAnalysisPage> createState() => _DayAnalysisPageState();
}

class _DayAnalysisPageState extends State<DayAnalysisPage> with SingleTickerProviderStateMixin {
  // ── Light Theme Colors ──
  static const _bg   = Color(0xFFF5F7FA);
  static const _card = Colors.white;
  static const _teal = Color(0xFF00838F);
  static const _gr   = Color(0xFF8899AA);
  static const _textPrimary = Color(0xFF2C3E50);

  late TabController _tabCtrl;

  // ── Input state ──
  final _maxTempCtrl = TextEditingController();
  final _minTempCtrl = TextEditingController();
  final _humidCtrl   = TextEditingController();
  List<TextEditingController> _tempReadingCtrls = [];
  List<TextEditingController> _humReadingCtrls  = [];
  final _exhDayCtrl   = TextEditingController();
  final _dutyDayCtrl  = TextEditingController(text: '100');
  final _exhNightCtrl = TextEditingController();
  final _dutyNightCtrl = TextEditingController(text: '100');
  final _notesCtrl    = TextEditingController();
  bool _saved = false;
  bool _inputExpanded = false;

  List<DayAnalysis> _analyses = [];
  DayRecommendation? _recommendation;

  @override
  void initState() {
    super.initState();
    final ctrl = context.read<VentilationController>();
    _tabCtrl = TabController(length: ctrl.activeBarns.length.clamp(1, 10), vsync: this);
    _initSensorCtrls(ctrl);

    if (widget.initialMaxTemp != null) _maxTempCtrl.text = widget.initialMaxTemp.toString();
    if (widget.initialMinTemp != null) _minTempCtrl.text = widget.initialMinTemp.toString();
    if (widget.initialHumidity != null) _humidCtrl.text = widget.initialHumidity.toString();

    _loadExistingData(ctrl);
    _loadRecommendation(ctrl);
  }

  void _loadRecommendation(VentilationController ctrl) {
    if (ctrl.activeBarns.isEmpty || ctrl.activeCycle == null) return;
    final barn = ctrl.activeBarns.first;
    final cycle = ctrl.activeCycle!;
    final maxT = double.tryParse(_maxTempCtrl.text) ?? 30.0;
    final minT = double.tryParse(_minTempCtrl.text) ?? 20.0;
    final hum = double.tryParse(_humidCtrl.text) ?? 55.0;
    final breed = BreedType.values[cycle.breedIndex.clamp(0, BreedType.values.length - 1)];
    setState(() {
      _recommendation = VentilationAdvisor.recommendDay(
        barn: barn, dayNumber: widget.day, maxOutsideTemp: maxT, minOutsideTemp: minT,
        birdCount: cycle.totalBirdCount, breed: breed, humidity: hum,
      );
    });
  }

  void _initSensorCtrls(VentilationController ctrl) {
    if (ctrl.activeBarns.isNotEmpty) {
      final barn = ctrl.activeBarns.first;
      _tempReadingCtrls = List.generate(barn.tempSensorCount, (_) => TextEditingController());
      _humReadingCtrls  = List.generate(barn.humiditySensorCount, (_) => TextEditingController());
    }
  }

  void _loadExistingData(VentilationController ctrl) {
    final existing = ctrl.cycleTemps.where((t) => t.dayNumber == widget.day).firstOrNull;
    if (existing != null) {
      _maxTempCtrl.text  = existing.maxOutsideTemp.toString();
      _minTempCtrl.text  = existing.minOutsideTemp.toString();
      _humidCtrl.text    = existing.humidity.toString();
      final tr = existing.actualTempReadingList;
      for (int i = 0; i < _tempReadingCtrls.length && i < tr.length; i++) { _tempReadingCtrls[i].text = tr[i].toString(); }
      final hr = existing.actualHumidityReadingList;
      for (int i = 0; i < _humReadingCtrls.length && i < hr.length; i++) { _humReadingCtrls[i].text = hr[i].toString(); }
      _exhDayCtrl.text    = existing.actualExhaustsRunningDay.toString();
      _dutyDayCtrl.text   = existing.actualDutyPercentDay.toString();
      _exhNightCtrl.text  = existing.actualExhaustsRunningNight.toString();
      _dutyNightCtrl.text = existing.actualDutyPercentNight.toString();
      _notesCtrl.text     = existing.notes ?? '';
      _saved = true;
      _runAnalysis(ctrl);
    }
  }

  void _runAnalysis(VentilationController ctrl) {
    final results = ctrl.analyzeSpecificDayAllBarns(widget.day);
    setState(() => _analyses = results);
  }

  Future<void> _saveAndAnalyze() async {
    final ctrl = context.read<VentilationController>();
    final maxT = double.tryParse(_maxTempCtrl.text);
    final minT = double.tryParse(_minTempCtrl.text);
    if (maxT == null || minT == null) { _showSnack('أدخل درجة الحرارة العظمى والصغرى'); return; }

    await ctrl.saveDayData(
      day: widget.day,
      maxTemp: maxT,
      minTemp: minT,
      humidity: double.tryParse(_humidCtrl.text) ?? 55,
      actualTempReadings: _tempReadingCtrls.map((c) => double.tryParse(c.text) ?? 0).where((v) => v > 0).toList(),
      actualHumidityReadings: _humReadingCtrls.map((c) => double.tryParse(c.text) ?? 0).where((v) => v > 0).toList(),
      actualExhaustsDay: int.tryParse(_exhDayCtrl.text) ?? 0,
      actualDutyDay: double.tryParse(_dutyDayCtrl.text) ?? 100,
      actualExhaustsNight: int.tryParse(_exhNightCtrl.text) ?? 0,
      actualDutyNight: double.tryParse(_dutyNightCtrl.text) ?? 100,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
    _loadRecommendation(ctrl);
    _runAnalysis(ctrl);
    setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VentilationController>();
    final barnCount = ctrl.activeBarns.length;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card, elevation: 0,
        foregroundColor: _textPrimary,
        title: Text('📅 يوم ${widget.day}', style: const TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 17)),
        centerTitle: true,
        bottom: barnCount > 1 ? TabBar(controller: _tabCtrl, isScrollable: true, indicatorColor: _teal, labelColor: _teal, unselectedLabelColor: _gr,
          tabs: ctrl.activeBarns.map((b) => Tab(text: b.name)).toList()) : null,
      ),
      body: barnCount > 1
          ? TabBarView(controller: _tabCtrl, children: List.generate(barnCount, (i) => _barnView(ctrl, i)))
          : _barnView(ctrl, 0),
    );
  }

  Widget _barnView(VentilationController ctrl, int barnIndex) {
    final barn = barnIndex < ctrl.activeBarns.length ? ctrl.activeBarns[barnIndex] : null;
    final analysis = barnIndex < _analyses.length ? _analyses[barnIndex] : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        // ── اقتراحات اليوم (تظهر أولاً دائماً) ──
        if (_recommendation != null && barnIndex == 0) ...[
          _recommendationBanner(_recommendation!),
          const SizedBox(height: 8),
          _recSchedulesCard(_recommendation!),
          const SizedBox(height: 8),
          _recMetricsCard(_recommendation!),
          const SizedBox(height: 8),
          // ── زر المحاكاة ──
          if (barn != null) _simulationButton(ctrl, barn),
          const SizedBox(height: 12),
        ],
        // ── قسم الإدخال (قابل للطي) ──
        if (barnIndex == 0) _collapsibleInput(ctrl, barn),
        const SizedBox(height: 16),
        // ── التحليل الفعلي ──
        if (analysis != null) ...[
          _scoreBanner(analysis),
          const SizedBox(height: 12),
          _twoCol(_envCard(analysis), _ventCard(analysis, barn)),
          const SizedBox(height: 8),
          _schedulesCard(analysis),
          const SizedBox(height: 8),
          if (barn != null && barn.hasTempSensor) _sensorsCard(analysis),
          const SizedBox(height: 8),
          _metricsCard(analysis),
          const SizedBox(height: 8),
          if (analysis.problems.isNotEmpty) _problemsCard(analysis),
          const SizedBox(height: 8),
          _solutionsCard(analysis, barn),
          const SizedBox(height: 8),
          _recsCard(analysis),
          if (analysis.heatingDeficitKW != null) ...[const SizedBox(height: 8), _heatingCard(analysis)],
          const SizedBox(height: 20),
        ],
      ]),
    );
  }

  // ── بانر اقتراحات اليوم ─────────────────────────────────────────────
  Widget _recommendationBanner(DayRecommendation r) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: _teal.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.auto_awesome_rounded, color: _teal, size: 20)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('💡 اقتراحات يوم ${r.dayNumber}', style: const TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
        Text(r.ventilationType, style: const TextStyle(color: _teal, fontSize: 11)),
      ])),
      if (r.farmingTypeAdjustment > 1.0) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
        child: Text('+${((r.farmingTypeAdjustment - 1) * 100).toStringAsFixed(0)}% بطاريات', style: const TextStyle(color: Colors.orange, fontSize: 9, fontWeight: FontWeight.bold))),
    ]),
    const SizedBox(height: 12),
    _row2('🌡️ المثالية', '${r.idealTemp.toStringAsFixed(1)}°C', '💧 الرطوبة', '${r.idealHumidity.toStringAsFixed(0)}%'),
    _row2('🐔 الوزن', '${r.expectedWeightG.toStringAsFixed(0)} جم', '🌿 العلف', '${r.expectedFeedGPerBird.toStringAsFixed(1)} جم/طائر'),
    _row2('💧 المياه', '${r.expectedWaterMlPerBird.toStringAsFixed(0)} مل/طائر', '🌡️ الفعالة', '${r.effectiveTemp.toStringAsFixed(1)}°C'),
    const SizedBox(height: 8),
    Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
      child: Row(children: [const Icon(Icons.air_rounded, size: 14, color: _teal), const SizedBox(width: 6), Expanded(child: Text(r.airDistribution, style: TextStyle(color: Colors.grey.shade700, fontSize: 11)))])),
    if (r.heatingDeficitKW != null) Padding(padding: const EdgeInsets.only(top: 6),
      child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
        child: Text('🔥 عجز حراري ليلاً: ${r.heatingDeficitKW!.toStringAsFixed(1)} kW', style: const TextStyle(color: Colors.orange, fontSize: 11)))),
  ]));

  Widget _recSchedulesCard(DayRecommendation r) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('⚙️ جدول التشغيل الموصى'),
    const SizedBox(height: 10),
    _scheduleRow(r.daySchedule), const SizedBox(height: 8), _scheduleRow(r.nightSchedule),
    const SizedBox(height: 8),
    Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.cyan.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
      child: Text(r.coolingPadAdvice, style: const TextStyle(color: Colors.cyan, fontSize: 11))),
  ]));

  Widget _recMetricsCard(DayRecommendation r) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📊 مؤشرات اليوم'),
    const SizedBox(height: 10),
    _mRow('التهوية الدنيا', '${r.requiredMinVent.toStringAsFixed(0)} م³/س', _teal),
    _mRow('كثافة التسكين', '${r.stockingDensity.toStringAsFixed(1)} كجم/م²', r.stockingDensity <= 33 ? Colors.green : r.stockingDensity <= 39 ? Colors.orange : Colors.red),
    _mRow('سرعة الهواء', '${r.idealAirSpeed.toStringAsFixed(2)} م/ث', _teal),
    _mRow('إنتاج الحرارة', '${(r.totalHeatProductionW / 1000).toStringAsFixed(2)} kW', Colors.orange),
    _mRow('الفتحات', r.inletAdvice, Colors.blue.shade300),
  ]));

  // ── قسم الإدخال القابل للطي ─────────────────────────────────────────
  Widget _collapsibleInput(VentilationController ctrl, BarnData? barn) => _box(Column(children: [
    GestureDetector(
      onTap: () => setState(() => _inputExpanded = !_inputExpanded),
      child: Row(children: [
        const Icon(Icons.edit_note_rounded, color: _teal, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(_saved ? '✅ بيانات فعلية محفوظة — اضغط للتعديل' : '📝 أدخل بيانات فعلية للتحليل الدقيق', style: TextStyle(color: _saved ? Colors.green : Colors.grey.shade600, fontWeight: FontWeight.w600, fontSize: 13))),
        Icon(_inputExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: _gr),
      ]),
    ),
    if (_inputExpanded) ...[
      const SizedBox(height: 12),
      _inputSection(ctrl, barn),
    ],
  ]));

  // ── حقول الإدخال ───────────────────────────────────────────────────
  Widget _inputSection(VentilationController ctrl, BarnData? barn) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📝 بيانات اليوم ${widget.day}'),
    const SizedBox(height: 12),
    // الطقس
    _ttl2('🌡️ درجات الحرارة الخارجية'),
    Row(children: [
      Expanded(child: _inp(_maxTempCtrl, 'العظمى (نهار)', '°C', Colors.orange)),
      const SizedBox(width: 10),
      Expanded(child: _inp(_minTempCtrl, 'الصغرى (ليل)', '°C', Colors.blue)),
    ]),
    _inp(_humidCtrl, 'الرطوبة', '%', Colors.cyan),
    const SizedBox(height: 12),
    // قراءات الحساسات
    if (barn != null && barn.hasTempSensor && barn.tempSensorPositionList.isNotEmpty) ...[
      _ttl2('📡 قراءات حساسات الحرارة الداخلية'),
      ...List.generate(_tempReadingCtrls.length, (i) {
        final pos = i < barn.tempSensorPositionList.length ? barn.tempSensorPositionList[i] : 'حساس ${i+1}';
        return _inp(_tempReadingCtrls[i], 'حساس ${i+1}: $pos', '°C', _teal);
      }),
      const SizedBox(height: 8),
    ],
    if (barn != null && barn.hasHumiditySensor && barn.humiditySensorPositionList.isNotEmpty) ...[
      _ttl2('📡 قراءات حساسات الرطوبة'),
      ...List.generate(_humReadingCtrls.length, (i) {
        final pos = i < barn.humiditySensorPositionList.length ? barn.humiditySensorPositionList[i] : 'حساس ${i+1}';
        return _inp(_humReadingCtrls[i], 'حساس ${i+1}: $pos', '%', Colors.cyan);
      }),
      const SizedBox(height: 8),
    ],
    // التهوية الفعلية
    _ttl2('⚙️ التهوية الفعلية التي شغّلتها'),
    _ttl3('نهاراً'),
    Row(children: [
      Expanded(child: _inp(_exhDayCtrl, 'عدد الشفاطات', 'شفاط', Colors.orange, isInt: true)),
      const SizedBox(width: 10),
      Expanded(child: _inp(_dutyDayCtrl, 'نسبة التشغيل', '%', Colors.orange)),
    ]),
    _ttl3('ليلاً'),
    Row(children: [
      Expanded(child: _inp(_exhNightCtrl, 'عدد الشفاطات', 'شفاط', Colors.indigo.shade400, isInt: true)),
      const SizedBox(width: 10),
      Expanded(child: _inp(_dutyNightCtrl, 'نسبة التشغيل', '%', Colors.indigo.shade400)),
    ]),
    const SizedBox(height: 8),
    _inp(_notesCtrl, 'ملاحظات (اختياري)', '', _gr),
    const SizedBox(height: 12),
    SizedBox(width: double.infinity, child: ElevatedButton.icon(
      onPressed: _saveAndAnalyze,
      icon: const Icon(Icons.analytics_rounded, size: 18),
      label: Text(_saved ? 'تحديث التحليل' : 'حفظ وتحليل'),
      style: ElevatedButton.styleFrom(backgroundColor: _teal, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
    )),
  ]));

  // ── بانر النتيجة ──────────────────────────────────────────────────
  Widget _scoreBanner(DayAnalysis a) {
    final c = a.score >= 75 ? Colors.green : a.score >= 50 ? Colors.orange : Colors.red;
    final lbl = a.score >= 75 ? 'أداء ممتاز ✅' : a.score >= 50 ? 'أداء متوسط ⚠️' : 'يحتاج تحسين ❌';
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: c.withOpacity(0.3))),
      child: Row(children: [
        CircleAvatar(backgroundColor: c.withOpacity(0.15), radius: 28, child: Text('${a.score.toStringAsFixed(0)}%', style: TextStyle(color: c, fontSize: 15, fontWeight: FontWeight.bold))),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lbl, style: TextStyle(color: c, fontWeight: FontWeight.bold, fontSize: 16)),
          Text('التحليل الشامل ليوم ${a.dayNumber}', style: const TextStyle(color: _gr, fontSize: 12)),
        ])),
      ]));
  }

  // ── بطاقة البيئة ──────────────────────────────────────────────────
  Widget _envCard(DayAnalysis a) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🌡️ البيئة'),
    const SizedBox(height: 8),
    _row2('مثالي', '${a.idealTemp.toStringAsFixed(1)}°C', 'النهار', '${a.maxOutsideTemp.toStringAsFixed(1)}°C'),
    _row2('الليل', '${a.minOutsideTemp.toStringAsFixed(1)}°C', 'الرطوبة', '${a.humidity.toStringAsFixed(0)}%'),
    _row2('الوزن', '${a.expectedWeightG.toStringAsFixed(0)} جم', 'إجمالي الوزن', '${(a.totalLiveWeightKg / 1000).toStringAsFixed(2)} طن'),
    // شارة مصدر الوزن
    Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: a.weightSource.startsWith('وزن مدخل')
            ? const Color(0xFF8B5CF6).withOpacity(0.10)
            : const Color(0xFF0EA5E9).withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: a.weightSource.startsWith('وزن مدخل')
              ? const Color(0xFF8B5CF6).withOpacity(0.35)
              : const Color(0xFF0EA5E9).withOpacity(0.25),
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          a.weightSource.startsWith('وزن مدخل')
              ? Icons.monitor_weight_rounded
              : Icons.auto_awesome_rounded,
          size: 11,
          color: a.weightSource.startsWith('وزن مدخل')
              ? const Color(0xFF8B5CF6)
              : const Color(0xFF0EA5E9),
        ),
        const SizedBox(width: 4),
        Flexible(child: Text(
          a.weightSource,
          style: TextStyle(
            fontSize: 9,
            color: a.weightSource.startsWith('وزن مدخل')
                ? const Color(0xFF8B5CF6)
                : const Color(0xFF0EA5E9),
            fontWeight: FontWeight.w600,
          ),
        )),
      ]),
    ),
  ]));

  // ── بطاقة التهوية ─────────────────────────────────────────────────
  Widget _ventCard(DayAnalysis a, BarnData? barn) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('💨 التهوية'),
    const SizedBox(height: 8),
    _row2('الدنيا', '${a.requiredMinVent.toStringAsFixed(0)} م³/س', 'المتاحة', '${a.totalAvailableVent.toStringAsFixed(0)} م³/س'),
    _row2('نهار مطلوب', a.daySchedule.requiredVent.toStringAsFixed(0), 'ليل مطلوب', a.nightSchedule.requiredVent.toStringAsFixed(0)),
    if (a.actualVentStatus != null) Container(margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
      child: Text('الفعلي: ${a.actualVentStatus}', style: TextStyle(color: Colors.grey.shade700, fontSize: 12))),
  ]));

  // ── بطاقة جداول التشغيل ───────────────────────────────────────────
  Widget _schedulesCard(DayAnalysis a) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('⚙️ جدول تشغيل الشفاطات الموصى'),
    const SizedBox(height: 10),
    _scheduleRow(a.daySchedule),
    const SizedBox(height: 8),
    _scheduleRow(a.nightSchedule),
    if (a.actualVentWarnings.isNotEmpty) ...[
      const SizedBox(height: 10),
      ...a.actualVentWarnings.map((w) => _warnChip(w)),
    ],
  ]));

  Widget _scheduleRow(VentSchedule s) => Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
    child: Row(children: [
      Text(s.label, style: const TextStyle(color: _gr, fontSize: 12, fontWeight: FontWeight.w600)),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.exhaustInstruction, style: const TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
        Text('${s.ventMode} • سرعة: ${s.airSpeed.toStringAsFixed(2)} م/ث', style: const TextStyle(color: _gr, fontSize: 10)),
      ])),
      Text('${s.requiredVent.toStringAsFixed(0)}\nم³/س', style: const TextStyle(color: _teal, fontSize: 11), textAlign: TextAlign.center),
    ]),
  );

  // ── بطاقة الحساسات vs المتوقع ─────────────────────────────────────
  Widget _sensorsCard(DayAnalysis a) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📡 قراءات الحساسات: الفعلي vs المتوقع'),
    const SizedBox(height: 10),
    ...a.tempSensorAnalyses.map((s) => Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: s.isOk ? _teal.withOpacity(0.3) : Colors.orange.withOpacity(0.5))),
      child: Row(children: [
        Icon(s.isInBroodingZone ? Icons.child_care_rounded : Icons.sensors_rounded, size: 16, color: s.isInBroodingZone ? Colors.amber : _teal),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('حساس ${s.sensorIndex}: ${s.position}', style: const TextStyle(color: _gr, fontSize: 11)),
          Text(s.status, style: TextStyle(color: s.isOk ? Colors.green : Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
          if (s.isInBroodingZone) const Text('📌 منطقة التحضير', style: TextStyle(color: Colors.amber, fontSize: 10)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('متوقع: ${s.expectedTemp.toStringAsFixed(1)}°C', style: const TextStyle(color: _gr, fontSize: 10)),
          if (s.hasReading) Text('فعلي: ${s.actualTemp!.toStringAsFixed(1)}°C', style: TextStyle(color: s.isOk ? Colors.green : Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
          if (!s.hasReading) const Text('— لم تُدخل', style: TextStyle(color: _gr, fontSize: 10)),
        ]),
      ]),
    )),
  ]));

  // ── المؤشرات الرئيسية ─────────────────────────────────────────────
  Widget _metricsCard(DayAnalysis a) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📊 مؤشرات رئيسية'),
    const SizedBox(height: 10),
    _mRow('كثافة التسكين', '${a.stockingDensity.toStringAsFixed(1)} كجم/م²', a.stockingDensity <= 33 ? Colors.green : a.stockingDensity <= 39 ? Colors.orange : Colors.red),
    _mRow('سرعة الهواء المثالية', '${a.idealAirSpeed.toStringAsFixed(2)} م/ث', _teal),
    _mRow('تغيير الهواء ACH', '${a.achDay.toStringAsFixed(0)}/ساعة — ${a.achDayStatus}', _teal),
    _mRow('إنتاج الحرارة الكلي', '${(a.totalHeatProductionW / 1000).toStringAsFixed(2)} kW', Colors.orange),
    _mRow('خلايا التبريد', a.coolingPadRecommendation, Colors.cyan),
    _mRow('الفتحات', a.inletStatus, Colors.blue.shade400),
  ]));

  Widget _mRow(String l, String v, Color c) => Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade100)),
    child: Row(children: [Expanded(child: Text(l, style: const TextStyle(color: _gr, fontSize: 11))), Expanded(flex: 2, child: Text(v, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.end))]));

  // ── المشاكل والتوصيات ─────────────────────────────────────────────
  Widget _problemsCard(DayAnalysis a) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('⚠️ المشاكل المكتشفة (${a.problems.length})'),
    const SizedBox(height: 8),
    ...a.problems.map((p) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: Colors.red.shade300, width: 3))),
      child: Text(p, style: TextStyle(color: Colors.red.shade900, fontSize: 12, height: 1.5)))),
  ]));

  Widget _solutionsCard(DayAnalysis a, BarnData? barn) {
    if (barn == null) return const SizedBox.shrink();
    
    final hasSensorErrors = a.tempSensorAnalyses.any((s) => !s.isOk);
    
    final suggestedSolutions = VentilationSolutions.suggestFromAnalysis(
      idealTemp: a.idealTemp,
      insideTemp: a.avgInsideTemp,
      outsideTemp: a.maxOutsideTemp,
      humidity: a.humidity,
      stockingDensity: a.stockingDensity,
      dayNumber: a.dayNumber,
      hasSensorErrors: hasSensorErrors,
    );

    if (suggestedSolutions.isEmpty) return const SizedBox.shrink();

    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Text('🛠️ حلول مقترحة', style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
        const Spacer(),
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VentilationSolutionsPage())),
          child: const Text('عرض المكتبة', style: TextStyle(color: _teal, fontSize: 11, decoration: TextDecoration.underline)),
        )
      ]),
      const SizedBox(height: 12),
      ...suggestedSolutions.map((sol) => GestureDetector(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const VentilationSolutionsPage()));
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border(right: BorderSide(color: sol.color, width: 3)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
          ),
          child: Row(children: [
            Text(sol.icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(sol.titleAr, style: const TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
              Text(sol.severityLabel, style: TextStyle(color: sol.color, fontSize: 10)),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded, color: _gr, size: 12),
          ]),
        ),
      )),
    ]));
  }

  Widget _recsCard(DayAnalysis a) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('💡 التوصيات'),
    const SizedBox(height: 8),
    ...List.generate(a.recommendations.length, (i) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: _teal, width: 3))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${i + 1}', style: const TextStyle(color: _teal, fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(width: 8),
        Expanded(child: Text(a.recommendations[i], style: TextStyle(color: Colors.grey.shade700, fontSize: 12, height: 1.5))),
      ]))),
  ]));

  Widget _heatingCard(DayAnalysis a) => _box(Row(children: [
    const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 28),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('⚠️ يحتاج تدفئة ليلاً', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14)),
      Text('العجز: ${a.heatingDeficitKW!.toStringAsFixed(1)} كيلوواط (${(a.heatingDeficitKW! * 3412).toStringAsFixed(0)} BTU/ساعة)', style: const TextStyle(color: _gr, fontSize: 12)),
    ])),
  ]));

  // ── زر فتح المحاكاة ────────────────────────────────────────────────
  Widget _simulationButton(VentilationController ctrl, BarnData barn) {
    final cycle = ctrl.activeCycle;
    return _box(GestureDetector(
      onTap: () {
        final existing = ctrl.cycleTemps.where((t) => t.dayNumber == widget.day).firstOrNull;
        final maxT = existing != null ? existing.maxOutsideTemp : (double.tryParse(_maxTempCtrl.text) ?? 30.0);
        final hum = existing != null ? existing.humidity : (double.tryParse(_humidCtrl.text) ?? 55.0);
        Navigator.push(context, MaterialPageRoute(builder: (_) => VizPage(
          barn: barn,
          dayNumber: widget.day,
          birdCount: cycle?.totalBirdCount ?? 5000,
          outsideTemp: maxT,
          outsideHumidity: hum,
          recommendation: _recommendation,
          analysis: _analyses.isNotEmpty ? _analyses.first : null,
        )));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _teal,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: _teal.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.animation_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('🎬 محاكاة التهوية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                Text('عرض تدفق الهواء والحرارة والحساسات', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
          ],
        ),
      ),
    ));
  }

  // ── Helper Widgets ─────────────────────────────────────────────────
  Widget _inp(TextEditingController c, String l, String u, Color col, {bool isInt = false}) => Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(controller: c, keyboardType: TextInputType.numberWithOptions(decimal: !isInt),
    style: const TextStyle(color: _textPrimary, fontSize: 14),
    decoration: InputDecoration(labelText: l, suffixText: u.isEmpty ? null : u, labelStyle: TextStyle(color: col.withOpacity(0.8), fontSize: 12),
      filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade200)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: col, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12))));

  Widget _warnChip(String t) => Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange.withOpacity(0.4))),
    child: Text(t, style: const TextStyle(color: Colors.orange, fontSize: 12)));

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700));

  Widget _box(Widget c) => Container(width: double.infinity, padding: const EdgeInsets.all(14), margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))]), child: c);
  Widget _twoCol(Widget a, Widget b) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: a), const SizedBox(width: 8), Expanded(child: b)]));
  Widget _ttl(String t) => Text(t, style: const TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 13));
  Widget _ttl2(String t) => Padding(padding: const EdgeInsets.only(bottom: 8, top: 4), child: Text(t, style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600, fontSize: 12)));
  Widget _ttl3(String t) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(t, style: const TextStyle(color: _gr, fontSize: 11)));
  Widget _row2(String l1, String v1, String l2, String v2) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l1, style: const TextStyle(color: _gr, fontSize: 10)), Text(v1, style: const TextStyle(color: _textPrimary, fontSize: 12, fontWeight: FontWeight.w600))])),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l2, style: const TextStyle(color: _gr, fontSize: 10)), Text(v2, style: const TextStyle(color: _textPrimary, fontSize: 12, fontWeight: FontWeight.w600))])),
  ]));

  @override
  void dispose() {
    for (final c in [_maxTempCtrl, _minTempCtrl, _humidCtrl, _exhDayCtrl, _dutyDayCtrl, _exhNightCtrl, _dutyNightCtrl, _notesCtrl]) { c.dispose(); }
    for (final c in [..._tempReadingCtrls, ..._humReadingCtrls]) { c.dispose(); }
    _tabCtrl.dispose();
    super.dispose();
  }
}
