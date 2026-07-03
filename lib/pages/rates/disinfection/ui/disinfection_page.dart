// disinfection_page.dart — صفحة حاسبات التطهير والتعقيم

import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/disinfection/services/disinfection_calculator.dart';

class DisinfectionPage extends StatelessWidget {
  const DisinfectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    return DefaultTabController(
      length: 4,
      initialIndex: initialIndex,
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('التطهير والبيوسيكيوريتي', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFFC62828),
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: Color(0xFFC62828),
            indicatorWeight: 2.5,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'الغسيل'),
              Tab(text: 'المطهرات'),
              Tab(text: 'الكلور'),
              Tab(text: 'فترة الراحة'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _WashCalc(),
            _DisinfectantCalc(),
            _ChlorineCalc(),
            _DowntimeCalc(),
          ],
        ),
      ),
    );
  }
}

const _disColor = Color(0xFFC62828);

// ════════════════════════════════════════
// مياه الغسيل
// ════════════════════════════════════════
class _WashCalc extends StatefulWidget {
  const _WashCalc();
  @override State<_WashCalc> createState() => _WashCalcState();
}

class _WashCalcState extends State<_WashCalc> {
  final _areaCtrl = TextEditingController();
  double? _water;

  void _calc() {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    if (area > 0) setState(() => _water = DisinfectionCalculator.calcWashingWater(area));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'مياه الغسيل = مساحة العنبر × 20 لتر/م²',
          explanation: 'المصدر: FAO Poultry Biosecurity Guidelines | نطاق: 15-25 لتر/م²',
          accentColor: _disColor,
        ),
        CalcInputField(controller: _areaCtrl, label: 'مساحة العنبر الكلية', unit: 'م²', icon: Icons.square_foot_rounded),
        CalcButton(onPressed: _calc, color: _disColor),
        if (_water != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: _water!.toStringAsFixed(0),
            unit: 'لتر ماء',
            note: '≈ ${(_water! / 1000).toStringAsFixed(1)} متر مكعب',
            accentColor: _disColor,
          ),
        ],
        const InfoCard(
          text: 'تأكد من إزالة الفرشة والغبار أولاً بالجفاف (كنس وكشط) قبل الغسيل. ابدأ من الأعلى للأسفل. اتركه يجف كاملاً قبل التطهير.',
          color: _disColor,
          icon: Icons.warning_amber_rounded,
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// المطهرات
// ════════════════════════════════════════
class _DisinfectantCalc extends StatefulWidget {
  const _DisinfectantCalc();
  @override State<_DisinfectantCalc> createState() => _DisinfectantCalcState();
}

class _DisinfectantCalcState extends State<_DisinfectantCalc> {
  final _areaCtrl  = TextEditingController();
  final _concCtrl  = TextEditingController(text: '2.5');
  double? _totalSol;
  double? _pureDis;
  double? _water;

  void _calc() {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final conc = double.tryParse(_concCtrl.text) ?? 2.5;
    if (area > 0) {
      final total = DisinfectionCalculator.calcDisinfectionSolution(area);
      final pure  = DisinfectionCalculator.calcPureDisinfectant(total, conc);
      setState(() {
        _totalSol = total;
        _pureDis  = pure;
        _water    = DisinfectionCalculator.calcWaterForDisinfection(total, pure);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'محلول رش = مساحة × 0.4 لتر/م²\nمطهر نقي = محلول × تركيز% ÷ 100',
          accentColor: _disColor,
        ),
        CalcInputField(controller: _areaCtrl, label: 'مساحة العنبر', unit: 'م²', icon: Icons.square_foot_rounded),
        CalcInputField(controller: _concCtrl, label: 'تركيز المطهر المطلوب', unit: '%', icon: Icons.science_rounded),
        const InfoCard(text: 'أمثلة تركيزات: هيبوكلوريت 2-3% | QAC 0.5% | فورمالين 1% | حامض بيروأسيتيك 0.2%', color: _disColor),
        const SizedBox(height: 12),
        CalcButton(onPressed: _calc, color: _disColor),
        if (_totalSol != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'إجمالي المحلول المطلوب', value: '${_totalSol!.toStringAsFixed(1)} لتر', icon: Icons.sanitizer_rounded, color: _disColor),
          ResultRow(label: 'كمية المطهر النقي',       value: '${_pureDis!.toStringAsFixed(2)} لتر',  icon: Icons.science_rounded, color: _disColor),
          ResultRow(label: 'كمية الماء المضافة',      value: '${_water!.toStringAsFixed(1)} لتر',    icon: Icons.water_rounded, color: _disColor),
        ],
        const SizedBox(height: 12),
        // جدول المطهرات
        const SectionTitle(title: 'مرجع سريع للمطهرات', color: _disColor),
        ...DisinfectionCalculator.commonDisinfectants.map((d) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppCalcColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppCalcColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(d['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              _infoRow(Icons.science_rounded, 'التخفيف: ${d['dilution']}'),
              _infoRow(Icons.timer_rounded,   'وقت التلامس: ${d['contact']}'),
              _infoRow(Icons.info_outline_rounded, d['note']!),
            ],
          ),
        )),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: AppCalcColors.textSecond),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppCalcColors.textSecond))),
      ],
    ),
  );
}

// ════════════════════════════════════════
// كلور خطوط المياه
// ════════════════════════════════════════
class _ChlorineCalc extends StatefulWidget {
  const _ChlorineCalc();
  @override State<_ChlorineCalc> createState() => _ChlorineCalcState();
}

