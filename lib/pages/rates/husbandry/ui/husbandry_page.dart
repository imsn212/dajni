// husbandry_page.dart — صفحة حاسبات الرعاية والتغذية

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/husbandry/services/husbandry_calculator.dart';
import 'package:dajn/pages/rates/breeds/breed_guide.dart';

part 'feed_water_analytics_page.dart';

class HusbandryPage extends StatelessWidget {
  const HusbandryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    return DefaultTabController(
      length: 4,
      initialIndex: initialIndex.clamp(0, 3),
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('الرعاية والتغذية', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: AppCalcColors.primary,
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: AppCalcColors.primary,
            indicatorWeight: 2.5,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'مياه وعلف'),
              Tab(text: 'الحرارة والرطوبة'),
              Tab(text: 'التحصين'),
              Tab(text: 'الإضاءة'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _FeedWaterDSS(),
            _TempHumidCalc(),
            _VaccineCalc(),
            _LightingTable(),
          ],
        ),
      ),
    );
  }
}


// ════════════════════════════════════════
// نتيجة التحليل الذكي
// ════════════════════════════════════════
class _FarmAnalysisResult {
  final BreedType breed;
  final double expectedFeed;
  final double expectedWater;
  final double feedPerBird;
  final double waterPerBirdMl;
  final double tempFactor;
  final double? actualFeed;
  final double? actualWater;
  final double? actualWaterEntered;
  final double? waterDeviation;
  final double? performance;
  final double? waterPerformance;
  final double? deviation;
  final double? density;
  final double? ventilationM3h;
  final double? totalLiveWeight;
  final double? ventPerKg;
  final double? ventReqM3h;
  final String? ventStatus;
  final Color? ventColor;
  final String status;
  final String statusLabel;
  final Color statusColor;
  final List<String> recommendations;
  final List<FlSpot> expectedCumChart;
  final List<FlSpot> actualCumChart;
  final double cumFeedExpected;
  final double? cumFeedActual;
  // بيانات إضافية مخزونة من التحليل
  final double? humidity;
  final List<FlSpot> expectedWaterCumChart;
  final List<FlSpot> actualWaterCumChart;

  _FarmAnalysisResult({
    required this.breed,
    required this.expectedFeed,
    required this.expectedWater,
    required this.feedPerBird,
    required this.waterPerBirdMl,
    required this.tempFactor,
    this.actualFeed,
    this.actualWater,
    this.actualWaterEntered,
    this.waterDeviation,
    this.performance,
    this.waterPerformance,
    this.deviation,
    this.density,
    this.ventilationM3h,
    this.totalLiveWeight,
    this.ventPerKg,
    this.ventReqM3h,
    this.ventStatus,
    this.ventColor,
    required this.status,
    required this.statusLabel,
    required this.statusColor,
    required this.recommendations,
    required this.expectedCumChart,
    required this.actualCumChart,
    required this.cumFeedExpected,
    this.cumFeedActual,
    this.humidity,
    required this.expectedWaterCumChart,
    required this.actualWaterCumChart,
  });
}

// ════════════════════════════════════════
// مياه وعلف — نظام التحليل الذكي الموحد
// ════════════════════════════════════════
class _FeedWaterDSS extends StatefulWidget {
  const _FeedWaterDSS();
  @override State<_FeedWaterDSS> createState() => _FeedWaterDSSState();
}

class _FeedWaterDSSState extends State<_FeedWaterDSS> {
  // ── مدخلات أساسية ─────────────────────
  final _countCtrl       = TextEditingController();
  final _ageCtrl         = TextEditingController();
  final _tempCtrl        = TextEditingController();
  // ── بيئة العنبر (اختياري) ─────────────
  final _humidCtrl       = TextEditingController();
  final _lengthCtrl      = TextEditingController();
  final _widthCtrl       = TextEditingController();
  final _ventCtrl        = TextEditingController();
  final _avgWeightCtrl   = TextEditingController(); // متوسط الوزن (اختياري)
  String _ventUnit       = 'm3h';
  // ── الفعلي (اختياري) ──────────────────
  final _actualFeedCtrl  = TextEditingController();
  final _cumFeedCtrl     = TextEditingController(); // إجمالي من بداية الدورة
  final _actualWaterCtrl = TextEditingController();

  _FarmAnalysisResult? _result;
  BreedType _selectedBreed = BreedType.ross308;

