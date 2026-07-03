import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/ventilation_controller.dart';
import '../models/barn_data.dart';
import '../services/ventilation_advisor.dart';
import '../ventilation_calculator/felt_temperature_math.dart';
import '../ventilation_calculator/humidity_temp_relation.dart';
import '../ventilation_calculator/ventilation_math.dart';
import '../ventilation_solutions/ventilation_solutions_db.dart';

class ComprehensiveAnalysisPage extends StatefulWidget {
  final int day;
  final double currentTemp;
  final double currentHumidity;

  const ComprehensiveAnalysisPage({
    super.key,
    required this.day,
    required this.currentTemp,
    required this.currentHumidity,
  });

  @override
  State<ComprehensiveAnalysisPage> createState() => _ComprehensiveAnalysisPageState();
}

class _ComprehensiveAnalysisPageState extends State<ComprehensiveAnalysisPage> {
  int _selectedBarnIndex = 0;
  double? _customInsideTemp;
  final TextEditingController _tempController = TextEditingController();
  
  static const _bg = Color(0xFF0A1628);
  static const _card = Color(0xFF111F33);
  static const _c2 = Color(0xFF1C2F48);
  static const _gr = Color(0xFF8FA3B1);
  static const _teal = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VentilationController>();
    if (_selectedBarnIndex >= ctrl.activeBarns.length) _selectedBarnIndex = 0;
    final barn = ctrl.activeBarns.isNotEmpty ? ctrl.activeBarns[_selectedBarnIndex] : null;
    final analysis = barn != null ? ctrl.analyzeSpecificDay(widget.day, barnIndex: _selectedBarnIndex, customInsideTemp: _customInsideTemp) : null;

