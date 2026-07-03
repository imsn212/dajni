// egg_production_page.dart — صفحة حاسبات إنتاج البيض

import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/egg_production/services/egg_production_calculator.dart';

class EggProductionPage extends StatelessWidget {
  const EggProductionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    return DefaultTabController(
      length: 3,
      initialIndex: initialIndex,
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('إنتاج البيض', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFF827717),
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: Color(0xFF827717),
            indicatorWeight: 2.5,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'نسبة الإنتاج'),
              Tab(text: 'كتلة البيض و FCR'),
              Tab(text: 'برنامج الإضاءة'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_HDEPCalc(), _EggMassFCRCalc(), _LayerLightingTable()],
        ),
      ),
    );
  }
}

const _eggColor = Color(0xFF827717);

// ════════════════════════════════════════
// نسبة الإنتاج HDEP
// ════════════════════════════════════════
class _HDEPCalc extends StatefulWidget {
  const _HDEPCalc();
  @override State<_HDEPCalc> createState() => _HDEPCalcState();
}

class _HDEPCalcState extends State<_HDEPCalc> {
  final _eggsCtrl  = TextEditingController();
  final _hensCtrl  = TextEditingController();
  final _daysCtrl  = TextEditingController();
  double? _daily;
  double? _cumulative;
  double? _perHenYear;