class _ChlorineCalcState extends State<_ChlorineCalc> {
  final _volCtrl    = TextEditingController();
  final _ppmCtrl    = TextEditingController(text: '50');
  final _stockCtrl  = TextEditingController(text: '5');
  double? _result;
  String _mode = 'shock'; // shock or daily

  void _calc() {
    final vol   = double.tryParse(_volCtrl.text)   ?? 0;
    final ppm   = double.tryParse(_ppmCtrl.text)   ?? 50;
    final stock = double.tryParse(_stockCtrl.text) ?? 5;
    if (vol > 0) {
      setState(() => _result = DisinfectionCalculator.calcChlorineForWaterLine(
        waterLineCapacityLiters: vol,
        targetPpm: ppm,
        stockConcentrationPercent: stock,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'C₁ × V₁ = C₂ × V₂\nV₁ = (ppm المطلوب × لتر الماء × 1000) ÷ ppm المحلول',
          explanation: 'التطهير الصدمي: 50-100 ppm | الشرب اليومي: 3-5 ppm',
          accentColor: _disColor,
        ),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() { _mode = 'shock'; _ppmCtrl.text = '50'; }),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _mode == 'shock' ? _disColor : AppCalcColors.cardBg,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                    border: Border.all(color: _disColor),
                  ),
                  child: Center(child: Text('تطهير صدمي', style: TextStyle(color: _mode == 'shock' ? Colors.white : _disColor, fontWeight: FontWeight.bold, fontSize: 13))),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() { _mode = 'daily'; _ppmCtrl.text = '3'; }),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _mode == 'daily' ? _disColor : AppCalcColors.cardBg,
                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
                    border: Border.all(color: _disColor),
                  ),
                  child: Center(child: Text('شرب يومي', style: TextStyle(color: _mode == 'daily' ? Colors.white : _disColor, fontWeight: FontWeight.bold, fontSize: 13))),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CalcInputField(controller: _volCtrl,   label: 'سعة خط المياه / الكمية اليومية', unit: 'لتر', icon: Icons.water_rounded),
        CalcInputField(controller: _ppmCtrl,   label: 'التركيز المطلوب', unit: 'ppm', icon: Icons.science_rounded),
        CalcInputField(controller: _stockCtrl, label: 'تركيز محلول الكلور المتاح', unit: '%', icon: Icons.percent_rounded),
        CalcButton(onPressed: _calc, color: _disColor),
        if (_result != null) ...[
          const SizedBox(height: 20),
          ResultCard(
            value: _result!.toStringAsFixed(1),
            unit: 'مل كلور',
            note: _mode == 'shock' ? 'أضف للخط واتركه 30-60 دقيقة ثم اشطف' : 'أضف للخزان يومياً',
            accentColor: _disColor,
          ),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// فترة الراحة
// ════════════════════════════════════════
class _DowntimeCalc extends StatefulWidget {
  const _DowntimeCalc();
  @override State<_DowntimeCalc> createState() => _DowntimeCalcState();
}

class _DowntimeCalcState extends State<_DowntimeCalc> {
  final _daysCtrl = TextEditingController();
  bool _hasDisease = false;
  Map<String, int>? _breakdown;

  void _calc() {
    setState(() => _breakdown = DisinfectionCalculator.getDowntimeBreakdown(_hasDisease));
  }

  @override
  Widget build(BuildContext context) {
    final recommended = DisinfectionCalculator.getRecommendedDowntime(_hasDisease);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'الحد الأدنى المطلق: 14 يوم\nالموصى به: 21 يوم\nعند وجود أمراض: 28 يوم',
          explanation: 'المصدر: Cobb Biosecurity Manual + British Poultry Council',
          accentColor: _disColor,
        ),
        Row(
          children: [
            const Text('يوجد أمراض متوطنة؟', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const Spacer(),
            Switch(value: _hasDisease, activeColor: _disColor, onChanged: (v) => setState(() => _hasDisease = v)),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _disColor.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _disColor.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.schedule_rounded, color: _disColor),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('فترة الراحة الموصى بها', style: TextStyle(color: _disColor, fontWeight: FontWeight.w600, fontSize: 13)),
                  Text('$recommended يوم', style: TextStyle(color: _disColor, fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CalcInputField(controller: _daysCtrl, label: 'فترة الراحة الفعلية عندي', unit: 'يوم', icon: Icons.calendar_month_rounded, isInteger: true),
        CalcButton(onPressed: _calc, color: _disColor),
        if (_daysCtrl.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'تقييم فترتك',
            value: '',
            rating: DisinfectionCalculator.getDowntimeRating(int.tryParse(_daysCtrl.text) ?? 0),
            icon: Icons.verified_rounded,
            color: _disColor,
          ),
        ],
        if (_breakdown != null) ...[
          const SizedBox(height: 12),
          const SectionTitle(title: 'توزيع المهام الموصى به', color: _disColor),
          ..._breakdown!.entries.map((e) {
            final labels = {
              'catch_removal': 'إزالة الطيور والفرشة',
              'cleaning':      'التنظيف والغسيل',
              'drying':        'الجفاف الكامل',
              'disinfection':  'التطهير',
              'sanitary_rest': 'الراحة الصحية',
            };
            return ResultRow(
              label: labels[e.key] ?? e.key,
              value: '${e.value} ${e.value == 1 ? 'يوم' : 'أيام'}',
              icon: Icons.check_circle_rounded,
              color: _disColor,
            );
          }),
        ],
      ],
    );
  }
}