    if (analysis == null || barn == null) {
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(backgroundColor: _card, elevation: 0),
        body: const Center(child: Text('لا توجد بيانات متاحة للتحليل', style: TextStyle(color: Colors.white))),
      );
    }

    final statusColor = analysis.score >= 80 ? Colors.green : (analysis.score >= 50 ? Colors.orange : Colors.red);
    final statusText = analysis.score >= 80 ? 'تهوية جيدة ✅' : (analysis.score >= 50 ? 'يحتاج انتباه ⚠️' : 'حالة حرجة 🔴');

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التحليل الشامل', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('بيانات حية ومحسوبة', style: TextStyle(fontSize: 10, color: Color(0xFF8FA3B1))),
          ],
        ),
        actions: const [Padding(padding: EdgeInsets.all(12), child: Text('📊', style: TextStyle(fontSize: 22)))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          if (ctrl.activeBarns.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(ctrl.activeBarns.length, (i) {
                  final isSelected = _selectedBarnIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0, bottom: 12.0),
                    child: ChoiceChip(
                      label: Text(ctrl.activeBarns[i].name),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) setState(() => _selectedBarnIndex = i);
                      },
                      selectedColor: _teal.withOpacity(0.3),
                      backgroundColor: _c2,
                      labelStyle: TextStyle(color: isSelected ? _teal : Colors.white70),
                      side: BorderSide(color: isSelected ? _teal : Colors.transparent),
                    ),
                  );
                }),
              ),
            ),
          _statusBanner(statusText, analysis.score, statusColor),
          const SizedBox(height: 10),
          _insideTempInputCard(analysis),
          const SizedBox(height: 10),
          _twoCol(_farmCard(barn, analysis), _circleCard(analysis, statusColor)),
          const SizedBox(height: 10),
          _envSection(barn, analysis),
          const SizedBox(height: 10),
          if (barn.hasCoolingPad) _coolingPadCard(analysis),
          _compareCard(analysis),
          const SizedBox(height: 10),
          _humidityTableCard(analysis),
          const SizedBox(height: 10),
          _heatProductionCard(analysis, barn),
          const SizedBox(height: 10),
          _metricsCard(analysis),
          const SizedBox(height: 10),
          if (analysis.problems.isNotEmpty) ...[_problemsCard(analysis), const SizedBox(height: 10)],
          if (analysis.recommendations.isNotEmpty) _recsCard(analysis, statusColor),
          if (_customInsideTemp != null) ...[
            const SizedBox(height: 10),
            _solutionsCard(analysis, _customInsideTemp!),
          ],
        ],
      ),
    );
  }

  Widget _statusBanner(String text, double score, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [color.withOpacity(0.25), color.withOpacity(0.05)]),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withOpacity(0.4)),
    ),
    child: Row(children: [
      Icon(score >= 80 ? Icons.check_circle_rounded : score >= 50 ? Icons.warning_amber_rounded : Icons.error_rounded, color: color, size: 22),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14))),
      Text('${score.toStringAsFixed(0)}%', style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
    ]),
  );

  Widget _farmCard(BarnData barn, DayAnalysis r) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🏡 بيانات العنبر'),
    const SizedBox(height: 10),
    _row2('عمر', '${r.dayNumber} يوم', 'وزن', '${r.expectedWeightG.toStringAsFixed(0)} جم'),
    // شارة مصدر الوزن
    Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: r.weightSource.startsWith('وزن مدخل')
            ? const Color(0xFF8B5CF6).withOpacity(0.12)
            : const Color(0xFF0EA5E9).withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: r.weightSource.startsWith('وزن مدخل')
              ? const Color(0xFF8B5CF6).withOpacity(0.4)
              : const Color(0xFF0EA5E9).withOpacity(0.3),
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          r.weightSource.startsWith('وزن مدخل')
              ? Icons.monitor_weight_rounded
              : Icons.auto_awesome_rounded,
          size: 12,
          color: r.weightSource.startsWith('وزن مدخل')
              ? const Color(0xFF8B5CF6)
              : const Color(0xFF0EA5E9),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            r.weightSource,
            style: TextStyle(
              fontSize: 10,
              color: r.weightSource.startsWith('وزن مدخل')
                  ? const Color(0xFF8B5CF6)
                  : const Color(0xFF0EA5E9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ]),
    ),
    _row2('حرارة خارجية', '${widget.currentTemp.toStringAsFixed(1)}°C', 'مثالي', '${r.idealTemp.toStringAsFixed(1)}°C'),
    _row2('رطوبة', '${widget.currentHumidity.toStringAsFixed(0)}%', 'حجم', '${barn.volume.toStringAsFixed(0)} م³'),
    _row2('لحم', '${r.totalLiveWeightKg.toStringAsFixed(0)} كجم', 'مساحة', '${barn.floorArea.toStringAsFixed(0)} م²'),
  ]));

  Widget _circleCard(DayAnalysis r, Color color) => _box(Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    _ttl('معدل التهوية (النهار)'),
    const SizedBox(height: 12),
    SizedBox(width: 140, height: 140,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(
          value: r.daySchedule.requiredVent > 0 ? (r.daySchedule.requiredVent / r.totalAvailableVent).clamp(0.0, 1.0) : 0,
          strokeWidth: 10, backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        )),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text(r.daySchedule.requiredVent.toStringAsFixed(0), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text('م³/س مطلوب', style: TextStyle(fontSize: 10, color: color.withOpacity(0.7))),
        ]),
      ]),
    ),
    const SizedBox(height: 10),
    Text('متاح: ${r.totalAvailableVent.toStringAsFixed(0)} م³/س', style: const TextStyle(color: _gr, fontSize: 11)),
  ]));

  Widget _envSection(BarnData barn, DayAnalysis r) {
    final hasInsideTemp = r.avgInsideTemp != null;
    final displayTemp = r.avgInsideTemp ?? r.idealTemp;
    final tempLabel = hasInsideTemp ? 'حرارة داخلية' : 'هدف العنبر';
    final tempStatus = hasInsideTemp ? _tempStatus(displayTemp, r.idealTemp) : 'مرجع للتقييم';
    final tempColor = hasInsideTemp ? _tempColor(displayTemp, r.idealTemp) : _teal;
    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🌿 المؤشرات البيئية (اضغط للتفاصيل)'),
    const SizedBox(height: 10),
    Row(children: [
      Expanded(child: _eCard('🌡️', tempLabel, '${displayTemp.toStringAsFixed(1)}°C', tempStatus, tempColor,
        onTap: () => _showDetailSheet('الحرارة', 'الحرارة المثالية لهذا اليوم هي ${r.idealTemp.toStringAsFixed(1)}°C.\n${hasInsideTemp ? 'الحرارة الداخلية المدخلة' : 'لا توجد قراءة داخلية، لذلك نعرض هدف العنبر'} (${displayTemp.toStringAsFixed(1)}°C) $tempStatus.', 'درجة الحرارة الخارجية لا تُستخدم كحرارة داخل العنبر. أدخل القراءة الداخلية الفعلية للحصول على تشخيص حراري وحلول أدق.', Icons.thermostat_rounded))),
      const SizedBox(width: 8),
      Expanded(child: _eCard('🤒', 'رطوبة', '${widget.currentHumidity.toStringAsFixed(0)}%', _humStatus(widget.currentHumidity), _humColor(widget.currentHumidity),
        onTap: () => _showDetailSheet('الرطوبة', 'الرطوبة الحالية (${widget.currentHumidity.toStringAsFixed(0)}%) ${_humStatus(widget.currentHumidity)}.\nالمستوى المثالي للرطوبة يتراوح عادة بين 50% و 70%.', 'الرطوبة العالية تزيد من الشعور بالحرارة وتقلل كفاءة التبريد.', Icons.water_drop_rounded))),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: _eCard('💨', 'سرعة هواء نهاراً', '${r.daySchedule.airSpeed.toStringAsFixed(2)} م/ث', 'مثالي: ${r.idealAirSpeed.toStringAsFixed(1)}', _teal,
        onTap: () => _showDetailSheet('سرعة الهواء', 'سرعة الهواء المحسوبة نهاراً هي ${r.daySchedule.airSpeed.toStringAsFixed(2)} م/ث.\nالسرعة المثالية لوزن الطائر الحالي وكثافته هي ${r.idealAirSpeed.toStringAsFixed(1)} م/ث.', 'سرعة الهواء (Wind Chill) تساهم في خفض الحرارة المحسوسة بحوالي 1-2 درجة لكل 1 م/ث.', Icons.air_rounded))),
      const SizedBox(width: 8),
      Expanded(child: _eCard('🐔', 'كثافة', '${r.stockingDensity.toStringAsFixed(1)} كجم/م²', r.stockingDensity > 39 ? 'مرتفع جداً' : 'جيد', r.stockingDensity > 39 ? Colors.red : Colors.green,
        onTap: () => _showDetailSheet('كثافة القطيع (Stocking Density)', 'الكثافة الحالية هي ${r.stockingDensity.toStringAsFixed(1)} كجم لحم لكل متر مربع.', 'إذا زادت الكثافة عن 39 كجم/م²، يزداد العبء الحراري ويصعب التخلص من الرطوبة، ويُنصح بزيادة معدلات التهوية.', Icons.group_rounded))),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: _eCard('🔄', 'تغيير ACH', '${r.achDay.toStringAsFixed(0)} مرة/س', r.achDayStatus, _teal,
        onTap: () => _showDetailSheet('معدل تغيير الهواء (ACH)', 'يتم تغيير هواء العنبر بالكامل ${r.achDay.toStringAsFixed(0)} مرة في الساعة (Air Changes per Hour).\nهذا الرقم يعني تجديد هواء العنبر بالكامل كل ${(60 / r.achDay).toStringAsFixed(1)} دقيقة.', 'كلما زاد الـ ACH، تحسنت جودة الهواء وانخفضت الرطوبة.', Icons.refresh_rounded))),
      const SizedBox(width: 8),
      Expanded(child: _eCard('🪟', 'الفتحات', 'توجيه', r.inletStatus.split('—').first, _gr,
        onTap: () => _showDetailSheet('فتحات دخول الهواء (Inlets)', 'توجيه الفتحات: ${r.inletStatus}.\nيجب فتح الشبابيك بالقدر الذي يحافظ على ضغط سلبي كافٍ لسحب الهواء للداخل.', 'الضغط السلبي الجيد يضمن خلط الهواء البارد بالهواء الدافئ في السقف لتجنب التيارات الباردة المباشرة على الكتاكيت.', Icons.window_rounded))),
    ]),
    const SizedBox(height: 8),
    _feltTempCard(r),
    _feltTempScenariosCard(r, barn),
  ]));
  }

  Widget _eCard(String em, String lbl, String val, String status, Color clr, {VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: onTap != null ? const Color(0xFF1C2A3F) : _c2,
        borderRadius: BorderRadius.circular(12),
        border: onTap != null ? Border.all(color: _teal.withOpacity(0.3), width: 1) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(em, style: const TextStyle(fontSize: 20)),
            if (onTap != null) Icon(Icons.info_outline_rounded, size: 14, color: _teal.withOpacity(0.7)),
          ]
        ),
        const SizedBox(height: 6),
        Text(lbl, style: const TextStyle(fontSize: 11, color: _gr)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 2),
        Text(status, style: TextStyle(fontSize: 10, color: clr, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  void _showDetailSheet(String title, String details, String hint, IconData icon) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: _teal, size: 28),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          Text(details, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
          const SizedBox(height: 16),
          if (hint.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: Colors.amber, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(hint, style: const TextStyle(color: _gr, fontSize: 12, height: 1.5))),
                ],
              ),
            ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _coolingPadCard(DayAnalysis r) => Column(children: [
    _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ttl('❄️ خلايا التبريد (التوصية)'),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.withOpacity(0.3))),
        child: Row(children: [
          const Icon(Icons.ac_unit_rounded, color: Colors.blue, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(r.coolingPadRecommendation, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white))),
        ]),
      ),
    ])),
    const SizedBox(height: 10),
  ]);

  Widget _compareCard(DayAnalysis r) {
    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ttl('💨 تحليل التهوية (مقارنة)'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _statBox('دنيا (أدنى حد)', r.requiredMinVent.toStringAsFixed(0), Colors.indigo.shade300)),
        const SizedBox(width: 8),
        Expanded(child: _statBox('نهاراً (مطلوب)', r.daySchedule.requiredVent.toStringAsFixed(0), Colors.orange)),
        const SizedBox(width: 8),
        Expanded(child: _statBox('ليلاً (مطلوب)', r.nightSchedule.requiredVent.toStringAsFixed(0), Colors.cyan)),
      ]),
    ]));
  }

  Widget _heatProductionCard(DayAnalysis r, BarnData barn) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🔥 إنتاج الحرارة والتدفئة'),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: _statBox('حرارة الطيور الكلية', '${(r.totalHeatProductionW / 1000).toStringAsFixed(2)} kW', Colors.orange)),
      const SizedBox(width: 8),
      if (r.heatingDeficitKW != null)
        Expanded(child: _statBox('عجز التدفئة (ليلاً)', '${r.heatingDeficitKW!.toStringAsFixed(1)} kW', Colors.red))
      else
        Expanded(child: _statBox('حالة التدفئة', 'لا يوجد عجز', Colors.green)),
    ]),
  ]));

  Widget _metricsCard(DayAnalysis r) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📊 مؤشرات الأداء (اليوم ${r.dayNumber})'),
    const SizedBox(height: 12),
    _mRow(Icons.thermostat_rounded, _teal, 'الحرارة المثالية للعمر', '${r.idealTemp.toStringAsFixed(1)}°C'),
    _mRow(Icons.scale_rounded, _teal, 'الوزن القياسي', '${r.expectedWeightG.toStringAsFixed(0)} جم'),
    _mRow(Icons.air_rounded, Colors.orange, 'برنامج النهار', r.daySchedule.exhaustInstruction),
    _mRow(Icons.nights_stay_rounded, Colors.indigo.shade300, 'برنامج الليل', r.nightSchedule.exhaustInstruction),
  ]));

  Widget _mRow(IconData icon, Color clr, String lbl, String val) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      Icon(icon, color: clr, size: 18), const SizedBox(width: 10),
      Expanded(child: Text(lbl, style: const TextStyle(color: _gr, fontSize: 12))),
      Text(val, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    ]),
  );

  Widget _problemsCard(DayAnalysis r) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('⚠️ المشاكل المكتشفة'),
    const SizedBox(height: 8),
    ...r.problems.map((p) => Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: Colors.red.shade300, width: 3))),
      child: Text(p, style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.white70)),
    )),
  ]));

  Widget _recsCard(DayAnalysis r, Color color) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('💡 توصيات التحسين'),
    const SizedBox(height: 8),
    ...List.generate(r.recommendations.length, (i) => Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: color, width: 3))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${i + 1}', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 8),
        Expanded(child: Text(r.recommendations[i], style: const TextStyle(fontSize: 12, height: 1.6, color: Colors.white70))),
      ]),
    )),
  ]));

  Widget _box(Widget c) => Container(width: double.infinity, padding: const EdgeInsets.all(14), margin: const EdgeInsets.only(bottom: 2), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)), child: c);
  Widget _twoCol(Widget a, Widget b) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: a), const SizedBox(width: 10), Expanded(child: b)]));
  Widget _ttl(String t) => Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13));
  Widget _row2(String l1, String v1, String l2, String v2) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l1, style: const TextStyle(color: _gr, fontSize: 10)), Text(v1, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))])),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l2, style: const TextStyle(color: _gr, fontSize: 10)), Text(v2, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))])),
  ]));
  Widget _statBox(String lbl, String val, Color clr) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: clr), textAlign: TextAlign.center),
      const SizedBox(height: 3),
      Text(lbl, style: const TextStyle(fontSize: 10, color: _gr), textAlign: TextAlign.center),
    ]),
  );

  String _tempStatus(double t, double i) {
    if ((t - i).abs() <= 1) return 'مثالي';
    if (t > i) return 'حار';
    return 'بارد';
  }
  Color _tempColor(double t, double i) {
    if ((t - i).abs() <= 1) return Colors.green;
    if (t > i) return Colors.redAccent;
    return Colors.blueAccent;
  }
  String _humStatus(double h) {
    if (h >= 50 && h <= 70) return 'مثالي';
    if (h > 70) return 'مرتفع';
    return 'منخفض';
  }
  Color _humColor(double h) {
    if (h >= 50 && h <= 70) return Colors.green;
    return Colors.orangeAccent;
  }

  Widget _feltTempCard(DayAnalysis r) {
    // ✅ الصواب: الحرارة المحسوسة تعتمد على الحرارة داخل العنبر (أو المثالية كمرجع)
    // الحرارة الخارجية (widget.currentTemp) تُستخدم فقط لتحديد كمية التهوية، ليس للحرارة المحسوسة
    final insideTemp = r.avgInsideTemp ?? r.idealTemp;
    final feltTemp = FeltTemperatureMath.calcFeltTemperature(
      insideTemp,
      widget.currentHumidity,
      r.daySchedule.airSpeed,
      r.dayNumber,
    );
    final status = FeltTemperatureMath.evaluateFeltTemp(feltTemp, r.idealTemp);
    final hasActualReading = r.avgInsideTemp != null;
    
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2A3F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _teal.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.thermostat_auto_rounded, color: _teal, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الحرارة المحسوسة (Felt Temp)', style: TextStyle(color: _gr, fontSize: 11)),
                Text('${feltTemp.toStringAsFixed(1)}°C', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(status, style: TextStyle(color: feltTemp > r.idealTemp + 1 ? Colors.redAccent : Colors.green, fontSize: 11)),
                const SizedBox(height: 4),
                Text(
                  hasActualReading
                    ? 'بناءً على الحرارة الداخلية الفعلية (${r.avgInsideTemp!.toStringAsFixed(1)}°C) + سرعة الهواء + الرطوبة'
                    : 'بناءً على الحرارة المثالية (${r.idealTemp.toStringAsFixed(1)}°C) — أدخل الحرارة الداخلية أعلى لتقييم أدق',
                  style: const TextStyle(color: Color(0xFF5A7A9A), fontSize: 9, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _feltTempScenariosCard(DayAnalysis r, BarnData barn) {
    final insideTemp = r.avgInsideTemp ?? r.idealTemp;
    final insideLabel = r.avgInsideTemp != null ? 'حرارة داخل العنبر الفعلية' : 'الحرارة المثالية (مرجع)';
    
    final List<Map<String, dynamic>> scenarios = [
      {'label': 'تهوية دنيا', 'speed': 0.2},
      {'label': 'تهوية متوسطة', 'speed': r.daySchedule.airSpeed},
      {'label': 'تهوية عالية', 'speed': r.idealAirSpeed.clamp(0.5, 3.0)},
    ];

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _c2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _teal.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.compare_arrows_rounded, color: _teal, size: 16),
            const SizedBox(width: 6),
            Expanded(child: Text(
              'الحرارة المحسوسة بحسب سرعة التهوية (بناءً على $insideLabel: ${insideTemp.toStringAsFixed(1)}°C)',
              style: const TextStyle(color: _gr, fontSize: 10),
            )),
          ]),
          const SizedBox(height: 10),
          Row(
            children: scenarios.map((s) {
              final speed = s['speed'] as double;
              final label = s['label'] as String;
              final ft = FeltTemperatureMath.calcFeltTemperature(
                insideTemp, widget.currentHumidity, speed, r.dayNumber,
              );
              final diff = ft - r.idealTemp;
              final clr = diff.abs() <= 1.5 ? Colors.green
                  : (diff > 0 ? Colors.redAccent : Colors.blueAccent);
              final statusIcon = diff.abs() <= 1.5 ? '✅' : (diff > 0 ? '🔥' : '❌');
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(left: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1825),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: clr.withOpacity(0.4)),
                  ),
                  child: Column(children: [
                    Text(label, style: const TextStyle(color: _gr, fontSize: 9)),
                    const SizedBox(height: 3),
                    Text('${speed.toStringAsFixed(2)} م/ث', style: const TextStyle(color: Colors.white70, fontSize: 9)),
                    const SizedBox(height: 4),
                    Text('${ft.toStringAsFixed(1)}°C', style: TextStyle(color: clr, fontSize: 14, fontWeight: FontWeight.bold)),
                    Text(statusIcon, style: const TextStyle(fontSize: 11)),
                  ]),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'الحرارة الخارجية (${widget.currentTemp.toStringAsFixed(1)}°C) تحدد فقط كمية التهوية المطلوبة — ليست حرارة العنبر',
            style: const TextStyle(color: Color(0xFF3A5060), fontSize: 9, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _humidityTableCard(DayAnalysis r) {
    final table = HumidityTempRelation.getTempHumidityTable(r.idealTemp);
    return _box(Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ttl('💧 علاقة الرطوبة بالحرارة المطلوبة'),
        const SizedBox(height: 8),
        const Text('الحرارة المثالية تتغير بناءً على الرطوبة الحالية في العنبر:', style: TextStyle(color: _gr, fontSize: 11)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: table.entries.map((e) {
              final isCurrent = (widget.currentHumidity - e.key).abs() < 5;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isCurrent ? _teal.withOpacity(0.2) : _c2,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isCurrent ? _teal : Colors.transparent),
                  ),
                  child: Column(
                    children: [
                      Text('${e.key}%', style: TextStyle(color: isCurrent ? _teal : _gr, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${e.value.toStringAsFixed(1)}°', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    ));
  }

  Widget _insideTempInputCard(DayAnalysis r) {
    return _box(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ttl('🌡️ الحرارة الداخلية الفعلية'),
        const SizedBox(height: 8),
        const Text('أدخل الحرارة المقاسة داخل العنبر حالياً لتقييم الوضع وتحديد الحلول.', style: TextStyle(color: _gr, fontSize: 11)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tempController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'مثال: ${r.idealTemp.toStringAsFixed(1)}',
                  hintStyle: const TextStyle(color: Color(0xFF4A6080)),
                  filled: true,
                  fillColor: _c2,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  suffixText: '°C',
                  suffixStyle: const TextStyle(color: _gr),
                ),
                onSubmitted: (val) {
                  setState(() {
                    _customInsideTemp = double.tryParse(val);
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                setState(() {
                  _customInsideTemp = double.tryParse(_tempController.text);
                });
              },
              child: const Text('تحليل', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            if (_customInsideTemp != null) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white54),
                onPressed: () {
                  setState(() {
                    _customInsideTemp = null;
                    _tempController.clear();
                  });
                },
              )
            ]
          ],
        ),
      ],
    ));
  }

  Widget _solutionsCard(DayAnalysis r, double actualTemp) {
    final solutions = VentilationSolutions.suggestFromAnalysis(
      idealTemp: r.idealTemp,
      insideTemp: actualTemp,
      outsideTemp: r.maxOutsideTemp,
      humidity: widget.currentHumidity,
      stockingDensity: r.stockingDensity,
      dayNumber: r.dayNumber,
      hasSensorErrors: false,
    );

    if (solutions.isEmpty) return const SizedBox.shrink();

    return _box(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ttl('🛠️ حلول مقترحة للحرارة الداخلية'),
        const SizedBox(height: 12),
        ...solutions.map((sol) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _c2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _teal.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(sol.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 8),
              Text(sol.description, style: const TextStyle(color: _gr, fontSize: 12, height: 1.5)),
              const SizedBox(height: 8),
              const Text('خطوات الحل الفورية:', style: TextStyle(color: _teal, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              ...sol.immediateActions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: _teal, fontSize: 12)),
                    Expanded(child: Text(s, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.4))),
                  ],
                ),
              )),
            ],
          ),
        )).toList(),
      ],
    ));
  }
}
