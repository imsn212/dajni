// ventilation_page.dart — صفحة حاسبات التهوية + نظام التحليل الذكي

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/ventilation/services/ventilation_calculator.dart';
import 'package:dajn/pages/rates/ventilation/services/ventilation_analysis_result.dart';
import 'package:dajn/pages/rates/breeds/breed_guide.dart';

part 'vent_analytics_top.dart';

class VentilationPage extends StatelessWidget {
  const VentilationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    return DefaultTabController(
      length: 3,
      initialIndex: initialIndex.clamp(0, 2),
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('التهوية', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0, centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFF00838F),
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: Color(0xFF00838F),
            indicatorWeight: 2.5,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'تحليل شامل'),
              Tab(text: 'احتياجات التهوية'),
              Tab(text: 'التدفئة'),
            ],
          ),
        ),
        body: const TabBarView(children: [
          _VentilationDSS(),
          _CFMCalc(),
          _HeatingCalc(),
        ]),
      ),
    );
  }
}

const _ventColor = Color(0xFF00838F);

// ════════════════════════════════════════
// تاب التحليل الشامل — المدخلات الموحدة
// ════════════════════════════════════════
class _VentilationDSS extends StatefulWidget {
  const _VentilationDSS();
  @override State<_VentilationDSS> createState() => _VentilationDSSState();
}

class _VentilationDSSState extends State<_VentilationDSS> {
  final _countCtrl      = TextEditingController();
  final _ageCtrl        = TextEditingController();
  final _weightCtrl     = TextEditingController();
  final _lengthCtrl     = TextEditingController();
  final _widthCtrl      = TextEditingController();
  final _heightCtrl     = TextEditingController();
  final _inTempCtrl     = TextEditingController();
  final _outTempDayCtrl = TextEditingController();
  final _outTempNightCtrl = TextEditingController();
  final _humidCtrl      = TextEditingController();
  
  final _actualVentCtrl = TextEditingController();
  String _actualVentUnit = 'm3h';

  final _fanCountCtrl   = TextEditingController();
  final _fanCapCtrl     = TextEditingController();
  final _fanEffCtrl     = TextEditingController(text: '95'); // افتراضي 95%
  final _dutyCtrl       = TextEditingController(text: '100');
  
  final _inletCountCtrl = TextEditingController();
  final _inletWCtrl     = TextEditingController();
  final _inletHCtrl     = TextEditingController();
  
  final _coolingLenCtrl = TextEditingController();
  final _coolingHgtCtrl = TextEditingController();

  final _feedCtrl       = TextEditingController();

  BreedType _breed = BreedType.ross308;