  // ── منطق التحليل الذكي ────────────────
  _FarmAnalysisResult _analyze({
    required int count, required int age, required double temp, required BreedType breed,
    double? actualFeed, double? actualWaterEntered,
    double? humidity, double? length, double? width,
    double? ventilationM3h, double? avgWeightKg,
    double? cumFeedActual,
  }) {
    // 1) الحسابات القياسية
    final feedPerBirdG   = HusbandryCalculator.calcBroilerFeedByAge(age, breed: breed);
    final expectedFeed   = (count * feedPerBirdG) / 1000.0;
    final factor         = HusbandryCalculator.getTemperatureFactor(temp);
    final expectedWater  = expectedFeed * factor;
    final waterPerBirdMl = (expectedWater / count) * 1000;

    // 2) الكثافة
    double? density;
    if (length != null && width != null && length > 0 && width > 0) {
      density = count / (length * width);
    }

    // 3) أداء العلف
    double? performance, deviation, actualWater;
    if (actualFeed != null && actualFeed > 0) {
      performance = (actualFeed / expectedFeed) * 100;
      deviation   = actualFeed - expectedFeed;
      actualWater = actualFeed * factor;
    }

    // 4) مقارنة الماء الفعلي
    double? waterDeviation, waterPerformance;
    if (actualWaterEntered != null && actualWaterEntered > 0) {
      waterDeviation   = actualWaterEntered - expectedWater;
      waterPerformance = (actualWaterEntered / expectedWater) * 100;
    }

    // 5) تحليل التهوية بالوزن الحي (معيار EU/ASHRAE)
    // المعيار: م³/ساعة/كجم وزن حي
    //  <20°C → 1.5–3   <28°C → 3–5   >28°C → 6–8
    String? ventStatus; Color? ventColor;
    double? totalLiveWeight, ventPerKg, ventReqM3h;

    if (ventilationM3h != null && ventilationM3h > 0) {
      // الوزن: من المستخدم أو تقدير من العمر (نمو مبسط)
      final estWeightKg   = avgWeightKg ?? (feedPerBirdG * 1.8 / 1000.0).clamp(0.08, 3.2);
      totalLiveWeight     = count * estWeightKg;
      ventPerKg           = ventilationM3h / totalLiveWeight;
      final double reqPerKg = temp < 20 ? 3.0 : temp <= 28 ? 5.0 : 8.0;
      ventReqM3h          = totalLiveWeight * reqPerKg;

      if (ventPerKg >= reqPerKg) {
        ventStatus = '✅ تهوية ممتازة — ${ventPerKg.toStringAsFixed(1)} م³/ساعة/كجم (المطلوب: ≥${reqPerKg.toStringAsFixed(0)})';
        ventColor  = Colors.green;
      } else if (ventPerKg >= reqPerKg * 0.7) {
        ventStatus = '⚠️ تهوية مقبولة — ${ventPerKg.toStringAsFixed(1)} م³/ساعة/كجم (يُنصح: ${reqPerKg.toStringAsFixed(0)})';
        ventColor  = Colors.orange;
      } else {
        ventStatus = '🔴 تهوية غير كافية — ${ventPerKg.toStringAsFixed(1)} م³/ساعة/كجم، المطلوب ${reqPerKg.toStringAsFixed(0)}، العجز ${(ventReqM3h - ventilationM3h).toStringAsFixed(0)} م³/ساعة';
        ventColor  = Colors.red;
      }
    }

    // 6) الحالة والتوصيات الشاملة
    String status; String statusLabel; Color statusColor;
    final recs = <String>[];
    final bool heatStress  = temp > 30;
    final bool warmStress  = temp > 27 && temp <= 30;
    final bool highHumid   = humidity != null && humidity > 70;
    final bool lowHumid    = humidity != null && humidity < 40;
    final bool highDensity = density != null && density > 33;
    final bool badVent     = ventilationM3h != null && ventColor == Colors.red;
    final bool warnVent    = ventilationM3h != null && ventColor == Colors.orange;
    final bool waterLow    = waterPerformance != null && waterPerformance < 80;
    final bool waterHigh   = waterPerformance != null && waterPerformance > 125;

    if (performance != null) {
      if (performance >= 95 && performance <= 110) {
        status = 'good'; statusLabel = '✅ أداء ممتاز'; statusColor = Colors.green;
        recs.add('الاستهلاك طبيعي ضمن النطاق المثالي (95–110%) — استمر على نفس الإدارة.');
        if (heatStress) recs.add('💡 الحرارة ${temp.toStringAsFixed(0)}°C مرتفعة — استمر في المتابعة في أوقات الذروة الحرارية.');
      } else if (performance < 95) {
        status = performance < 80 ? 'critical' : 'warning';
        statusLabel = performance < 80 ? '🔴 وضع حرج — مراجعة فورية' : '🟡 تحذير — انخفاض في الاستهلاك';
        statusColor = performance < 80 ? Colors.red : Colors.orange;
        recs.add('العلف أقل من المتوقع بـ ${deviation!.abs().toStringAsFixed(1)} كجم (أداء ${performance.toStringAsFixed(0)}%).');
        if (heatStress) recs.add('🌡️ إجهاد حراري — الحرارة ${temp.toStringAsFixed(0)}°C:\n  • شغّل التبريد التبخيري\n  • قدّم العلف في الفجر وبعد الغروب\n  • وفّر ماءً بارداً باستمرار');
        if (warmStress) recs.add('🌡️ الحرارة ${temp.toStringAsFixed(0)}°C مرتفعة نسبياً — راقب الاستهلاك من 11ص–4م.');
        if (highHumid)  recs.add('💧 رطوبة ${humidity.toStringAsFixed(0)}% عالية:\n  • زد التهوية لخفض الرطوبة\n  • تحقق من تسريب المساقي');
        if (lowHumid)   recs.add('🌵 رطوبة ${humidity.toStringAsFixed(0)}% منخفضة — رش الفرشة أو استخدم رذاذ التبريد.');
        if (highDensity) recs.add('📦 كثافة ${density.toStringAsFixed(1)} طائر/م² — وزّع العلافات والمساقي بشكل أفضل.');
        if (badVent)    recs.add('💨 التهوية غير كافية — CO₂ وNH₃ مرتفعة تُثبط الشهية:\n  • الهدف ${ventReqM3h?.toStringAsFixed(0) ?? "؟"} م³/ساعة\n  • افحص المراوح والفتحات');
        if (warnVent)   recs.add('💨 التهوية مقبولة — زدها في أوقات الذروة الحرارية.');
        recs.add('🔍 تحقق أيضاً من:\n  • ضغط الماء في المساقي\n  • حالة العلافات وارتفاعها\n  • علامات مرضية (خمول، إسهال)\n  • جودة العلف (رائحة، رطوبة)');
        recs.add('⚠️ حرارة ${temp.toStringAsFixed(0)}°C مرتفعة — الطيور تُقلل أكلها، حسّن التبريد.');
        recs.add('💡 درجة الحرارة المثالية لعمر $age يوم: ${HusbandryCalculator.getIdealTemperature(breed, age).toStringAsFixed(0)}°C');
      } else {
        status = 'warning'; statusLabel = '🟠 زيادة غير طبيعية في الاستهلاك'; statusColor = Colors.deepOrange;
        recs.add('العلف أعلى من المتوقع بـ ${deviation!.toStringAsFixed(1)} كجم (${performance.toStringAsFixed(0)}%).');
        recs.add('🔍 تحقق من:\n  • هدر العلف في التربة أو خارج الصواني\n  • ارتفاع العلافات غير الصحيح\n  • دقة الميزان المستخدم\n  • وجود قوارض أو حيوانات');
        if (density != null && density < 20) recs.add('📦 كثافة منخفضة — الهدر يزيد مع التحرك الحر الواسع.');
      }
    } else {
      final anyProblem = heatStress || highHumid || lowHumid || highDensity || badVent;
      if (anyProblem) {
        status = 'warning'; statusLabel = '⚠️ انتبه — ضغط بيئي'; statusColor = Colors.orange;
        if (heatStress)  recs.add('🌡️ حرارة ${temp.toStringAsFixed(0)}°C مرتفعة — أدخل العلف الفعلي لمعرفة التأثير.');
        if (highHumid)   recs.add('💧 رطوبة ${humidity.toStringAsFixed(0)}% مرتفعة — زد التهوية.');
        if (lowHumid)    recs.add('🌵 رطوبة ${humidity.toStringAsFixed(0)}% منخفضة — رش الفرشة.');
        if (highDensity) recs.add('📦 كثافة ${density.toStringAsFixed(1)} طائر/م² — فوق الحد الموصى (30–33).');
        if (badVent)     recs.add('💨 التهوية غير كافية — حسّن دوران الهواء لمنع تراكم الغازات.');
      } else {
        status = 'good'; statusLabel = '✅ بيئة مناسبة'; statusColor = Colors.green;
        recs.add('أدخل العلف والماء الفعليين للحصول على تحليل الأداء الكامل.');
      }
    }

    // توصيات الماء الفعلي
    if (waterLow)  recs.add('💧 الماء المسحوب أقل من المتوقع:\n  • تحقق من انسداد المساقي\n  • افحص ضغط الماء\n  • هل جميع خطوط الماء تعمل؟');
    if (waterHigh) recs.add('💧 الماء المسحوب أعلى من المتوقع بكثير:\n  • تحقق من تسريب خطوط المياه\n  • افحص دقة العداد\n  • تأكد من ضبط مستوى المساقي');

    // ── حساب بيانات الرسم البياني التراكمي ─────────────────
    final expectedCumChart      = <FlSpot>[];
    final actualCumChart        = <FlSpot>[];
    final expectedWaterCumChart = <FlSpot>[];
    final actualWaterCumChart   = <FlSpot>[];
    double cum = 0, cumAtAge = 0;
    final perfRatio = performance != null ? (performance / 100.0) : null;
    for (int d = 1; d <= 35; d++) {
      cum += (HusbandryCalculator.calcBroilerFeedByAge(d, breed: breed) * count) / 1000.0;
      final waterCum = double.parse((cum * factor).toStringAsFixed(1));
      expectedCumChart.add(FlSpot(d.toDouble(), double.parse(cum.toStringAsFixed(1))));
      expectedWaterCumChart.add(FlSpot(d.toDouble(), waterCum));
      if (perfRatio != null) {
        actualCumChart.add(FlSpot(d.toDouble(), double.parse((cum * perfRatio).toStringAsFixed(1))));
        actualWaterCumChart.add(FlSpot(d.toDouble(), double.parse((waterCum * perfRatio).toStringAsFixed(1))));
      }
      if (d == age) cumAtAge = cum;
    }

    return _FarmAnalysisResult(
      breed: breed,
      expectedFeed: expectedFeed, expectedWater: expectedWater,
      feedPerBird: feedPerBirdG, waterPerBirdMl: waterPerBirdMl,
      tempFactor: factor, actualFeed: actualFeed,
      actualWater: actualWater, actualWaterEntered: actualWaterEntered,
      waterDeviation: waterDeviation, waterPerformance: waterPerformance,
      performance: performance, deviation: deviation,
      density: density, ventilationM3h: ventilationM3h,
      totalLiveWeight: totalLiveWeight, ventPerKg: ventPerKg, ventReqM3h: ventReqM3h,
      ventStatus: ventStatus, ventColor: ventColor,
      status: status, statusLabel: statusLabel, statusColor: statusColor,
      recommendations: recs,
      expectedCumChart: expectedCumChart,
      actualCumChart: actualCumChart,
      cumFeedExpected: cumAtAge,
      cumFeedActual: cumFeedActual ?? actualFeed,
      humidity: humidity,
      expectedWaterCumChart: expectedWaterCumChart,
      actualWaterCumChart: actualWaterCumChart,
    );
  }



