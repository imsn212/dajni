// equipment_page.dart — صفحة حاسبات المعدات

import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/equipment/services/equipment_calculator.dart';

class EquipmentPage extends StatelessWidget {
  const EquipmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    return DefaultTabController(
      length: 4,
      initialIndex: initialIndex,
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('المعدات والتجهيزات', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFF6A1B9A),
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: Color(0xFF6A1B9A),
            indicatorWeight: 2.5,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'الكثافة'),
              Tab(text: 'علافات ومساقي'),
              Tab(text: 'التبريد'),
              Tab(text: 'الإضاءة والفرشة'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DensityCalc(),
            _FeedersCalc(),
            _CoolingCalc(),
            _LightLitterCalc(),
          ],
        ),
      ),
    );
  }
}

const _eqColor = Color(0xFF6A1B9A);

// ════════════════════════════════════════
// كثافة التسكين
// ════════════════════════════════════════
class _DensityCalc extends StatefulWidget {
  const _DensityCalc();
  @override State<_DensityCalc> createState() => _DensityCalcState();
}

class _DensityCalcState extends State<_DensityCalc> {
  final _countCtrl  = TextEditingController();
  final _areaCtrl   = TextEditingController();
  final _weightCtrl = TextEditingController();
  bool _wellVentilated = true;
  double? _birdsM2;
  double? _kgM2;
  double? _idealDensity;