  void _openAnalytics(BuildContext ctx) {
    final count   = int.tryParse(_countCtrl.text) ?? 0;
    final age     = int.tryParse(_ageCtrl.text) ?? 0;
    final weight  = double.tryParse(_weightCtrl.text);
    final length  = double.tryParse(_lengthCtrl.text) ?? 0;
    final width   = double.tryParse(_widthCtrl.text) ?? 0;
    final height  = double.tryParse(_heightCtrl.text) ?? 0;
    final inTemp  = double.tryParse(_inTempCtrl.text) ?? 0;
    final outDay  = double.tryParse(_outTempDayCtrl.text) ?? inTemp;
    final outNight = double.tryParse(_outTempNightCtrl.text) ?? (outDay - 5);
    final humid   = double.tryParse(_humidCtrl.text) ?? 55;
    
    final actV    = double.tryParse(_actualVentCtrl.text);
    final actVM3h = (actV != null && _actualVentUnit == 'm3min') ? actV * 60 : actV;

    final fanCnt  = int.tryParse(_fanCountCtrl.text) ?? 0;
    final fanCap  = double.tryParse(_fanCapCtrl.text) ?? 0;
    final fanEff  = double.tryParse(_fanEffCtrl.text) ?? 100;
    final duty    = double.tryParse(_dutyCtrl.text) ?? 100;

    if (count <= 0 || age <= 0 || length <= 0 || width <= 0 || height <= 0 || fanCnt <= 0 || fanCap <= 0) {
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('أكمل البيانات الأساسية أولاً'), backgroundColor: Colors.red));
      return;
    }

    final avgWKg = weight != null ? weight / 1000.0 : BreedGuide.of(_breed).bodyWeightAt(age) / 1000.0;

    final result = VentilationCalculator.analyze(
      birdCount: count, age: age, avgWeightKg: avgWKg,
      houseLength: length, houseWidth: width, houseHeight: height,
      insideTemp: inTemp, outsideTempDay: outDay, outsideTempNight: outNight, humidity: humid,
      currentVentM3h: actVM3h,
      fanCount: fanCnt, fanCapacityM3h: fanCap, fanEfficiency: fanEff, dutyPercent: duty,
      dailyFeedKg: double.tryParse(_feedCtrl.text),
      inletCount: int.tryParse(_inletCountCtrl.text),
      inletWidth: double.tryParse(_inletWCtrl.text),
      inletHeight: double.tryParse(_inletHCtrl.text),
      coolingPadLength: double.tryParse(_coolingLenCtrl.text),
      coolingPadHeight: double.tryParse(_coolingHgtCtrl.text),
      breed: _breed,
    );

    Navigator.push(ctx, MaterialPageRoute(builder: (_) => _VentAnalyticsPage(r: result)));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      const FormulaCard(
        formula: 'نظام تحليل واتخاذ قرار متكامل:\n1. تحليل التهوية الفعلية والمطلوبة\n2. محاكاة سرعة الهواء والفتحات\n3. توصيات التبريد التبخيري',
        explanation: 'أدخل البيانات بدقة للحصول على توجيهات صحيحة',
        accentColor: _ventColor,
      ),
      const SectionTitle(title: 'السلالة', color: _ventColor),
      _breedSelector(),
      const SizedBox(height: 12),

      const SectionTitle(title: 'بيانات الطيور', color: _ventColor),
      CalcInputField(controller: _countCtrl, label: 'عدد الطيور', icon: Icons.groups_rounded, isInteger: true),
      CalcInputField(controller: _ageCtrl, label: 'عمر الطائر', unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
      CalcInputField(controller: _weightCtrl, label: 'متوسط الوزن (اختياري)', unit: 'جرام', icon: Icons.monitor_weight_rounded),

      const SizedBox(height: 8),
      const SectionTitle(title: 'أبعاد العنبر', color: _ventColor),
      Row(children: [
        Expanded(child: CalcInputField(controller: _lengthCtrl, label: 'الطول', unit: 'م', icon: Icons.straighten_rounded)),
        const SizedBox(width: 10),
        Expanded(child: CalcInputField(controller: _widthCtrl, label: 'العرض', unit: 'م', icon: Icons.straighten_rounded)),
      ]),
      CalcInputField(controller: _heightCtrl, label: 'الارتفاع', unit: 'م', icon: Icons.height_rounded),

      const SizedBox(height: 8),
      const SectionTitle(title: 'البيانات البيئية', color: _ventColor),
      Row(children: [
        Expanded(child: CalcInputField(controller: _inTempCtrl, label: 'الحرارة الداخلية', unit: '°C', icon: Icons.thermostat_rounded)),
        const SizedBox(width: 10),
        Expanded(child: CalcInputField(controller: _outTempDayCtrl, label: 'خارجية (عظمى نهار)', unit: '°C', icon: Icons.wb_sunny_rounded)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: CalcInputField(controller: _outTempNightCtrl, label: 'خارجية (صغرى ليل)', unit: '°C', icon: Icons.nights_stay_rounded)),
        const SizedBox(width: 10),
        Expanded(child: CalcInputField(controller: _humidCtrl, label: 'الرطوبة النسبية', unit: '%', icon: Icons.water_outlined)),
      ]),

      const SizedBox(height: 8),
      const SectionTitle(title: 'بيانات التهوية الحالية (اختياري)', color: _ventColor),
      Row(children: [
        Expanded(child: CalcInputField(controller: _actualVentCtrl, label: 'كمية الهواء المُشغّلة', icon: Icons.air_rounded)),
        const SizedBox(width: 8),
        ToggleButtons(
          isSelected: [_actualVentUnit == 'm3h', _actualVentUnit == 'm3min'],
          onPressed: (i) => setState(() => _actualVentUnit = i == 0 ? 'm3h' : 'm3min'),
          borderRadius: BorderRadius.circular(8),
          selectedColor: Colors.white, fillColor: _ventColor, color: AppCalcColors.textSecond,
          constraints: const BoxConstraints(minWidth: 52, minHeight: 40),
          children: const [Text('م³/س', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), Text('م³/د', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))],
        ),
      ]),

      const SizedBox(height: 8),
      const SectionTitle(title: 'بيانات المراوح', color: _ventColor),
      CalcInputField(controller: _fanCountCtrl, label: 'العدد الكلي للمراوح', icon: Icons.wind_power_rounded, isInteger: true),
      CalcInputField(controller: _fanCapCtrl, label: 'قدرة المروحة الواحدة', unit: 'م³/ساعة', icon: Icons.speed_rounded),
      Row(children: [
        Expanded(child: CalcInputField(controller: _fanEffCtrl, label: 'كفاءة المروحة', unit: '%', hint: 'مثال: 90', icon: Icons.health_and_safety_rounded)),
        const SizedBox(width: 10),
        Expanded(child: CalcInputField(controller: _dutyCtrl, label: 'نسبة التشغيل', unit: '%', hint: 'مثال: 80', icon: Icons.timer_rounded)),
      ]),

      const SizedBox(height: 8),
      const SectionTitle(title: 'الفتحات', color: _ventColor),
      CalcInputField(controller: _inletCountCtrl, label: 'عدد الفتحات', icon: Icons.sensor_window_rounded, isInteger: true),
      Row(children: [
        Expanded(child: CalcInputField(controller: _inletWCtrl, label: 'عرض الفتحة', unit: 'م', icon: Icons.straighten_rounded)),
        const SizedBox(width: 8),
        Expanded(child: CalcInputField(controller: _inletHCtrl, label: 'ارتفاع الفتحة', unit: 'م', icon: Icons.height_rounded)),
      ]),

      const SizedBox(height: 8),
      const SectionTitle(title: 'خلايا التبريد (اختياري)', color: _ventColor),
      Row(children: [
        Expanded(child: CalcInputField(controller: _coolingLenCtrl, label: 'الطول الإجمالي', unit: 'م', icon: Icons.straighten_rounded)),
        const SizedBox(width: 8),
        Expanded(child: CalcInputField(controller: _coolingHgtCtrl, label: 'الارتفاع', unit: 'م', icon: Icons.height_rounded)),
      ]),

      const SizedBox(height: 8),
      const SectionTitle(title: 'ربط بالعلف (اختياري)', color: _ventColor),
      CalcInputField(controller: _feedCtrl, label: 'استهلاك العلف اليومي', unit: 'كجم', icon: Icons.restaurant_rounded),

      const SizedBox(height: 18),
      Builder(builder: (ctx) => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _openAnalytics(ctx),
          icon: const Icon(Icons.analytics_rounded, size: 20),
          label: const Text('تحليل التهوية الشامل 📈', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: _ventColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
      )),
      const SizedBox(height: 30),
    ]);
  }

  Widget _breedSelector() => SizedBox(height: 135, child: ListView.separated(
    scrollDirection: Axis.horizontal, itemCount: BreedType.values.length,
    separatorBuilder: (_, i2) => const SizedBox(width: 12),
    itemBuilder: (_, i) {
      final b = BreedType.values[i]; final sel = _breed == b;
      return GestureDetector(
        onTap: () => setState(() => _breed = b),
        child: AnimatedContainer(duration: const Duration(milliseconds: 200), width: 110, padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: sel ? _ventColor.withOpacity(0.15) : AppCalcColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: sel ? _ventColor : AppCalcColors.divider, width: sel ? 2 : 1),
            boxShadow: [BoxShadow(color: sel ? _ventColor.withOpacity(0.2) : Colors.black12, blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: sel ? Colors.white.withOpacity(0.05) : AppCalcColors.background, borderRadius: BorderRadius.circular(12)),
              child: Image.asset(b.imagePath, width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c, o, s) => const Icon(Icons.broken_image, size: 40, color: Colors.white24))),
            const SizedBox(height: 10),
            Text(b.displayName, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: sel ? FontWeight.bold : FontWeight.w600, color: sel ? _ventColor : AppCalcColors.textPrimary)),
          ]),
        ),
      );
    },
  ));
}