  void _calc() {
    final count = int.tryParse(_countCtrl.text) ?? 0;
    final age   = int.tryParse(_ageCtrl.text) ?? 0;
    final temp  = double.tryParse(_tempCtrl.text) ?? 0.0;
    if (count <= 0 || age <= 0 || temp <= 0) return;

    final actualFeed         = double.tryParse(_actualFeedCtrl.text);
    final cumFeedActual      = double.tryParse(_cumFeedCtrl.text);
    final actualWaterEntered = double.tryParse(_actualWaterCtrl.text);
    final humidity           = double.tryParse(_humidCtrl.text);
    final length             = double.tryParse(_lengthCtrl.text);
    final width              = double.tryParse(_widthCtrl.text);
    final avgWeightG         = double.tryParse(_avgWeightCtrl.text);
    final avgWeightKg        = avgWeightG != null ? avgWeightG / 1000.0 : null;
    final ventRaw            = double.tryParse(_ventCtrl.text);
    final ventM3h            = ventRaw == null ? null
        : _ventUnit == 'm3h' ? ventRaw : ventRaw * 60;

    setState(() {
      _result = _analyze(
        count: count, age: age, temp: temp, breed: _selectedBreed,
        actualFeed: actualFeed, actualWaterEntered: actualWaterEntered,
        humidity: humidity, length: length, width: width,
        ventilationM3h: ventM3h, avgWeightKg: avgWeightKg,
        cumFeedActual: cumFeedActual,
      );
    });
  }