  void _calc() {
    final count  = int.tryParse(_countCtrl.text)    ?? 0;
    final area   = double.tryParse(_areaCtrl.text)  ?? 0;
    final weight = double.tryParse(_weightCtrl.text) ?? 0;
    if (count > 0 && area > 0) {
      setState(() {
        _birdsM2      = EquipmentCalculator.calcDensityByBirds(count, area);
        _kgM2         = weight > 0 ? EquipmentCalculator.calcDensityByWeight(count, weight, area) : null;
        _idealDensity = weight > 0 ? EquipmentCalculator.getIdealDensityKgPerM2(targetWeightKg: weight, isWellVentilated: _wellVentilated) : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'كثافة الطيور = عدد ÷ مساحة (م²)\nكثافة الوزن = عدد × وزن ÷ مساحة (كجم/م²)',
          explanation: 'الحد الأقصى: 33–42 كجم/م² حسب EU Directive 2007/43/EC',
          accentColor: _eqColor,
        ),
        CalcInputField(controller: _countCtrl,  label: 'عدد الطيور',      icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _areaCtrl,   label: 'مساحة العنبر',    unit: 'م²', icon: Icons.square_foot_rounded),
        CalcInputField(controller: _weightCtrl, label: 'الوزن المتوقع',   unit: 'كجم', icon: Icons.monitor_weight_rounded),
        Row(
          children: [
            const Text('تهوية جيدة؟', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const Spacer(),
            Switch(value: _wellVentilated, activeColor: _eqColor, onChanged: (v) => setState(() => _wellVentilated = v)),
          ],
        ),
        const SizedBox(height: 8),
        CalcButton(onPressed: _calc, color: _eqColor),
        if (_birdsM2 != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'كثافة الطيور', value: '${_birdsM2!.toStringAsFixed(1)} طائر/م²',
              rating: EquipmentCalculator.getBirdDensityRating(_birdsM2!), icon: Icons.groups_rounded, color: _eqColor),
          if (_kgM2 != null) ...[
            ResultRow(label: 'كثافة الوزن', value: '${_kgM2!.toStringAsFixed(1)} كجم/م²',
                rating: EquipmentCalculator.getDensityRating(_kgM2!), icon: Icons.monitor_weight_rounded, color: _eqColor),
            ResultRow(label: 'الحد الأقصى الموصى', value: '${_idealDensity!.toStringAsFixed(0)} كجم/م²',
                icon: Icons.check_circle_outline_rounded, color: Colors.green),
          ],
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// علافات ومساقي
// ════════════════════════════════════════
class _FeedersCalc extends StatefulWidget {
  const _FeedersCalc();
  @override State<_FeedersCalc> createState() => _FeedersCalcState();
}

class _FeedersCalcState extends State<_FeedersCalc> {
  final _countCtrl = TextEditingController();
  final _ageCtrl   = TextEditingController();
  int? _panFeeders;
  int? _nipples;
  int? _bellDrinkers;

  void _calc() {
    final count = int.tryParse(_countCtrl.text) ?? 0;
    final age   = int.tryParse(_ageCtrl.text)   ?? 0;
    if (count > 0) {
      setState(() {
        _panFeeders   = EquipmentCalculator.calcPanFeedersCount(count, age);
        _nipples      = EquipmentCalculator.calcNippleDrinkers(count);
        _bellDrinkers = EquipmentCalculator.calcBellDrinkers(count);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'العلافات: عدد ÷ طيور/علافة حسب العمر\nنبل: عدد ÷ 8-12 طائر/نبل\nجرس: عدد ÷ 80-100 طائر/جرس',
          accentColor: _eqColor,
        ),
        CalcInputField(controller: _countCtrl, label: 'عدد الطيور', icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _ageCtrl,   label: 'العمر',       unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
        CalcButton(onPressed: _calc, color: _eqColor),
        if (_panFeeders != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'علافات Pan (12 بوصة)', value: '$_panFeeders علافة', icon: Icons.countertops_rounded, color: _eqColor),
          ResultRow(label: 'مساقي نبل (Nipple)',   value: '$_nipples نبل',       icon: Icons.water_drop_rounded,  color: _eqColor),
          ResultRow(label: 'مساقي جرس (Bell)',      value: '$_bellDrinkers جرس',  icon: Icons.opacity_rounded,     color: _eqColor),
        ],
        const InfoCard(text: '8-12 طائر لكل نبل للتسمين. تأكد من ضبط ضغط النبل حسب عمر الطائر. المساقي الجرس تحتاج تنظيف يومي.'),
      ],
    );
  }
}

// ════════════════════════════════════════
// التبريد
// ════════════════════════════════════════
class _CoolingCalc extends StatefulWidget {
  const _CoolingCalc();
  @override State<_CoolingCalc> createState() => _CoolingCalcState();
}

class _CoolingCalcState extends State<_CoolingCalc> {
  final _cfmCtrl  = TextEditingController();
  int _thickness  = 6;
  double? _area;

  void _calc() {
    final cfm = double.tryParse(_cfmCtrl.text) ?? 0;
    if (cfm > 0) setState(() => _area = EquipmentCalculator.calcCoolingPadArea(cfm, _thickness));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'مساحة الباد = CFM الكلي ÷ سرعة الوجه\nباد 6 بوصة: 250 FPM | باد 4 بوصة: 150 FPM',
          explanation: 'المصدر: MWPS-32 Mechanical Ventilation for Poultry',
          accentColor: _eqColor,
        ),
        CalcInputField(controller: _cfmCtrl, label: 'إجمالي CFM في العنبر', unit: 'CFM', icon: Icons.air_rounded),
        const SizedBox(height: 8),
        const Text('سماكة الباد:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 6),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 4, label: Text('4 بوصة')),
            ButtonSegment(value: 6, label: Text('6 بوصة')),
          ],
          selected: {_thickness},
          onSelectionChanged: (s) => setState(() => _thickness = s.first),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((s) =>
                s.contains(WidgetState.selected) ? _eqColor : null),
            foregroundColor: WidgetStateProperty.resolveWith((s) =>
                s.contains(WidgetState.selected) ? Colors.white : _eqColor),
          ),
        ),
        const SizedBox(height: 16),
        CalcButton(onPressed: _calc, color: _eqColor),
        if (_area != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: _area!.toStringAsFixed(1),
            unit: 'قدم² من الباد',
            note: '≈ ${(_area! * 0.0929).toStringAsFixed(2)} م²',
            accentColor: _eqColor,
          ),
        ],
        const InfoCard(
          text: 'الباد 6 بوصة أكفأ — يسمح بسرعة هواء أعلى (250 FPM) وكفاءة تبريد بتبخير أعلى. توزّع الباد على الجهة المقابلة للمراوح.',
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// الإضاءة والفرشة
// ════════════════════════════════════════
class _LightLitterCalc extends StatefulWidget {
  const _LightLitterCalc();
  @override State<_LightLitterCalc> createState() => _LightLitterCalcState();
}

class _LightLitterCalcState extends State<_LightLitterCalc> {
  final _areaCtrl    = TextEditingController();
  final _heightCtrl  = TextEditingController();
  final _lumensCtrl  = TextEditingController(text: '800');
  final _depthCtrl   = TextEditingController(text: '8');
  int? _bulbs;
  double? _spacing;
  double? _litterTon;

  void _calc() {
    final area   = double.tryParse(_areaCtrl.text)   ?? 0;
    final height = double.tryParse(_heightCtrl.text) ?? 0;
    final lumens = double.tryParse(_lumensCtrl.text) ?? 800;
    final depth  = double.tryParse(_depthCtrl.text)  ?? 8;
    if (area > 0) {
      setState(() {
        _bulbs    = EquipmentCalculator.calcBulbsByLux(area, 10, lumens); // 10 لوكس للنمو
        _spacing  = height > 0 ? EquipmentCalculator.calcBulbSpacing(height) : null;
        _litterTon = EquipmentCalculator.calcLitterAmount(area, depthCm: depth);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'عدد اللمبات = (مساحة × لوكس) ÷ لومن\nمسافة بين اللمبات = 1.5 × الارتفاع\nفرشة = مساحة × عمق × كثافة',
          accentColor: _eqColor,
        ),
        CalcInputField(controller: _areaCtrl,   label: 'مساحة العنبر',     unit: 'م²',    icon: Icons.square_foot_rounded),
        CalcInputField(controller: _heightCtrl, label: 'ارتفاع اللمبة',    unit: 'م',     icon: Icons.height_rounded),
        CalcInputField(controller: _lumensCtrl, label: 'لومن اللمبة',      unit: 'لومن',  icon: Icons.lightbulb_rounded),
        CalcInputField(controller: _depthCtrl,  label: 'عمق الفرشة المطلوب', unit: 'سم',  icon: Icons.layers_rounded),
        CalcButton(onPressed: _calc, color: _eqColor),
        if (_bulbs != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'عدد اللمبات (10 لوكس)',  value: '$_bulbs لمبة',               icon: Icons.lightbulb_rounded, color: _eqColor),
          if (_spacing != null)
            ResultRow(label: 'المسافة بين اللمبات',  value: '${_spacing!.toStringAsFixed(1)} م', icon: Icons.straighten_rounded, color: _eqColor),
          ResultRow(label: 'كمية الفرشة المطلوبة',   value: '${_litterTon!.toStringAsFixed(2)} طن', icon: Icons.layers_rounded, color: _eqColor),
        ],
        const InfoCard(text: 'أول 7 أيام: 30-50 لوكس. بعد ذلك: 5-10 لوكس. استخدم LED للتوفير في الكهرباء وسهولة التحكم في اللوكس.'),
      ],
    );
  }
}