  void _calc() {
    final eggs = int.tryParse(_eggsCtrl.text) ?? 0;
    final hens = int.tryParse(_hensCtrl.text) ?? 0;
    final days = int.tryParse(_daysCtrl.text) ?? 0;
    if (hens > 0 && eggs > 0) {
      final d = EggProductionCalculator.calcHenDayProduction(eggs, hens);
      setState(() {
        _daily       = d;
        _cumulative  = days > 1 ? EggProductionCalculator.calcCumulativeHenDayProduction(totalEggs: eggs, initialHens: hens, days: days) : null;
        _perHenYear  = EggProductionCalculator.calcEggsPerHenPerYear(d);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'HDEP = (عدد البيض ÷ عدد الدجاج الحي) × 100\nبيض/دجاجة/سنة = HDEP% × 365 ÷ 100',
          explanation: 'Hen-Day Egg Production — ممتاز ≥90% — جيد جداً ≥85%',
          accentColor: _eggColor,
        ),
        CalcInputField(controller: _eggsCtrl, label: 'عدد البيض المنتج', icon: Icons.egg_rounded, isInteger: true),
        CalcInputField(controller: _hensCtrl, label: 'عدد الدجاج الحي',  icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _daysCtrl, label: 'عدد الأيام (للتراكمي)', unit: 'يوم', icon: Icons.calendar_today_rounded, isInteger: true),
        CalcButton(onPressed: _calc, color: _eggColor),
        if (_daily != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: '${_daily!.toStringAsFixed(1)}%',
            unit: 'HDEP',
            rating: EggProductionCalculator.getHDEPRating(_daily!),
            accentColor: _eggColor,
          ),
          const SizedBox(height: 12),
          ResultRow(label: 'توقع إنتاج سنوي', value: '${_perHenYear!.toStringAsFixed(0)} بيضة/دجاجة', icon: Icons.calendar_month_rounded, color: _eggColor),
          if (_cumulative != null)
            ResultRow(label: 'HDEP التراكمي',  value: '${_cumulative!.toStringAsFixed(1)}%', icon: Icons.timeline_rounded, color: _eggColor),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// كتلة البيض و FCR البيض
// ════════════════════════════════════════
class _EggMassFCRCalc extends StatefulWidget {
  const _EggMassFCRCalc();
  @override State<_EggMassFCRCalc> createState() => _EggMassFCRCalcState();
}

class _EggMassFCRCalcState extends State<_EggMassFCRCalc> {
  final _hdepCtrl    = TextEditingController();
  final _eggWtCtrl   = TextEditingController(text: '60');
  final _feedKgCtrl  = TextEditingController();
  final _eggsKgCtrl  = TextEditingController();
  final _eggWt2Ctrl  = TextEditingController();
  final _eggCntCtrl  = TextEditingController();
  double? _mass;
  double? _fcr;
  String? _classification;

  void _calc() {
    final hdep   = double.tryParse(_hdepCtrl.text)   ?? 0;
    final ewt    = double.tryParse(_eggWtCtrl.text)  ?? 60;
    final feedKg = double.tryParse(_feedKgCtrl.text) ?? 0;
    final eggsKg = double.tryParse(_eggsKgCtrl.text) ?? 0;
    final ew2    = double.tryParse(_eggWt2Ctrl.text) ?? 0;
    final cnt    = int.tryParse(_eggCntCtrl.text)    ?? 0;
    setState(() {
      _mass = hdep > 0 ? EggProductionCalculator.calcEggMass(hdep, ewt) : null;
      _fcr  = (feedKg > 0 && eggsKg > 0) ? EggProductionCalculator.calcEggFCR(feedKg, eggsKg) : null;
      _classification = (ew2 > 0 && cnt == 0) ? EggProductionCalculator.classifyEggByWeight(ew2) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'كتلة البيض = HDEP% × وزن البيضة (جرام) ÷ 100\nFCR بيض = كجم علف ÷ كجم بيض',
          accentColor: _eggColor,
        ),
        const SectionTitle(title: 'كتلة البيض', color: _eggColor),
        CalcInputField(controller: _hdepCtrl,   label: 'HDEP%', unit: '%', icon: Icons.percent_rounded),
        CalcInputField(controller: _eggWtCtrl,  label: 'متوسط وزن البيضة', unit: 'جرام', icon: Icons.egg_rounded),
        const SectionTitle(title: 'FCR البيض', color: _eggColor),
        CalcInputField(controller: _feedKgCtrl, label: 'كجم علف مستهلك', unit: 'كجم', icon: Icons.restaurant_rounded),
        CalcInputField(controller: _eggsKgCtrl, label: 'كجم بيض منتج',   unit: 'كجم', icon: Icons.egg_rounded),
        const SectionTitle(title: 'تصنيف البيضة', color: _eggColor),
        CalcInputField(controller: _eggWt2Ctrl, label: 'وزن البيضة',     unit: 'جرام', icon: Icons.monitor_weight_rounded),
        CalcButton(onPressed: _calc, color: _eggColor),
        if (_mass != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'كتلة البيض اليومية', value: '${_mass!.toStringAsFixed(1)} جرام/دجاجة', icon: Icons.category_rounded, color: _eggColor),
        ],
        if (_fcr != null)
          ResultRow(label: 'FCR البيض', value: '${_fcr!.toStringAsFixed(2)} كجم علف/كجم بيض', icon: Icons.swap_vert_rounded,
              rating: EggProductionCalculator.getEggFCRRating(_fcr!), color: _eggColor),
        if (_classification != null)
          ResultRow(label: 'تصنيف البيضة (EU)', value: _classification!, icon: Icons.grade_rounded, color: _eggColor),
      ],
    );
  }
}

// ════════════════════════════════════════
// برنامج إضاءة البياض
// ════════════════════════════════════════
class _LayerLightingTable extends StatelessWidget {
  const _LayerLightingTable();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'برنامج إضاءة البياض — 4 مراحل',
          explanation: 'المصدر: Hy-Line Layer Management Guide + ISA Brown Manual',
          accentColor: _eggColor,
        ),
        ...EggProductionCalculator.layerLightingSchedule.map((item) {
          final isProduction = (item['phase'] as String).contains('إنتاج');
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isProduction ? _eggColor.withOpacity(0.07) : AppCalcColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isProduction ? _eggColor.withOpacity(0.4) : AppCalcColors.divider,
                width: isProduction ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(color: _eggColor.withOpacity(0.1), shape: BoxShape.circle),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${item['hours']}', style: TextStyle(color: _eggColor, fontWeight: FontWeight.bold, fontSize: 18)),
                      Text('ساعة', style: TextStyle(color: _eggColor.withOpacity(0.7), fontSize: 10)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['phase'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('${item['lux']} لوكس', style: TextStyle(color: _eggColor, fontWeight: FontWeight.w600, fontSize: 12)),
                      Text(item['note'] as String, style: const TextStyle(color: AppCalcColors.textSecond, fontSize: 11)),
                    ],
                  ),
                ),
                if (isProduction) Icon(Icons.lock_rounded, color: _eggColor.withOpacity(0.5), size: 18),
              ],
            ),
          );
        }),
        const InfoCard(
          text: '⚠️ قاعدة ذهبية: لا تُنقص ساعات الإضاءة أبداً عن الدجاج الناضج. أي تقليل سيسبب انخفاضاً حاداً في الإنتاج.',
          color: _eggColor,
          icon: Icons.warning_amber_rounded,
        ),
      ],
    );
  }
}
