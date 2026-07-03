// economics_page.dart — صفحة الاقتصاديات والربحية

import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';
import 'package:dajn/pages/rates/economics/services/economics_calculator.dart';

class EconomicsPage extends StatelessWidget {
  const EconomicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final initialIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    return DefaultTabController(
      length: 3,
      initialIndex: initialIndex,
      child: Scaffold(
        backgroundColor: AppCalcColors.background,
        appBar: AppBar(
          title: const Text('الاقتصاديات والربحية', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppCalcColors.cardBg,
          foregroundColor: AppCalcColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFFE65100),
            unselectedLabelColor: AppCalcColors.textSecond,
            indicatorColor: Color(0xFFE65100),
            indicatorWeight: 2.5,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'تكلفة الإنتاج'),
              Tab(text: 'الأرباح والعائد'),
              Tab(text: 'نقطة التعادل'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_CostCalc(), _ProfitCalc(), _BreakevenCalc()],
        ),
      ),
    );
  }
}

const _ecoColor = Color(0xFFE65100);

// ════════════════════════════════════════
// تكلفة الإنتاج
// ════════════════════════════════════════
class _CostCalc extends StatefulWidget {
  const _CostCalc();
  @override State<_CostCalc> createState() => _CostCalcState();
}

class _CostCalcState extends State<_CostCalc> {
  final _chickCostCtrl  = TextEditingController();
  final _feedCostCtrl   = TextEditingController();
  final _otherCtrl      = TextEditingController();
  final _totalWtCtrl    = TextEditingController();
  double? _costPerKg;
  double? _totalCost;