  void _openAnalytics(BuildContext context) {
    _calc();
    if (_result == null) return;
    final count = int.tryParse(_countCtrl.text) ?? 0;
    final age   = int.tryParse(_ageCtrl.text) ?? 0;
    final temp  = double.tryParse(_tempCtrl.text) ?? 0.0;
    Navigator.push(context, MaterialPageRoute(builder: (_) =>
      _FeedWaterAnalyticsPage(r: _result!, count: count, age: age, temp: temp)));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // ── العنوان ──────────────────────────────
        const FormulaCard(
          formula: 'العلف المتوقع = عدد الطيور × علف الطائر(العمر)\nالماء = العلف × معامل الحرارة\nالتهوية = م³/ساعة ÷ (عدد الطيور × متوسط الوزن)',
          explanation: 'نظام تحليل ذكي موحد: يحسب العلف والماء والتهوية ويقيّم أداء المزرعة في خطوة واحدة.',
        ),

        const SectionTitle(title: 'السلالة'),
        _breedSelector(),
        const SizedBox(height: 12),

        // ── مدخلات أساسية ─────────────────────
        const SectionTitle(title: 'المدخلات الأساسية'),
        CalcInputField(controller: _countCtrl, label: 'عدد الطيور',       icon: Icons.groups_rounded,          isInteger: true),
        CalcInputField(controller: _ageCtrl,   label: 'عمر الطائر',        unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
        CalcInputField(controller: _tempCtrl,  label: 'درجة الحرارة',      unit: '°C',  icon: Icons.thermostat_rounded),

        // ── بيئة العنبر ────────────────────────
        const SizedBox(height: 12),
        const SectionTitle(title: 'بيانات العنبر (اختياري)'),
        CalcInputField(controller: _humidCtrl, label: 'الرطوبة النسبية', unit: '%', icon: Icons.water_outlined),
        Row(children: [
          Expanded(child: CalcInputField(controller: _lengthCtrl, label: 'طول العنبر', unit: 'م', icon: Icons.straighten_rounded)),
          const SizedBox(width: 10),
          Expanded(child: CalcInputField(controller: _widthCtrl,  label: 'عرض العنبر', unit: 'م', icon: Icons.straighten_rounded)),
        ]),
        // ── التهوية مع اختيار الوحدة ────────────
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: CalcInputField(
            controller: _ventCtrl,
            label: 'كمية الهواء',
            unit: _ventUnit == 'm3h' ? 'م³/ساعة' : 'م³/دقيقة',
            icon: Icons.air_rounded,
          )),
          const SizedBox(width: 8),
          ToggleButtons(
            isSelected: [_ventUnit == 'm3h', _ventUnit == 'm3min'],
            onPressed: (i) => setState(() => _ventUnit = i == 0 ? 'm3h' : 'm3min'),
            borderRadius: BorderRadius.circular(8),
            selectedColor: Colors.white,
            fillColor: AppCalcColors.primary,
            color: AppCalcColors.textSecond,
            constraints: const BoxConstraints(minWidth: 52, minHeight: 40),
            children: const [
              Text('/س', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Text('/د', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ]),
        // ── متوسط الوزن لتحسين تحليل التهوية ──
        CalcInputField(controller: _avgWeightCtrl, label: 'متوسط وزن الطائر (اختياري)', unit: 'جرام', icon: Icons.monitor_weight_outlined),

        // ── الفعلي للمقارنة ──────────────────────
        const SizedBox(height: 12),
        const SectionTitle(title: 'الاستهلاك الفعلي (للمقارنة)'),
        CalcInputField(controller: _actualFeedCtrl,  label: 'العلف اليومي الفعلي',             unit: 'كجم', icon: Icons.scale_rounded),
        CalcInputField(controller: _cumFeedCtrl,      label: 'إجمالي العلف من بداية الدورة',  unit: 'كجم', icon: Icons.inventory_2_rounded),
        CalcInputField(controller: _actualWaterCtrl, label: 'الماء المسحوب فعلياً',          unit: 'لتر', icon: Icons.water_drop_outlined),

        const SizedBox(height: 18),
        // زر تحليل الأداء (يحسب وينتقل للصفحة الكاملة)
        Builder(builder: (ctx) => SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _openAnalytics(ctx),
            icon: const Icon(Icons.bar_chart_rounded, size: 20),
            label: const Text('تحليل الأداء الشامل 📈', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppCalcColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        )),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _breedSelector() {
    return SizedBox(
      height: 135,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: BreedType.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final breed = BreedType.values[index];
          final isSelected = _selectedBreed == breed;

          return GestureDetector(
            onTap: () => setState(() => _selectedBreed = breed),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 110,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFF39C12).withOpacity(0.15) : AppCalcColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? const Color(0xFFF39C12) : AppCalcColors.divider,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected ? const Color(0xFFF39C12).withOpacity(0.2) : Colors.black12,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // صورة السلالة
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withOpacity(0.05) : AppCalcColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      breed.imagePath,
                      width: 50,
                      height: 50,
                      fit: BoxFit.contain,
                      errorBuilder: (c, o, s) => const Icon(
                        Icons.broken_image,
                        size: 40,
                        color: Colors.white24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // اسم السلالة
                  Text(
                    breed.displayName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? const Color(0xFFF39C12) : AppCalcColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════
// استهلاك العلف — نظام تحليل ذكي
// ════════════════════════════════════════
class _FeedCalc extends StatefulWidget {
  const _FeedCalc();
  @override State<_FeedCalc> createState() => _FeedCalcState();
}

class _FeedCalcState extends State<_FeedCalc> {
  final _ageCtrl        = TextEditingController();
  final _countCtrl      = TextEditingController();
  final _actualFeedCtrl = TextEditingController();
  final _tempCtrl       = TextEditingController();

  double? _feedPerBird;
  double? _expectedTotal;
  double? _performance;
  double? _deviation;
  String? _status;
  Color?  _statusColor;
  String? _statusLabel;
  List<String> _recs = [];

  void _calc() {
    final age        = int.tryParse(_ageCtrl.text) ?? 0;
    final count      = int.tryParse(_countCtrl.text) ?? 0;
    final actualFeed = double.tryParse(_actualFeedCtrl.text);
    final temp       = double.tryParse(_tempCtrl.text);
    if (age <= 0 || count <= 0) return;

    final fpb      = HusbandryCalculator.calcBroilerFeedByAge(age);
    final expected = (fpb * count) / 1000.0;

    double? perf, dev;
    String? st, stLabel; Color? stColor;
    final recs = <String>[];

    if (actualFeed != null && actualFeed > 0) {
      perf = (actualFeed / expected) * 100;
      dev  = actualFeed - expected;

      if (perf >= 95 && perf <= 110) {
        st = 'good'; stLabel = '✅ أداء ممتاز'; stColor = Colors.green;
        recs.add('الاستهلاك طبيعي ضمن النطاق المثالي (95–110%).');
      } else if (perf < 95) {
        st = perf < 80 ? 'critical' : 'warning';
        stLabel = perf < 80 ? '🔴 وضع حرج' : '🟡 تحذير — انخفاض';
        stColor = perf < 80 ? Colors.red : Colors.orange;
        recs.add('العلف ${dev.abs().toStringAsFixed(1)} كجم أقل من المتوقع (${perf.toStringAsFixed(0)}%).');
        if (temp != null && temp > 30) recs.add('⚠️ حرارة ${temp.toStringAsFixed(0)}°C مرتفعة — الطيور تُقلل أكلها، حسّن التبريد.');
        recs.add('🔍 تحقق من: توزيع العلافات • ضغط المياه • غياب مرض.');
        recs.add('💡 درجة الحرارة المثالية لعمر $age يوم: ${HusbandryCalculator.getIdealTemperature(BreedType.ross308, age).toStringAsFixed(0)}°C');
      } else {
        st = 'warning'; stLabel = '🟠 زيادة غير طبيعية'; stColor = Colors.deepOrange;
        recs.add('العلف ${dev.toStringAsFixed(1)} كجم أعلى من المتوقع (${perf.toStringAsFixed(0)}%).');
        recs.add('🔍 تحقق من: هدر العلف • دقة الوزن عند التوزيع • تسريب من العلافات.');
      }
    }

    setState(() {
      _feedPerBird    = fpb;
      _expectedTotal  = expected;
      _performance    = perf;
      _deviation      = dev;
      _status         = st;
      _statusColor    = stColor;
      _statusLabel    = stLabel;
      _recs           = recs;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'العلف المتوقع = عدد الطيور × علف الطائر (من الجدول)\nالأداء% = (الفعلي ÷ المتوقع) × 100',
          explanation: 'جدول Ross 308 / Cobb 500 — أرقام مزرعية عملية.',
        ),
        const SectionTitle(title: 'المدخلات الأساسية'),
        CalcInputField(controller: _ageCtrl,   label: 'عمر الطيور', unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
        CalcInputField(controller: _countCtrl, label: 'عدد الطيور', icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _tempCtrl,  label: 'درجة الحرارة (اختياري)', unit: '°C', icon: Icons.thermostat_rounded),
        const SizedBox(height: 8),
        const SectionTitle(title: 'العلف الفعلي (للمقارنة)'),
        CalcInputField(controller: _actualFeedCtrl, label: 'العلف المستهلك فعلياً', unit: 'كجم', icon: Icons.scale_rounded),
        const SizedBox(height: 16),
        CalcButton(onPressed: _calc),

        if (_feedPerBird != null) ...[
          const SizedBox(height: 20),

          // بطاقة الحالة
          if (_statusLabel != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: _statusColor!.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _statusColor!.withOpacity(0.5), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_statusLabel!, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _statusColor)),
                  if (_performance != null) ...[
                    const SizedBox(height: 8),
                    Text('نسبة الأداء: ${_performance!.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 13, color: _statusColor, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (_performance! / 100).clamp(0.0, 1.5),
                        minHeight: 10,
                        backgroundColor: AppCalcColors.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(_statusColor!),
                      ),
                    ),
                  ],
                ],
              ),
            ),

          const SectionTitle(title: '📊 الاستهلاك القياسي'),
          ResultRow(label: 'علف الطائر الواحد',  value: '${_feedPerBird!.toStringAsFixed(0)} جرام', icon: Icons.restaurant_rounded,  color: AppCalcColors.primary),
          ResultRow(label: 'إجمالي القطيع',       value: '${_expectedTotal!.toStringAsFixed(1)} كجم', icon: Icons.inventory_2_rounded, color: AppCalcColors.primaryLight),

          if (_deviation != null) ...[
            const SizedBox(height: 10),
            const SectionTitle(title: '🏭 المقارنة'),
            ResultRow(label: 'العلف الفعلي',      value: '${double.parse(_actualFeedCtrl.text).toStringAsFixed(1)} كجم', icon: Icons.scale_rounded, color: _statusColor!),
            ResultRow(label: 'الانحراف',          value: '${_deviation! >= 0 ? '+' : ''}${_deviation!.toStringAsFixed(1)} كجم', icon: Icons.compare_arrows_rounded, color: _statusColor!),
            ResultRow(label: 'علف الطائر (فعلي)', value: '${((double.parse(_actualFeedCtrl.text) / int.parse(_countCtrl.text)) * 1000).toStringAsFixed(0)} جرام', icon: Icons.restaurant_menu_rounded, color: _statusColor!),
          ],

          if (_recs.isNotEmpty) ...[
            const SizedBox(height: 14),
            const SectionTitle(title: '💡 التوصيات'),
            ..._recs.map((rec) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppCalcColors.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border(right: BorderSide(color: _statusColor ?? AppCalcColors.primary, width: 3)),
              ),
              child: Text(rec, style: const TextStyle(fontSize: 13, height: 1.5, color: AppCalcColors.textPrimary)),
            )),
          ],
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}


// ════════════════════════════════════════
// الحرارة والرطوبة
// ════════════════════════════════════════
class _TempHumidCalc extends StatefulWidget {
  const _TempHumidCalc();
  @override State<_TempHumidCalc> createState() => _TempHumidCalcState();
}

class _TempHumidCalcState extends State<_TempHumidCalc> {
  final _ageCtrl = TextEditingController();
  List<double>? _tempRange;
  List<double>? _humidRange;
  BreedType _selectedBreed = BreedType.ross308;

  void _calc() {
    final age = int.tryParse(_ageCtrl.text) ?? 0;
    if (age > 0) {
      setState(() {
        _tempRange  = HusbandryCalculator.getTemperatureRange(_selectedBreed, age);
        _humidRange = HusbandryCalculator.getHumidityRange(_selectedBreed, age);
      });
    }
  }

  void _showDetailsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppCalcColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (ctx, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              children: [
                const Text('جدول الحرارة والرطوبة الشامل', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppCalcColors.textPrimary), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                const Text('📅 الجدول اليومي للسلالة:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppCalcColors.textPrimary)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(AppCalcColors.cardBg),
                    columns: const [
                      DataColumn(label: Text('العمر', style: TextStyle(color: AppCalcColors.textPrimary, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('الحرارة', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('الرطوبة', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
                    ],
                    rows: List.generate(35, (i) {
                      final day = i + 1;
                      final t = HusbandryCalculator.getIdealTemperature(_selectedBreed, day);
                      final h = HusbandryCalculator.getIdealHumidity(_selectedBreed, day);
                      return DataRow(cells: [
                        DataCell(Text('يوم $day', style: const TextStyle(color: AppCalcColors.textSecond))),
                        DataCell(Text('${t.toStringAsFixed(1)} °C', style: const TextStyle(color: AppCalcColors.textPrimary, fontWeight: FontWeight.bold))),
                        DataCell(Text('${h.toStringAsFixed(0)} %', style: const TextStyle(color: AppCalcColors.textPrimary))),
                      ]);
                    }),
                  ),
                ),
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildBreedSelector() {
    return SizedBox(
      height: 135,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: BreedType.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final breed = BreedType.values[index];
          final isSelected = _selectedBreed == breed;

          return GestureDetector(
            onTap: () => setState(() => _selectedBreed = breed),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 110,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFF39C12).withOpacity(0.15) : AppCalcColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? const Color(0xFFF39C12) : AppCalcColors.divider,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected ? const Color(0xFFF39C12).withOpacity(0.2) : Colors.black12,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withOpacity(0.05) : AppCalcColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      breed.imagePath,
                      width: 50,
                      height: 50,
                      fit: BoxFit.contain,
                      errorBuilder: (c, o, s) => const Icon(Icons.broken_image, size: 40, color: Colors.white24),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    breed.displayName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? const Color(0xFFF39C12) : AppCalcColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHumidityEffect() {
    final age = int.tryParse(_ageCtrl.text) ?? 1;
    final idealTemp = HusbandryCalculator.getIdealTemperature(_selectedBreed, age);
    final idealHum = HusbandryCalculator.getIdealHumidity(_selectedBreed, age);

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppCalcColors.cardBg, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡 تأثير الرطوبة على الحرارة المحسوسة:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
          const SizedBox(height: 10),
          const Text('كلما زادت الرطوبة 10% عن المثالي، يجب خفض حرارة العنبر 1°C.\nوكلما قلت الرطوبة 10% عن المثالي، يجب رفع حرارة العنبر 1°C.', style: TextStyle(color: AppCalcColors.textSecond, fontSize: 13, height: 1.5)),
          const SizedBox(height: 15),
          ...[30, 40, 50, 60, 70, 80].map((hum) {
            final adjustedTemp = idealTemp + ((idealHum - hum) / 10);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.water_drop_outlined, color: Colors.blue, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text('عند رطوبة $hum% :', style: const TextStyle(color: AppCalcColors.textPrimary, fontSize: 14))),
                  Text('الحرارة المطلوبة ${adjustedTemp.toStringAsFixed(1)} °C', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'النطاق المثالي للحرارة والرطوبة\nحسب دليل السلالة',
          explanation: 'درجات الحرارة والرطوبة قابلة للتغيير استجابة لظروف التربية.',
        ),
        const SectionTitle(title: 'اختر السلالة'),
        _buildBreedSelector(),
        const SizedBox(height: 20),
        CalcInputField(controller: _ageCtrl, label: 'عمر الطيور', unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
        CalcButton(onPressed: _calc, label: 'احسب النتائج'),
        if (_tempRange != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'نطاق الحرارة المثالية', value: '${_tempRange![0].toStringAsFixed(1)}–${_tempRange![1].toStringAsFixed(1)} °C', icon: Icons.thermostat_rounded, color: Colors.orange),
          ResultRow(label: 'نطاق الرطوبة المثالية', value: '${_humidRange![0].toStringAsFixed(0)}–${_humidRange![1].toStringAsFixed(0)} %', icon: Icons.water_outlined, color: Colors.blue),
          
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _showDetailsSheet,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFF39C12).withOpacity(0.1),
                border: Border.all(color: const Color(0xFFF39C12)),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFF39C12).withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.table_chart_rounded, color: Color(0xFFF39C12), size: 24),
                  ),
                  const SizedBox(width: 15),
                  const Expanded(
                    child: Text('اضغط لفتح الجدول الشامل للحرارة والرطوبة', style: TextStyle(color: Color(0xFFF39C12), fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFF39C12), size: 16),
                ],
              ),
            ),
          ),
          
          _buildHumidityEffect(),
        ],
        const SizedBox(height: 20),
        const InfoCard(
          text: 'تقل درجة الحرارة بمعدل 2.5–3°C أسبوعياً من 34°C (أول أيام) حتى 18–20°C (عند الذبح). قياس الحرارة يكون على مستوى ظهر الطائر.',
          icon: Icons.tips_and_updates_rounded,
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// ماء التحصين
// ════════════════════════════════════════
class _VaccineCalc extends StatefulWidget {
  const _VaccineCalc();
  @override State<_VaccineCalc> createState() => _VaccineCalcState();
}

class _VaccineCalcState extends State<_VaccineCalc> {
  final _countCtrl = TextEditingController();
  final _ageCtrl   = TextEditingController();
  String _method = 'drinking';
  double? _result;
  String? _unit;

  void _calc() {
    final count = int.tryParse(_countCtrl.text) ?? 0;
    final age   = int.tryParse(_ageCtrl.text)   ?? 0;
    if (count <= 0) return;
    double res;
    String u;
    switch (_method) {
      case 'drinking':
        res = HusbandryCalculator.calcVaccinationWater(count, age);
        u   = 'لتر (ماء شرب)';
        break;
      case 'spray':
        res = HusbandryCalculator.calcSprayVaccination(count);
        u   = 'مل (محلول رش)';
        break;
      default:
        res = HusbandryCalculator.calcEyeDropVaccination(count);
        u   = 'مل (ماء مقطر)';
    }
    setState(() { _result = res; _unit = u; });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'شرب: مل/طائر × عدد الطيور\nرش: 250–750 مل / ألف طائر\nعين: 30 مل / ألف جرعة',
          explanation: 'المصدر: دليل التحصين — Boehringer Ingelheim',
        ),
        CalcInputField(controller: _countCtrl, label: 'عدد الطيور', icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _ageCtrl,   label: 'العمر',      unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
        const SizedBox(height: 8),
        const Text('طريقة التحصين:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        ...[ ('drinking', 'بالماء (شرب)'), ('spray', 'بالرش'), ('eyedrop', 'بالتقطير (عين)') ].map((m) =>
          RadioListTile<String>(
            value: m.$1, groupValue: _method,
            title: Text(m.$2, style: const TextStyle(fontSize: 14)),
            activeColor: AppCalcColors.primary,
            dense: true,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) => setState(() => _method = v!),
          )
        ),
        CalcButton(onPressed: _calc),
        if (_result != null) ...[
          const SizedBox(height: 20),
          ResultCard(value: _result!.toStringAsFixed(1), unit: _unit!, accentColor: AppCalcColors.primary),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// برنامج الإضاءة
// ════════════════════════════════════════
class _LightingTable extends StatelessWidget {
  const _LightingTable();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'برنامج الإضاءة — تسمين (Broiler)',
          explanation: 'المصدر: Aviagen Ross Management Supplement 2023',
        ),
        ...HusbandryCalculator.broilerLightingSchedule.map((item) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppCalcColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppCalcColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: AppCalcColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.lightbulb_rounded, color: AppCalcColors.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['period'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('${item['hours']} ساعة  •  ${item['lux']} لوكس', style: const TextStyle(color: AppCalcColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                    Text(item['note'] as String, style: const TextStyle(color: AppCalcColors.textSecond, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        )),
        const SizedBox(height: 8),
        const InfoCard(
          text: 'أول 7 أيام: 30-50 لوكس لضمان وصول الكتاكيت للعلف والماء. بعدها خفّض لـ 5-10 لوكس لتحسين FCR وتقليل الإجهاد.',
          icon: Icons.tips_and_updates_rounded,
        ),
      ],
    );
  }
}