// ════════════════════════════════════════
// احتياجات التهوية
// ════════════════════════════════════════
class _CFMCalc extends StatefulWidget {
  const _CFMCalc();
  @override State<_CFMCalc> createState() => _CFMCalcState();
}

class _CFMCalcState extends State<_CFMCalc> {
  final _countCtrl    = TextEditingController();
  final _ageCtrl      = TextEditingController();
  final _weightCtrl   = TextEditingController();
  final _outTempCtrl  = TextEditingController();
  final _inHumCtrl    = TextEditingController();
  final _fanCapCtrl   = TextEditingController();
  final _lenCtrl      = TextEditingController();
  final _widCtrl      = TextEditingController();
  final _hgtCtrl      = TextEditingController();
  final _actualCtrl   = TextEditingController(); // تهوية فعلية م³/ساعة
  BreedType _breed    = BreedType.ross308;

  // نتائج
  double? _minM3h, _maxM3h;
  double? _idealTemp, _baseIdealTemp, _tempDiff;
  int?    _fansForMin, _fansForMax;
  double? _speedAtMin, _speedAtMax;
  double? _actualM3h;
  double? _heatW, _heatKcal;
  double? _effTempMin, _effTempMax, _effTempActual;
  String? _tempZoneLabel, _actualStatus, _ventModeRecommendation;
  Color?  _tempZoneColor, _actualColor;