  void _calc() {
    final chick = double.tryParse(_chickCostCtrl.text) ?? 0;
    final feed  = double.tryParse(_feedCostCtrl.text)  ?? 0;
    final other = double.tryParse(_otherCtrl.text)     ?? 0;
    final wt    = double.tryParse(_totalWtCtrl.text)   ?? 0;
    setState(() {
      _totalCost = chick + feed + other;
      _costPerKg = wt > 0 ? EconomicsCalculator.calcCostPerKgLiveWeight(
        chickCostTotal: chick, feedCostTotal: feed, otherCosts: other, totalLiveWeightKg: wt) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'تكلفة الكيلو = (كتاكيت + علف + مصاريف) ÷ إجمالي الوزن',
          accentColor: _ecoColor,
        ),
        CalcInputField(controller: _chickCostCtrl, label: 'تكلفة الكتاكيت الكلية',   unit: 'ج.م', icon: Icons.egg_alt_rounded),
        CalcInputField(controller: _feedCostCtrl,  label: 'تكلفة العلف الكلية',       unit: 'ج.م', icon: Icons.restaurant_rounded),
        CalcInputField(controller: _otherCtrl,     label: 'مصاريف أخرى (دواء، كهرباء، عمالة)', unit: 'ج.م', icon: Icons.receipt_long_rounded),
        CalcInputField(controller: _totalWtCtrl,   label: 'إجمالي الوزن الحي المباع', unit: 'كجم', icon: Icons.monitor_weight_rounded),
        CalcButton(onPressed: _calc, color: _ecoColor),
        if (_totalCost != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'إجمالي التكاليف', value: '${_totalCost!.toStringAsFixed(0)} ج.م', icon: Icons.account_balance_wallet_rounded, color: _ecoColor),
          if (_costPerKg != null)
            ResultRow(label: 'تكلفة الكيلو الحي', value: '${_costPerKg!.toStringAsFixed(2)} ج.م', icon: Icons.price_change_rounded, color: _ecoColor),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// الأرباح والعائد
// ════════════════════════════════════════
class _ProfitCalc extends StatefulWidget {
  const _ProfitCalc();
  @override State<_ProfitCalc> createState() => _ProfitCalcState();
}

class _ProfitCalcState extends State<_ProfitCalc> {
  final _soldCtrl   = TextEditingController();
  final _avgWtCtrl  = TextEditingController();
  final _priceCtrl  = TextEditingController();
  final _costCtrl   = TextEditingController();
  double? _revenue;
  double? _profit;
  double? _margin;
  double? _roi;
  double? _perBird;

  void _calc() {
    final sold  = int.tryParse(_soldCtrl.text)    ?? 0;
    final wt    = double.tryParse(_avgWtCtrl.text) ?? 0;
    final price = double.tryParse(_priceCtrl.text) ?? 0;
    final cost  = double.tryParse(_costCtrl.text)  ?? 0;
    if (sold > 0 && price > 0) {
      final rev  = EconomicsCalculator.calcTotalRevenue(birdsSold: sold, avgWeightKg: wt, pricePerKg: price);
      final prof = EconomicsCalculator.calcNetProfit(rev, cost);
      setState(() {
        _revenue = rev;
        _profit  = prof;
        _margin  = EconomicsCalculator.calcProfitMargin(prof, rev);
        _roi     = EconomicsCalculator.calcROI(prof, cost);
        _perBird = EconomicsCalculator.calcProfitPerBird(prof, sold);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'إيراد = طيور × وزن × سعر البيع\nصافي ربح = إيراد - إجمالي تكاليف\nROI = (ربح ÷ تكاليف) × 100',
          accentColor: _ecoColor,
        ),
        CalcInputField(controller: _soldCtrl,  label: 'عدد الطيور المباعة',      icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _avgWtCtrl, label: 'متوسط الوزن',             unit: 'كجم', icon: Icons.monitor_weight_rounded),
        CalcInputField(controller: _priceCtrl, label: 'سعر البيع',               unit: 'ج.م/كجم', icon: Icons.sell_rounded),
        CalcInputField(controller: _costCtrl,  label: 'إجمالي التكاليف',         unit: 'ج.م', icon: Icons.account_balance_wallet_rounded),
        CalcButton(onPressed: _calc, color: _ecoColor),
        if (_revenue != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'إجمالي الإيرادات',   value: '${_revenue!.toStringAsFixed(0)} ج.م',   icon: Icons.attach_money_rounded, color: Colors.green),
          ResultRow(label: 'صافي الربح',          value: '${_profit!.toStringAsFixed(0)} ج.م',    icon: Icons.trending_up_rounded,  color: _profit! >= 0 ? Colors.green : AppCalcColors.poor),
          ResultRow(label: 'هامش الربح',          value: '${_margin!.toStringAsFixed(1)}%',        icon: Icons.percent_rounded,      color: _ecoColor, rating: EconomicsCalculator.getProfitMarginRating(_margin!)),
          ResultRow(label: 'العائد على الاستثمار (ROI)', value: '${_roi!.toStringAsFixed(1)}%',   icon: Icons.show_chart_rounded,   color: _ecoColor, rating: EconomicsCalculator.getROIRating(_roi!)),
          ResultRow(label: 'ربح الطائر الواحد',   value: '${_perBird!.toStringAsFixed(2)} ج.م',  icon: Icons.egg_alt_rounded,      color: _ecoColor),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// نقطة التعادل
// ════════════════════════════════════════
class _BreakevenCalc extends StatefulWidget {
  const _BreakevenCalc();
  @override State<_BreakevenCalc> createState() => _BreakevenCalcState();
}

class _BreakevenCalcState extends State<_BreakevenCalc> {
  final _costCtrl   = TextEditingController();
  final _countCtrl  = TextEditingController();
  final _priceCtrl  = TextEditingController();
  final _weightCtrl = TextEditingController();
  double? _breakevenWt;
  double? _breakevenPrice;

  void _calc() {
    final cost   = double.tryParse(_costCtrl.text)   ?? 0;
    final count  = int.tryParse(_countCtrl.text)     ?? 0;
    final price  = double.tryParse(_priceCtrl.text)  ?? 0;
    final weight = double.tryParse(_weightCtrl.text) ?? 0;
    setState(() {
      _breakevenWt    = (count > 0 && price > 0) ? EconomicsCalculator.calcBreakevenWeight(totalCosts: cost, birdCount: count, pricePerKg: price) : null;
      _breakevenPrice = (count > 0 && weight > 0) ? EconomicsCalculator.calcBreakevenPrice(totalCosts: cost, birdCount: count, avgWeightKg: weight) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const FormulaCard(
          formula: 'وزن التعادل = (تكاليف ÷ عدد) ÷ سعر البيع\nسعر التعادل = تكاليف ÷ (عدد × الوزن)',
          accentColor: _ecoColor,
        ),
        CalcInputField(controller: _costCtrl,   label: 'إجمالي التكاليف',   unit: 'ج.م', icon: Icons.account_balance_wallet_rounded),
        CalcInputField(controller: _countCtrl,  label: 'عدد الطيور الكلي',  icon: Icons.groups_rounded, isInteger: true),
        CalcInputField(controller: _priceCtrl,  label: 'سعر البيع الحالي',  unit: 'ج.م/كجم', icon: Icons.sell_rounded),
        CalcInputField(controller: _weightCtrl, label: 'الوزن المتوقع للذبح', unit: 'كجم', icon: Icons.monitor_weight_rounded),
        CalcButton(onPressed: _calc, color: _ecoColor),
        if (_breakevenWt != null) ...[
          const SizedBox(height: 20),
          ResultRow(label: 'وزن التعادل (بالسعر الحالي)', value: '${_breakevenWt!.toStringAsFixed(2)} كجم', icon: Icons.balance_rounded, color: _ecoColor),
        ],
        if (_breakevenPrice != null)
          ResultRow(label: 'سعر التعادل (بالوزن المتوقع)', value: '${_breakevenPrice!.toStringAsFixed(2)} ج.م/كجم', icon: Icons.price_change_rounded, color: _ecoColor),
        const InfoCard(
          text: 'يجب أن يكون وزن الذبح الفعلي أعلى من وزن التعادل، وسعر البيع الفعلي أعلى من سعر التعادل لتحقيق الربح.',
          color: _ecoColor,
          icon: Icons.tips_and_updates_rounded,
        ),
      ],
    );
  }
}
