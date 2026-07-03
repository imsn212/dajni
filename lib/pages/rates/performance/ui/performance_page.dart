// performance_page.dart — صفحة حاسبات الأداء

import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/performance/services/performance_calculator.dart';

class PerformancePage extends StatelessWidget {
  const PerformancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    return DefaultTabController(
      length: 4,
      initialIndex: initialIndex,
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('مؤشرات الأداء', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFF1565C0),
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: Color(0xFF1565C0),
            indicatorWeight: 2.5,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'FCR'),
              Tab(text: 'EPEF'),
              Tab(text: 'ADG'),
              Tab(text: 'النفوق'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _FCRCalc(),
            _EPEFCalc(),
            _ADGCalc(),
            _MortalityCalc(),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════
// FCR
// ════════════════════════════════════════
class _FCRCalc extends StatefulWidget {
  const _FCRCalc();
  @override State<_FCRCalc> createState() => _FCRCalcState();
}

class _FCRCalcState extends State<_FCRCalc> {
  final _feedCtrl   = TextEditingController();
  final _weightCtrl = TextEditingController();
  double? _result;

  void _calc() {
    final feed   = double.tryParse(_feedCtrl.text)   ?? 0;
    final weight = double.tryParse(_weightCtrl.text) ?? 0;
    setState(() => _result = (feed > 0 && weight > 0) ? PerformanceCalculator.calcFCR(feed, weight) : null);
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF1565C0);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'FCR = إجمالي العلف ÷ إجمالي الوزن المكتسب',
          explanation: 'المعيار 2023: ممتاز <1.55 — جيد جداً <1.65 — جيد <1.80',
          accentColor: color,
        ),
        const SectionTitle(title: 'بيانات الدورة', color: color),
        CalcInputField(controller: _feedCtrl,   label: 'إجمالي العلف', unit: 'كجم', icon: Icons.restaurant_rounded),
        CalcInputField(controller: _weightCtrl, label: 'إجمالي الوزن المكتسب', unit: 'كجم', icon: Icons.monitor_weight_rounded),
        const SizedBox(height: 4),
        CalcButton(onPressed: _calc, color: color),
        if (_result != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: _result!.toStringAsFixed(2),
            unit: 'كجم علف / كجم لحم',
            rating: PerformanceCalculator.getFCRRating(_result!),
            accentColor: color,
          ),
          const InfoCard(
            text: 'FCR المصحح يُستخدم لمقارنة دورات بأوزان مختلفة عن الوزن المرجعي (2.5 كجم).',
            color: color,
          ),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// EPEF
// ════════════════════════════════════════
class _EPEFCalc extends StatefulWidget {
  const _EPEFCalc();
  @override State<_EPEFCalc> createState() => _EPEFCalcState();
}

class _EPEFCalcState extends State<_EPEFCalc> {
  final _weightCtrl   = TextEditingController();
  final _survCtrl     = TextEditingController();
  final _ageCtrl      = TextEditingController();
  final _fcrCtrl      = TextEditingController();
  double? _result;

  void _calc() {
    final w = double.tryParse(_weightCtrl.text) ?? 0;
    final s = double.tryParse(_survCtrl.text)   ?? 0;
    final a = int.tryParse(_ageCtrl.text)       ?? 0;
    final f = double.tryParse(_fcrCtrl.text)    ?? 0;
    setState(() => _result = (w > 0 && s > 0 && a > 0 && f > 0)
        ? PerformanceCalculator.calcEPEF(w, s, a, f) : null);
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF1565C0);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'EPEF = (وزن × بقاء%) ÷ (FCR × العمر) × 100',
          explanation: 'ممتاز جداً ≥450 — ممتاز ≥400 — جيد جداً ≥350',
          accentColor: color,
        ),
        const SectionTitle(title: 'بيانات الدورة', color: color),
        CalcInputField(controller: _weightCtrl, label: 'متوسط الوزن',    unit: 'كجم',   icon: Icons.monitor_weight_rounded),
        CalcInputField(controller: _survCtrl,   label: 'نسبة البقاء',    unit: '%',     icon: Icons.favorite_rounded),
        CalcInputField(controller: _ageCtrl,    label: 'عمر الذبح',      unit: 'يوم',   icon: Icons.calendar_today_rounded, isInteger: true),
        CalcInputField(controller: _fcrCtrl,    label: 'FCR',             unit: '',      icon: Icons.trending_down_rounded),
        CalcButton(onPressed: _calc, color: color),
        if (_result != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: _result!.toStringAsFixed(1),
            unit: 'نقطة',
            rating: PerformanceCalculator.getEPEFRating(_result!),
            accentColor: color,
          ),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// ADG
// ════════════════════════════════════════
class _ADGCalc extends StatefulWidget {
  const _ADGCalc();
  @override State<_ADGCalc> createState() => _ADGCalcState();
}

class _ADGCalcState extends State<_ADGCalc> {
  final _finalWCtrl = TextEditingController();
  final _chickWCtrl = TextEditingController(text: '42');
  final _ageCtrl    = TextEditingController();
  double? _result;
  int _age = 0;

  void _calc() {
    final fw  = double.tryParse(_finalWCtrl.text) ?? 0;
    final cw  = double.tryParse(_chickWCtrl.text) ?? 42;
    final age = int.tryParse(_ageCtrl.text)        ?? 0;
    setState(() {
      _age = age;
      _result = (fw > 0 && age > 0)
          ? PerformanceCalculator.calcADG(fw, cw, age) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF1565C0);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'ADG = (الوزن النهائي − وزن الكتكوت) ÷ عدد الأيام',
          explanation: 'الوحدة: جرام/يوم — المرجع Ross 308: 55-60 جرام/يوم',
          accentColor: color,
        ),
        const SectionTitle(title: 'بيانات الطائر', color: color),
        CalcInputField(controller: _finalWCtrl, label: 'الوزن النهائي',   unit: 'جرام', icon: Icons.monitor_weight_rounded),
        CalcInputField(controller: _chickWCtrl, label: 'وزن الكتكوت',    unit: 'جرام', icon: Icons.egg_alt_rounded),
        CalcInputField(controller: _ageCtrl,    label: 'عمر الطائر',      unit: 'يوم',  icon: Icons.calendar_today_rounded, isInteger: true),
        CalcButton(onPressed: _calc, color: color),
        if (_result != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: _result!.toStringAsFixed(1),
            unit: 'جرام/يوم',
            rating: PerformanceCalculator.getADGRating(_result!, _age),
            accentColor: color,
          ),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// Mortality
// ════════════════════════════════════════
class _MortalityCalc extends StatefulWidget {
  const _MortalityCalc();
  @override State<_MortalityCalc> createState() => _MortalityCalcState();
}

class _MortalityCalcState extends State<_MortalityCalc> {
  final _deadsCtrl = TextEditingController();
  final _initCtrl  = TextEditingController();
  double? _mortality;
  double? _survival;

  void _calc() {
    final d = int.tryParse(_deadsCtrl.text) ?? 0;
    final i = int.tryParse(_initCtrl.text)  ?? 0;
    if (i > 0) {
      final m = PerformanceCalculator.calcMortalityRate(d, i);
      setState(() {
        _mortality = m;
        _survival  = PerformanceCalculator.calcSurvivalRate(m);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF1565C0);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'نسبة النفوق = (عدد النافق ÷ العدد الكلي) × 100',
          explanation: 'ممتاز ≤2% — جيد ≤3.5% — مقبول ≤5% — مرتفع >7%',
          accentColor: color,
        ),
        const SectionTitle(title: 'بيانات القطيع', color: color),
        CalcInputField(controller: _initCtrl,  label: 'العدد الكلي في بداية الدورة', icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _deadsCtrl, label: 'عدد النافق الكلي',             icon: Icons.remove_circle_outline, isInteger: true),
        CalcButton(onPressed: _calc, color: color),
        if (_mortality != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'نسبة النفوق', value: '${_mortality!.toStringAsFixed(2)}%', rating: PerformanceCalculator.getMortalityRating(_mortality!), icon: Icons.trending_down_rounded, color: _mortality! > 5 ? AppCalcColors.poor : color),
          ResultRow(label: 'نسبة البقاء', value: '${_survival!.toStringAsFixed(2)}%', icon: Icons.favorite_rounded, color: color),
        ],
      ],
    );
  }
}