  void _calc() {
    final count   = int.tryParse(_countCtrl.text) ?? 0;
    final age     = int.tryParse(_ageCtrl.text) ?? 0;
    final weightG = double.tryParse(_weightCtrl.text) ?? 0;
    final outTemp = double.tryParse(_outTempCtrl.text);
    final inHum   = double.tryParse(_inHumCtrl.text);
    final fanCap  = double.tryParse(_fanCapCtrl.text); // m³/h
    if (count <= 0 || age <= 0) return;

    // الوزن — من المستخدم أو من دليل السلالة
    final wKg    = weightG > 0 ? weightG / 1000.0 : BreedGuide.of(_breed).bodyWeightAt(age) / 1000.0;
    final totalW = count * wKg;

    // الحرارة المثالية من دليل السلالة
    double baseIdealT = BreedGuide.of(_breed).temperatureAt(age);
    double idealT = baseIdealT;

    // تعديل الحرارة بناءً على الرطوبة
    // كل 10% زيادة في الرطوبة الداخلية تخفض الحرارة المطلوبة درجة، وكل 10% نقص ترفعها درجة
    if (inHum != null && inHum > 0) {
      final idealHum = BreedGuide.of(_breed).humidityAt(age);
      final humDiff = inHum - idealHum;
      idealT = idealT - (humDiff / 10.0);
    }

    // منطقة الحرارة — نستخدم الحرارة الخارجية إذا كانت متاحة
    final refTemp = outTemp ?? idealT;
    String zone; String zoneLabel; Color zoneColor;
    if (refTemp < 18)      { zone = 'cold'; zoneLabel = 'بارد ❄️';     zoneColor = Colors.blue; }
    else if (refTemp < 24) { zone = 'cool'; zoneLabel = 'معتدل 🌤️';   zoneColor = Colors.teal; }
    else if (refTemp < 28) { zone = 'warm'; zoneLabel = 'دافئ ☀️';    zoneColor = Colors.orange; }
    else if (refTemp < 32) { zone = 'hot';  zoneLabel = 'حار 🌡️';     zoneColor = Colors.deepOrange; }
    else                   { zone = 'vhot'; zoneLabel = 'حار جداً 🔥'; zoneColor = Colors.red; }

    const minRates = {'cold': 1.5, 'cool': 2.5, 'warm': 4.0, 'hot': 6.0, 'vhot': 8.0};
    const maxRates = {'cold': 3.0, 'cool': 5.0, 'warm': 7.0, 'hot': 9.0, 'vhot': 12.0};
    final minM3h = totalW * (minRates[zone] ?? 4.0);
    final maxM3h = totalW * (maxRates[zone] ?? 8.0);

    // عدد المراوح المطلوبة
    int? fMin, fMax;
    if (fanCap != null && fanCap > 0) {
      fMin = (minM3h / fanCap).ceil();
      fMax = (maxM3h / fanCap).ceil();
    }

    // سرعة الهواء والحرارة المحسوسة
    final wid = double.tryParse(_widCtrl.text) ?? 0;
    final hgt = double.tryParse(_hgtCtrl.text) ?? 0;
    double? sMin, sMax, sAct;
    double? eMin, eMax;
    if (wid > 0 && hgt > 0) {
      sMin = minM3h / 3600.0 / (wid * hgt);
      sMax = maxM3h / 3600.0 / (wid * hgt);
      eMin = VentilationCalculator.getEffectiveTemp(refTemp, inHum ?? 50.0, sMin, age);
      eMax = VentilationCalculator.getEffectiveTemp(refTemp, inHum ?? 50.0, sMax, age);
    }

    // حساب كمية الحرارة المنتجة من الطيور
    final totalHeatW = count * VentilationCalculator.getBirdHeatProductionWatts(wKg);
    final totalHeatKcal = totalHeatW * 0.859845;

    // مقارنة الفعلي
    final actual = double.tryParse(_actualCtrl.text);
    String? actStatus; Color? actColor;
    if (actual != null && actual > 0) {
      if (actual < minM3h * 0.9)      { actStatus = '🔴 تهوية فعلية منخفضة — نقص ${(minM3h - actual).toStringAsFixed(0)} م³/س'; actColor = Colors.red; }
      else if (actual > maxM3h * 1.1) { actStatus = '🟠 تهوية فعلية زائدة — زيادة ${(actual - maxM3h).toStringAsFixed(0)} م³/س'; actColor = Colors.orange; }
      else                             { actStatus = '✅ التهوية الفعلية ضمن النطاق المثالي'; actColor = Colors.green; }
    }

    // توصية نظام التهوية
    String? ventModeRec;
    if (outTemp != null) {
      if (outTemp < idealT) {
        ventModeRec = '🌤️ بناءً على الحرارة، يجب تشغيل التهوية الدنيا.';
        if (actual != null && actual > 0) {
          final diff = actual - minM3h;
          if (diff.abs() <= minM3h * 0.1) {
            ventModeRec += '\nالتهوية الحالية مطابقة للتهوية الدنيا المطلوبة ✅';
          } else if (diff > 0) {
            ventModeRec += '\nالتهوية الحالية أعلى من الدنيا بـ ${diff.toStringAsFixed(0)} م³/س 🔺';
          } else {
            ventModeRec += '\nالتهوية الحالية أقل من الدنيا بـ ${diff.abs().toStringAsFixed(0)} م³/س 🔻';
          }
        }
      } else {
        ventModeRec = '🔥 بناءً على الحرارة، يجب تشغيل التهوية القصوى (التبريد).';
        if (actual != null && actual > 0) {
          final diff = actual - maxM3h;
          if (diff.abs() <= maxM3h * 0.1) {
            ventModeRec += '\nالتهوية الحالية مطابقة للقصوى المطلوبة ✅';
          } else if (diff > 0) {
            ventModeRec += '\nالتهوية الحالية أعلى من القصوى بـ ${diff.toStringAsFixed(0)} م³/س 🔺';
          } else {
            ventModeRec += '\nالتهوية الحالية أقل من القصوى بـ ${diff.abs().toStringAsFixed(0)} م³/س 🔻';
          }
        }
      }
    }

    setState(() {
      _minM3h       = minM3h;
      _maxM3h       = maxM3h;
      _idealTemp    = idealT;
      _baseIdealTemp = baseIdealT;
      _tempDiff     = outTemp != null ? outTemp - idealT : null;
      _fansForMin   = fMin;
      _fansForMax   = fMax;
      _tempZoneLabel = zoneLabel;
      _tempZoneColor = zoneColor;
      _speedAtMin   = sMin;
      _speedAtMax   = sMax;
      _effTempMin   = eMin;
      _effTempMax   = eMax;
      _actualM3h    = actual;
      _actualStatus  = actStatus;
      _actualColor   = actColor;
      _ventModeRecommendation = ventModeRec;
      _heatW        = totalHeatW;
      _heatKcal     = totalHeatKcal;
      if (actual != null && actual > 0 && wid > 0 && hgt > 0) {
        sAct = actual / 3600.0 / (wid * hgt);
        _effTempActual = VentilationCalculator.getEffectiveTemp(refTemp, inHum ?? 50.0, sAct!, age);
      } else {
        _effTempActual = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const FormulaCard(
      formula: 'الأدنى = الوزن الكلي × معامل الأدنى (حسب الحرارة)\nالأقصى = الوزن الكلي × معامل الأقصى (حسب الحرارة)\nسرعة الهواء = م³/ساعة ÷ 3600 ÷ (عرض × ارتفاع)',
      explanation: 'المصدر: Aviagen Guide 2023 | Ross Technical Bulletin | 1 CFM = 1.699 م³/ساعة',
      accentColor: _ventColor,
    ),
    const SectionTitle(title: 'السلالة', color: _ventColor),
    _breedSelectorWithImages(),
    const SizedBox(height: 12),
    const SectionTitle(title: 'بيانات الطيور', color: _ventColor),
    CalcInputField(controller: _countCtrl,   label: 'عدد الطيور',   icon: Icons.groups_rounded,         isInteger: true),
    CalcInputField(controller: _ageCtrl,     label: 'العمر',         unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
    CalcInputField(controller: _weightCtrl,  label: 'متوسط الوزن (اختياري)', unit: 'جرام', icon: Icons.monitor_weight_rounded),
    Row(children: [
      Expanded(child: CalcInputField(controller: _outTempCtrl, label: 'حرارة خارجية', unit: '°C',  icon: Icons.wb_sunny_rounded)),
      const SizedBox(width: 8),
      Expanded(child: CalcInputField(controller: _inHumCtrl,   label: 'رطوبة داخلية', unit: '%',   icon: Icons.water_drop_rounded)),
    ]),
    const SizedBox(height: 8),
    const SectionTitle(title: 'أبعاد العنبر (اختياري — لحساب سرعة الهواء)', color: _ventColor),
    Row(children: [
      Expanded(child: CalcInputField(controller: _lenCtrl, label: 'الطول', unit: 'م', icon: Icons.straighten_rounded)),
      const SizedBox(width: 8),
      Expanded(child: CalcInputField(controller: _widCtrl, label: 'العرض', unit: 'م', icon: Icons.straighten_rounded)),
      const SizedBox(width: 8),
      Expanded(child: CalcInputField(controller: _hgtCtrl, label: 'الارتفاع', unit: 'م', icon: Icons.height_rounded)),
    ]),
    const SizedBox(height: 8),
    const SectionTitle(title: 'التهوية الفعلية والمراوح (اختياري)', color: _ventColor),
    CalcInputField(controller: _actualCtrl, label: 'التهوية الفعلية الشغّالة', unit: 'م³/س', icon: Icons.air_rounded),
    CalcInputField(controller: _fanCapCtrl,  label: 'قدرة المروحة', unit: 'م³/س', icon: Icons.wind_power_rounded),
    const SizedBox(height: 4),
    const InfoCard(text: 'إذا تركت الوزن فارغاً سيُستخدم وزن السلالة القياسي للعمر المدخل', color: _ventColor),
    const SizedBox(height: 12),
    CalcButton(onPressed: _calc, color: _ventColor),
    if (_minM3h != null) ...[
      const SizedBox(height: 20),
      // بطاقة الحرارة والمنطقة
      if (_idealTemp != null) Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: (_tempZoneColor ?? _ventColor).withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: (_tempZoneColor ?? _ventColor).withOpacity(0.3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('🌡️ تحليل الحرارة', style: TextStyle(color: _tempZoneColor ?? _ventColor, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _infoTile('الحرارة المثالية', '${_idealTemp!.toStringAsFixed(1)} °C${_idealTemp != _baseIdealTemp ? ' (معدلة)' : ''}', Colors.teal)),
            const SizedBox(width: 8),
            Expanded(child: _infoTile('منطقة التهوية', _tempZoneLabel ?? '—', _tempZoneColor ?? _ventColor)),
          ]),
          if (_tempDiff != null) ...[const SizedBox(height: 8), _infoTile('فرق الحرارة (خارجي − مثالي)', '${_tempDiff! >= 0 ? '+' : ''}${_tempDiff!.toStringAsFixed(1)} °C', _tempDiff!.abs() <= 3 ? Colors.green : Colors.orange)],
          if (_ventModeRecommendation != null) ...[
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(10), width: double.infinity, decoration: BoxDecoration(color: (_tempZoneColor ?? _ventColor).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(_ventModeRecommendation!, style: TextStyle(fontSize: 13, color: _tempZoneColor ?? Colors.orange, height: 1.5, fontWeight: FontWeight.bold)))
          ],
        ]),
      ),
      // نتائج التهوية
      const SectionTitle(title: '📊 احتياجات التهوية (م³/ساعة)', color: _ventColor),
      _ventRow('🔵 الحد الأدنى', _minM3h!.toStringAsFixed(0), 'م³/س', Colors.blue),
      const SizedBox(height: 6),
      _ventRow('🔴 الحد الأقصى', _maxM3h!.toStringAsFixed(0), 'م³/س', Colors.red),
      // سرعة الهواء والحرارة المحسوسة
      if (_speedAtMin != null) ...[
        const SizedBox(height: 10),
        const SectionTitle(title: '💨 الحرارة المحسوسة وسرعة الهواء', color: _ventColor),
        InkWell(
          onTap: () => _showAirSpeedDetailsSheet(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(color: _ventColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: _ventColor.withOpacity(0.3))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('عرض تفاصيل الحرارة المحسوسة وسرعة الهواء', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _ventColor)),
                Icon(Icons.arrow_forward_ios_rounded, color: _ventColor, size: 16),
              ],
            ),
          ),
        ),
      ],
      // إنتاج الحرارة والطاقة
      if (_heatKcal != null) ...[
        const SizedBox(height: 10),
        const SectionTitle(title: '🔥 كمية الحرارة التي ينتجها القطيع', color: _ventColor),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.withOpacity(0.3))),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('إنتاج الطائر الواحد:', style: TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
                  Text('${(_heatW! / (int.tryParse(_countCtrl.text) ?? 1)).toStringAsFixed(1)} وات/طائر', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('الطاقة الحرارية الكلية:', style: TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
                  Text('${(_heatW! / 1000).toStringAsFixed(2)} kW (كيلوواط)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('إنتاج الحرارة في الساعة:', style: TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
                  Text('${_heatKcal!.toStringAsFixed(0)} كيلو كالوري/ساعة', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('إنتاج الحرارة في الدقيقة:', style: TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
                  Text('${(_heatKcal! / 60).toStringAsFixed(0)} كيلو كالوري/دقيقة', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                ],
              ),
            ]
          )
        ),
      ],
      // عدد المراوح
      if (_fansForMin != null) ...[
        const SizedBox(height: 10),
        const SectionTitle(title: '⚙️ عدد المراوح المطلوبة', color: _ventColor),
        _ventRow('للحد الأدنى',  '$_fansForMin', 'مروحة', Colors.blue),
        _ventRow('للحد الأقصى', '$_fansForMax', 'مروحة', Colors.red),
      ],
      // مقارنة الفعلي
      if (_actualStatus != null) ...[
        const SizedBox(height: 10),
        const SectionTitle(title: '📊 مقارنة التهوية الفعلية', color: _ventColor),
        _ventRow('الفعلية', _actualM3h!.toStringAsFixed(0), 'م³/س', _actualColor!),
        _ventRow('الأدنى المطلوب', _minM3h!.toStringAsFixed(0), 'م³/س', Colors.blue),
        _ventRow('الأقصى المطلوب', _maxM3h!.toStringAsFixed(0), 'م³/س', Colors.red),
        Container(margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: _actualColor!.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: _actualColor!.withOpacity(0.3))),
          child: Text(_actualStatus!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _actualColor))),
      ],
    ],
  ]);

  void _showAirSpeedDetailsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppCalcColors.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('تفاصيل سرعة الهواء والحرارة المحسوسة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _ventColor)),
            const SizedBox(height: 16),
            if (_speedAtMin != null && _effTempMin != null)
              _buildAirSpeedCard('عند التهوية الدنيا', _speedAtMin!, _effTempMin!, Colors.blue),
            if (_speedAtMax != null && _effTempMax != null)
              _buildAirSpeedCard('عند التهوية القصوى (النفقية)', _speedAtMax!, _effTempMax!, Colors.red),
            if (_effTempActual != null)
              _buildAirSpeedCard('عند التهوية الفعلية الشغّالة', _actualM3h! / 3600.0 / ((double.tryParse(_widCtrl.text) ?? 1) * (double.tryParse(_hgtCtrl.text) ?? 1)), _effTempActual!, Colors.green),
            if (_speedAtMin == null && _speedAtMax == null)
              const Text('قم بإدخال أبعاد العنبر (الطول والعرض والارتفاع) لحساب سرعة الهواء.', style: TextStyle(color: Colors.orange, fontSize: 14)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAirSpeedCard(String title, double speed, double effTemp, Color clr) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: clr.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: clr.withOpacity(0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: clr)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('سرعة الهواء:', style: const TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
              Text('${speed.toStringAsFixed(2)} م/ث', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: clr)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الحرارة المحسوسة للطائر:', style: const TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
              Text('${effTemp.toStringAsFixed(1)} °C', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: clr)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String lbl, String val, Color clr) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: clr.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(lbl, style: const TextStyle(fontSize: 10, color: AppCalcColors.textSecond)),
      const SizedBox(height: 4),
      Text(val, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: clr)),
    ]),
  );

  Widget _ventRow(String label, String value, String unit, Color clr) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: AppCalcColors.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppCalcColors.divider)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: clr.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.air_rounded, color: clr, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppCalcColors.textSecond))),
      RichText(text: TextSpan(children: [
        TextSpan(text: value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: clr)),
        TextSpan(text: '  $unit', style: TextStyle(fontSize: 12, color: clr.withOpacity(0.7))),
      ])),
    ]),
  );

  Widget _breedSelectorWithImages() => SizedBox(height: 135, child: ListView.separated(
    scrollDirection: Axis.horizontal, itemCount: BreedType.values.length,
    separatorBuilder: (_, i) => const SizedBox(width: 12),
    itemBuilder: (_, i) {
      final b = BreedType.values[i]; final sel = _breed == b;
      return GestureDetector(
        onTap: () => setState(() => _breed = b),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200), width: 110, padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: sel ? _ventColor.withOpacity(0.15) : AppCalcColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: sel ? _ventColor : AppCalcColors.divider, width: sel ? 2 : 1),
            boxShadow: [BoxShadow(color: sel ? _ventColor.withOpacity(0.2) : Colors.black12, blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: sel ? Colors.white.withOpacity(0.05) : AppCalcColors.background, borderRadius: BorderRadius.circular(12)),
              child: Image.asset(b.imagePath, width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c, o, s) => const Icon(Icons.set_meal_rounded, size: 40, color: Colors.white24))),
            const SizedBox(height: 10),
            Text(b.displayName, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.bold : FontWeight.w600, color: sel ? _ventColor : AppCalcColors.textPrimary)),
          ]),
        ),
      );
    },
  ));
}

// ════════════════════════════════════════
// التدفئة
// ════════════════════════════════════════
class _HeatingCalc extends StatefulWidget {
  const _HeatingCalc();
  @override State<_HeatingCalc> createState() => _HeatingCalcState();
}

class _HeatingCalcState extends State<_HeatingCalc> {
  final _lenCtrl   = TextEditingController();
  final _widCtrl   = TextEditingController();
  final _countCtrl = TextEditingController();
  double? _btu, _kw, _area, _density;

  void _calc() {
    final len   = double.tryParse(_lenCtrl.text) ?? 0;
    final wid   = double.tryParse(_widCtrl.text) ?? 0;
    final count = int.tryParse(_countCtrl.text) ?? 0;
    if (len <= 0 || wid <= 0) return;
    final areaM2    = len * wid;
    final areaSqFt  = areaM2 * 10.764;
    final btu       = VentilationCalculator.calcHeatingBTU(areaSqFt);
    setState(() {
      _area    = areaM2;
      _btu     = btu;
      _kw      = btu * 0.000293;
      _density = count > 0 ? count / areaM2 : null;
    });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const FormulaCard(
      formula: 'المساحة = طول × عرض (م²)\nالتدفئة = المساحة × 10.764 × 50 BTU/قدم²\nالكثافة = عدد الطيور ÷ مساحة التحضين',
      explanation: 'المصدر: MSU Poultry Housing Guide | 1 BTU/ساعة = 0.000293 كيلوواط',
      accentColor: _ventColor,
    ),
    const SectionTitle(title: 'أبعاد منطقة التحضين', color: _ventColor),
    Row(children: [
      Expanded(child: CalcInputField(controller: _lenCtrl, label: 'الطول', unit: 'م', icon: Icons.straighten_rounded)),
      const SizedBox(width: 10),
      Expanded(child: CalcInputField(controller: _widCtrl, label: 'العرض', unit: 'م', icon: Icons.straighten_rounded)),
    ]),
    CalcInputField(controller: _countCtrl, label: 'عدد الطيور في التحضين (اختياري)', icon: Icons.groups_rounded, isInteger: true),
    const InfoCard(text: 'أدخل أبعاد منطقة التحضين فقط — ليس العنبر كله. الكثافة المثالية في التحضين: 30–40 طائر/م²', color: _ventColor),
    const SizedBox(height: 12),
    CalcButton(onPressed: _calc, color: _ventColor),
    if (_btu != null) ...[
      const SizedBox(height: 20),
      if (_area != null) _hRow(Icons.square_foot_rounded, Colors.teal, 'مساحة التحضين', '${_area!.toStringAsFixed(1)} م²', '${(_area! * 10.764).toStringAsFixed(0)} قدم²'),
      _hRow(Icons.local_fire_department_rounded, Colors.orange, 'القدرة الحرارية المطلوبة', '${_btu!.toStringAsFixed(0)} BTU/ساعة', ''),
      _hRow(Icons.bolt_rounded, _ventColor, 'بالكيلوواط', '${_kw!.toStringAsFixed(2)} كيلوواط', ''),
      if (_density != null) ...[
        const SizedBox(height: 6),
        _densityCard(_density!),
      ],
    ],
  ]);

  Widget _hRow(IconData icon, Color clr, String lbl, String val, String sub) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: AppCalcColors.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppCalcColors.divider)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: clr.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: clr, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(lbl, style: const TextStyle(fontSize: 11, color: AppCalcColors.textSecond)),
        if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 10, color: AppCalcColors.textSecond)),
      ])),
      Text(val, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: clr)),
    ]),
  );

  Widget _densityCard(double d) {
    final ok = d >= 25 && d <= 45;
    final clr = ok ? Colors.green : Colors.orange;
    final msg = ok ? '✅ كثافة مثالية لفترة التحضين' : d < 25 ? '⚠️ كثافة منخفضة — قد يؤثر على التدفئة' : '⚠️ كثافة مرتفعة — راقب درجة الحرارة';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: clr.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: clr.withOpacity(0.3))),
      child: Row(children: [
        Icon(Icons.groups_rounded, color: clr, size: 20), const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('الكثافة في التحضين: ${d.toStringAsFixed(1)} طائر/م²', style: TextStyle(color: clr, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(msg, style: TextStyle(color: clr.withOpacity(0.8), fontSize: 11)),
        ])),
      ]),
    );
  }
}

