// viz_page.dart — صفحة المحاكاة الهندسية الكاملة (Full Screen)
// تابين: 1- محاكاة التوصيات  2- التهوية الحالية
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../controllers/viz_controller.dart';
import '../../controllers/ventilation_controller.dart';
import '../../models/barn_data.dart';
import '../../services/ventilation_advisor.dart';
import '../../ventilation_solutions/ventilation_solutions_db.dart';
import '../../ventilation_calculator/thermal_math.dart';
import '../models/viz_data.dart';
import 'viz_canvas.dart';
import 'viz_controls.dart';

class VizPage extends StatefulWidget {
  final BarnData barn;
  final int dayNumber;
  final int birdCount;
  final double outsideTemp;
  final double outsideHumidity;
  final DayRecommendation? recommendation;
  final DayAnalysis? analysis;

  const VizPage({
    super.key,
    required this.barn,
    required this.dayNumber,
    required this.birdCount,
    required this.outsideTemp,
    required this.outsideHumidity,
    this.recommendation,
    this.analysis,
  });

  @override
  State<VizPage> createState() => _VizPageState();
}

class _VizPageState extends State<VizPage> {
  late VizController _curCtrl;  // محاكاة التهوية الحالية

  // ── متحكمات تاب التهوية الحالية ──
  final _outsideTempCtrl = TextEditingController();
  final _insideTempCtrl = TextEditingController();
  final _openWindowsCtrl = TextEditingController();
  final _windowOpenPctCtrl = TextEditingController(text: '100');
  
  bool _staggeredWindows = false;
  bool _broodingZoneWindows = false;

  @override
  void initState() {
    super.initState();
    // المحاكاة الحالية — (المستخدم يتحكم بالكامل)
    _curCtrl = VizController(
      barn: widget.barn,
      dayNumber: widget.dayNumber,
      birdCount: widget.birdCount,
      outsideTemp: widget.outsideTemp,
      outsideHumidity: widget.outsideHumidity,
    );
    _outsideTempCtrl.text = widget.outsideTemp.toStringAsFixed(0);
    _insideTempCtrl.text = widget.outsideTemp.toStringAsFixed(0);
    _curCtrl.setInsideTemp(widget.outsideTemp); // Initialize inside temp to outside initially
    _openWindowsCtrl.text = widget.barn.windowCount.toString();
    _windowOpenPctCtrl.text = '100';
  }

  @override
  void dispose() {
    _curCtrl.dispose();
    _outsideTempCtrl.dispose();
    _insideTempCtrl.dispose();
    _openWindowsCtrl.dispose();
    _windowOpenPctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ventilationCtrl = context.watch<VentilationController>();
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1520),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(children: [
          const Icon(Icons.air, color: Color(0xFF00BCD4), size: 20),
          const SizedBox(width: 8),
          const Text('محاكاة تدفق الهواء', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF00BCD4).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('يوم ${widget.dayNumber}',
              style: const TextStyle(color: Color(0xFF00BCD4), fontSize: 11)),
          ),
        ]),
        bottom: ventilationCtrl.activeBarns.length > 1 ? PreferredSize(
          preferredSize: const Size.fromHeight(48.0),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: List.generate(ventilationCtrl.activeBarns.length, (i) {
                    final isSelected = widget.barn.id == ventilationCtrl.activeBarns[i].id;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: ChoiceChip(
                        label: Text(ventilationCtrl.activeBarns[i].name),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val && !isSelected) {
                            final newBarn = ventilationCtrl.activeBarns[i];
                            final birdCount = ventilationCtrl.activeCycle != null
                                ? ventilationCtrl.activeCycle!.birdCountForBarn(i)
                                : 0;
                            final analysis = ventilationCtrl.analyzeSpecificDay(widget.dayNumber, barnIndex: i);
                            final recommendation = VentilationAdvisor.recommendDay(
                              barn: newBarn,
                              dayNumber: widget.dayNumber,
                              maxOutsideTemp: widget.outsideTemp,
                              minOutsideTemp: widget.outsideTemp,
                              birdCount: birdCount,
                              breed: ventilationCtrl.activeBreed ?? BreedType.ross308,
                              humidity: widget.outsideHumidity,
                            );
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChangeNotifierProvider<VentilationController>.value(
                              value: ventilationCtrl,
                              child: VizPage(
                                barn: newBarn,
                                dayNumber: widget.dayNumber,
                                birdCount: birdCount,
                                outsideTemp: widget.outsideTemp,
                                outsideHumidity: widget.outsideHumidity,
                                analysis: analysis,
                                recommendation: recommendation,
                              ),
                            )));
                          }
                        },
                        selectedColor: const Color(0xFF00BCD4).withOpacity(0.3),
                        backgroundColor: const Color(0xFF1E293B),
                        labelStyle: TextStyle(color: isSelected ? const Color(0xFF00BCD4) : Colors.white70),
                        side: BorderSide(color: isSelected ? const Color(0xFF00BCD4) : Colors.transparent),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ) : null,
      ),
      body: SafeArea(
        bottom: true,
        child: _buildDashboard(),
      ),
    );
  }



  Widget _buildBadges(VizController ctrl, DayRecommendation? rec) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1520),
        border: Border(bottom: BorderSide(color: Color(0xFF1A2A3A))),
      ),
      child: Wrap(spacing: 12, runSpacing: 4, alignment: WrapAlignment.center, children: [
        if (rec != null)
          GestureDetector(
            onTap: () => _showIdealTempDetails(rec),
            child: _infoBadge('🌡️ مثالية', '${rec.idealTemp.toStringAsFixed(0)}°C', tappable: true),
          ),
        GestureDetector(
          onTap: () => _showFanDetails(ctrl, rec),
          child: _infoBadge('⚡ شفاطات', '${ctrl.config.runningFanCount}', tappable: true),
        ),
        GestureDetector(
          onTap: () => _showWindowDetails(ctrl, rec),
          child: _infoBadge('🪟 فتح شبابيك', '${ctrl.config.windows.where((w) => w.isRunning && w.openPercent > 0).length}', tappable: true),
        ),
        GestureDetector(
          onTap: () => _showSpeedDetails(ctrl, rec),
          child: _infoBadge('💨 سرعة', '${ctrl.config.avgAirSpeed.toStringAsFixed(2)} م/ث', tappable: true),
        ),
        GestureDetector(
          onTap: () => _showHumidityDetails(ctrl, rec),
          child: _infoBadge('💧 رطوبة', '${ctrl.config.insideHumidity.toStringAsFixed(1)}%', tappable: true),
        ),
      ]),
    );
  }

  // ✅ 5D: BottomSheet تفاصيل درجة الحرارة المثالية
  void _showIdealTempDetails(DayRecommendation rec) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('🌡️', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            const Text('درجة الحرارة المثالية — التفاصيل', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _detailRow('🕖 العمر', 'يوم ${widget.dayNumber}', 'الحرارة تنخفض تدريجياً مع تقدم العمر'),
          _detailRow('🌡️ المثالية', '${rec.idealTemp.toStringAsFixed(1)}°C', 'بناءً على دليل سلالة الطيور'),
          _detailRow('💨 سرعة هواء مثالية', '${rec.idealAirSpeed.toStringAsFixed(2)} م/ث', 'تناسب وزن الطيور وكثافة التسكين'),
          _detailRow('🪟 فتح الشبابيك', '${_curCtrl.config.windows.where((w) => w.openPercent > 0).length} / ${widget.barn.windowCount}', 'تأمين دخول هواء كافٍ وموزع'),
          _detailRow('🔥 تدفئة', rec.heatingDeficitKW != null && rec.heatingDeficitKW! > 0 ? 'تحتاج تدفئة' : 'لا تحتاج تدفئة', 'بناءً على الحرارة الخارجية وإنتاج حرارة الطيور'),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  // ✅ BottomSheet تفاصيل الرطوبة
  void _showHumidityDetails(VizController ctrl, DayRecommendation? rec) {
    final currentHumidity = ctrl.config.insideHumidity;
    final idealHumidity = rec?.idealHumidity ?? 60.0;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('💧', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            const Text('تفاصيل الرطوبة', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _detailRow('💧 الرطوبة الحالية', '${currentHumidity.toStringAsFixed(1)}%', 'مستوى الرطوبة داخل العنبر حالياً'),
          _detailRow('🎯 الرطوبة المثالية', '${idealHumidity.toStringAsFixed(1)}%', 'بناءً على العمر وسلالة الطيور'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF131C2B), borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡 تأثير الرطوبة على القطيع:', style: TextStyle(color: Colors.lightBlueAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('• ارتفاع الرطوبة يؤدي إلى تفاقم الإحساس بالحرارة (THI)، ويقلل قدرة الطيور على التخلص من الحرارة الزائدة عن طريق اللهاث، مما يسبب الإجهاد الحراري.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
                const SizedBox(height: 4),
                const Text('• انخفاض الرطوبة أقل من 40% (خاصة في الأعمار الصغيرة) يؤدي لجفاف الجهاز التنفسي للطائر وزيادة مشاكل الغبار.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
                const SizedBox(height: 4),
                const Text('• التحكم في الرطوبة يتم عن طريق زيادة معدل التهوية أو استخدام التدفئة لتقليل الرطوبة النسبية.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  // ✅ 5D: BottomSheet تفاصيل الشفاطات
  void _showFanDetails(VizController ctrl, DayRecommendation? rec) {
    final fans = ctrl.config.runningFanCount;
    final total = ctrl.config.fans.length;
    final airSpeed = ctrl.config.avgAirSpeed;
    final reqVent = rec?.daySchedule.requiredVent ?? 0.0;
    final ventMode = rec?.daySchedule.ventMode ?? 'تحكم يدوي';
    final inst = rec?.daySchedule.exhaustInstruction ?? 'لا توجد تعليمات';
    
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('⚡', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            const Text('تفاصيل الشفاطات', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _detailRow('⚡ شفاطات شغالة', '$fans / $total شفاط', 'بناءً على التهوية المطلوبة وقدرة كل شفاط'),
          _detailRow('💨 سرعة هواء متوقعة', '${airSpeed.toStringAsFixed(2)} م/ث', 'بناءً على عدد الشفاطات وقدرتها ومساحة المقطع'),
          if (rec != null) _detailRow('📦 تهوية مطلوبة', '${reqVent.toStringAsFixed(0)} م³/س', 'بناءً على وزن القطيع والعمر والحرارة'),
          if (rec != null) _detailRow('📅 نمط التهوية', ventMode, 'بناءً على فرق الحرارة الخارجية/المثالية'),
          if (rec != null) _detailRow('💬 تعليمات', inst, ''),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  // ✅ BottomSheet تفاصيل الشبابيك وسيناريوهات الفتح
  void _showWindowDetails(VizController ctrl, DayRecommendation? rec) {
    final openWindowsCount = ctrl.config.windows.where((w) => w.isRunning && w.openPercent > 0).length;
    final totalWindows = widget.barn.windowCount;
    final openPercent = ctrl.config.windows.isNotEmpty 
        ? ctrl.config.windows.firstWhere((w) => w.isRunning && w.openPercent > 0, orElse: () => ctrl.config.windows.first).openPercent 
        : 0.0;
    final advice = rec?.inletAdvice ?? 'توزيع الهواء بشكل متساوي';
    
    // حسابات علمية للشبابيك
    final reqVent = rec?.daySchedule.requiredVent ?? 0.0;
    final windowArea = widget.barn.windowWidth * widget.barn.windowHeight;
    final targetAirSpeed = 4.0; // م/ث
    final requiredAreaM2 = reqVent > 0 ? (reqVent / 3600.0) / targetAirSpeed : 0.0;
    final actualOpenAreaM2 = openWindowsCount * windowArea * (openPercent / 100.0);
    final actualInletSpeed = actualOpenAreaM2 > 0 ? (reqVent / 3600.0) / actualOpenAreaM2 : 0.0;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('🪟', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            const Text('تفاصيل الشبابيك (حسابات الدخول)', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _detailRow('🪟 شبابيك مفتوحة', '$openWindowsCount / $totalWindows شباك', 'يفضل التوزيع التبادلي أو المتساوي لضمان تجانس الهواء'),
          _detailRow('📐 نسبة الفتح', '${openPercent.toStringAsFixed(1)}%', 'لضمان فتحة من 2.5 إلى 5 سم'),
          if (reqVent > 0) ...[
            _detailRow('🎯 سرعة دخول الهواء المطلوبة', '4.0 م/ث', 'لتكوين ضغط سلبي ومنع سقوط الهواء على الطيور'),
            _detailRow('📐 المساحة المفتوحة المطلوبة', '${requiredAreaM2.toStringAsFixed(2)} م²', 'لتحقيق سرعة الدخول المثالية لكمية هواء ${reqVent.toStringAsFixed(0)} م³/س'),
            _detailRow('💨 سرعة الدخول الفعلية المتوقعة', '${actualInletSpeed.toStringAsFixed(2)} م/ث', 'بناءً على عدد الشبابيك ونسبة الفتح الحالية'),
          ],
          _detailRow('💬 التوجيه الموصى به', advice, ''),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF131C2B), borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡 لماذا لم نفتح كل الشبابيك بنسبة ضئيلة؟', style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('فتح عدد محدود من الشبابيك بنسبة مقبولة (مثلاً 25% لتصل الفتحة لـ 5سم) يضمن اندفاع الهواء بقوة لتكوين ضغط سلبي كافٍ، بحيث يختلط الهواء البارد بالدافئ أعلى العنبر قبل أن يسقط على الطيور. فتح كل الشبابيك بفتحة 5% فقط سيؤدي لسقوط تيارات باردة على الطيور وضعف في تقليب الهواء.',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  // ✅ BottomSheet تفاصيل سرعة الهواء
  void _showSpeedDetails(VizController ctrl, DayRecommendation? rec) {
    final airSpeed = ctrl.config.avgAirSpeed;
    final idealSpeed = rec?.idealAirSpeed ?? 0.0;
    final speedDiff = airSpeed - idealSpeed;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('💨', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            const Text('تفاصيل سرعة الهواء', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _detailRow('💨 السرعة الحالية (محاكاة)', '${airSpeed.toStringAsFixed(2)} م/ث', 'متوسط سرعة تدفق الهواء بالمنطقة الوسطى'),
          if (rec != null) _detailRow('🎯 السرعة المثالية', '${idealSpeed.toStringAsFixed(2)} م/ث', 'بناءً على الكثافة ووزن الطيور'),
          if (rec != null) _detailRow('⚖️ الفارق', speedDiff > 0 ? '+${speedDiff.toStringAsFixed(2)} م/ث' : '${speedDiff.toStringAsFixed(2)} م/ث', speedDiff.abs() < 0.2 ? 'ممتاز' : 'يحتاج تعديل'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF131C2B), borderRadius: BorderRadius.circular(10)),
            child: const Text('السرعة تُحسب بقسمة إجمالي سحب الشفاطات على مساحة المقطع العرضي للعنبر. زيادة السرعة تُسهم في "تأثير تبريد الرياح" (Wind Chill) الذي يخفض الحرارة المحسوسة.',
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _detailRow(String label, String value, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF131C2B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1A2A3A)),
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Color(0xFF6688AA), fontSize: 11)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          ])),
          if (hint.isNotEmpty)
            Expanded(child: Text(hint, style: const TextStyle(color: Color(0xFF4A6080), fontSize: 10), textAlign: TextAlign.end)),
        ]),
      ),
    );
  }

  // ══════════════════════════════════════════
  // لوحة تحكم المحاكاة (Dashboard)
  // ══════════════════════════════════════════
  Widget _buildDashboard() {
    return Stack(
      children: [
        // ──── طبقة 1: العنبر يملأ الشاشة بالكامل ────
        Positioned.fill(
          child: Column(
            children: [
              // التحذيرات فوق العنبر (مضغوطة)
              _buildCoolingPadAgeWarning(),
              _buildFanEffectBanner(),
              _buildDiagnosticBanner(),
              // ── أزرار التحكم بالعرض (خريطة حرارية، جسيمات، توقف) ──
              VizControls(
                controller: _curCtrl,
                onChanged: () => setState(() {}),
                isPaused: _curCtrl.isPaused,
                onTogglePause: () { _curCtrl.togglePause(); setState(() {}); },
              ),
              // ── البادجات التفاعلية (حرارة، رطوبة، سرعة) ──
              _buildBadges(_curCtrl, widget.recommendation),
              // ── العنبر يأخذ باقي المساحة ──
              Expanded(child: VizCanvas(controller: _curCtrl)),
              // مسافة لإظهار جزء من شريط التحكم أسفل الشاشة
              const SizedBox(height: 80),
            ],
          ),
        ),

        // ──── طبقة 2: درج لوحة التحكم (قابل للسحب) ────
        DraggableScrollableSheet(
          initialChildSize: 0.22,
          minChildSize: 0.11,
          maxChildSize: 0.82,
          snap: true,
          snapSizes: const [0.11, 0.22, 0.55, 0.82],
          builder: (ctx, scrollCtrl) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFF0D1520),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 20, offset: Offset(0, -4))],
              ),
              child: ListView(
                controller: scrollCtrl,
                padding: EdgeInsets.zero,
                children: [
                  // ── مقبض السحب ──
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A4A5A),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // ── عنوان لوحة التحكم ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(children: [
                      const Icon(Icons.tune_rounded, color: Color(0xFF00BCD4), size: 18),
                      const SizedBox(width: 8),
                      const Text('لوحة التحكم', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('اسحب لأعلى للمزيد ↑', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 9)),
                    ]),
                  ),
                  const SizedBox(height: 6),
                  // ── لوحة التحكم الكاملة ──
                  _currentControlPanel(),
                  // ── لوحة الشفاطات ──
                  _fanPanel(_curCtrl),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ],
    );
  }


  // ✅ 5F: تحذيرات خلايا التبريد في الأعمار الصغيرة
  Widget _buildCoolingPadAgeWarning() {
    final hasCoolingPad = widget.barn.hasCoolingPad;
    final runningPad = _curCtrl.config.equipment.any((e) =>
        e.type == VizEquipType.coolingPad && e.isRunning);
    final dayNumber = widget.dayNumber;
    final avgAirSpeed = _curCtrl.config.avgAirSpeed;

    // ✅ حالة إيجابية: لا تيارات هواء مباشرة في فترة التحضين
    if (dayNumber < 7 && avgAirSpeed < 0.5 && _curCtrl.config.runningFanCount == 0) {
      return Container(
        width: double.infinity,
        color: const Color(0xFF1B5E20).withOpacity(0.85),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: const Row(children: [
          Text('✅', style: TextStyle(fontSize: 16)),
          SizedBox(width: 8),
          Expanded(child: Text(
            'ممتاز — لا تيارات هواء مباشرة في فترة التحضين (أقل من 7 أيام)',
            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
          )),
        ]),
      );
    }

    // ⚠️ خلايا تبريد مشغلة مع كتاكيت صغيرة
    if (hasCoolingPad && runningPad && dayNumber < 14) {
      return GestureDetector(
        onTap: () => _showCoolingPadWarningDetails(),
        child: Container(
          width: double.infinity,
          color: const Color(0xFFB71C1C).withOpacity(0.9),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: const Row(children: [
            Text('⚠️', style: TextStyle(fontSize: 16)),
            SizedBox(width: 8),
            Expanded(child: Text(
              'خطر: خلايا التبريد في أعمار أقل من 14 يوم! اضغط للتفاصيل',
              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
            )),
            Icon(Icons.arrow_forward_ios, size: 12, color: Colors.white70),
          ]),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _showCoolingPadWarningDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Text('⚠️', style: TextStyle(fontSize: 24)),
            SizedBox(width: 10),
            Expanded(child: Text('خلايا التبريد والكتاكيت الصغيرة', style: TextStyle(color: Colors.redAccent, fontSize: 17, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 16),
          _warningPoint('• الكتاكيت أقل من 14 يوم في طور تكوين جهاز التحكم الحراري'),
          _warningPoint('• خلايا التبريد تخفض الحرارة بشدة وترفع الرطوبة — خطير على الكتاكيت الصغيرة'),
          _warningPoint('• الكتاكيت تحتاج منطقة تحضين دافئة (إلح في منطقة التحضين)'),
          _warningPoint('• استخدم تهوية دنيا فقط — بدون خلايا تبريد قبل اليوم 14'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF1A2030), borderRadius: BorderRadius.circular(10)),
            child: const Text('💡 التوصية: أوقف خلايا التبريد حتى يوم 14 على الأقل. ركّز على ضبط التهوية ودرجة الحرارة بدلاً من التبريد.',
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _warningPoint(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
  );

  // ✅ 5E: تأثير تشغيل الشفاطات على الحرارة الداخلية
  Widget _buildFanEffectBanner() {
    final runningFans = _curCtrl.config.runningFanCount;
    if (runningFans == 0 || _curCtrl.sections.isEmpty) return const SizedBox.shrink();

    final idealTemp = widget.recommendation?.idealTemp ?? 30.0;
    final airSpeed = _curCtrl.config.avgAirSpeed;

    final effectiveTemp = _curCtrl.sections[_curCtrl.sections.length ~/ 2].effectiveTemp;

    final isGood = (effectiveTemp - idealTemp).abs() < 2.0;
    final isTooHot = effectiveTemp > idealTemp + 2;
    final color = isGood ? const Color(0xFF1B5E20) : isTooHot ? const Color(0xFFB71C1C) : const Color(0xFF1565C0);
    final icon = isGood ? '✅' : isTooHot ? '🔥' : '❄️';

    return GestureDetector(
      onTap: () => _showFeltTempDetails(idealTemp, effectiveTemp),
      child: Container(
        width: double.infinity,
        color: color.withOpacity(0.85),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(child: Text(
            'شغل $runningFans شفاط بسرعة ${airSpeed.toStringAsFixed(2)} م/ث → الحرارة المحسوسة داخلاً: ${effectiveTemp.toStringAsFixed(1)}°C (مثالي: ${idealTemp.toStringAsFixed(0)}°C) - اضغط للتفاصيل',
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
          )),
        ]),
      ),
    );
  }

  void _showFeltTempDetails(double idealTemp, double effectiveTemp) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1520),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('🌡️', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            const Expanded(child: Text('الحرارة المحسوسة (Felt Temperature)', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _detailRow('🌡️ الحرارة المثالية', '${idealTemp.toStringAsFixed(1)}°C', 'بناءً على عمر القطيع'),
          _detailRow('❄️ الحرارة المحسوسة', '${effectiveTemp.toStringAsFixed(1)}°C', 'ما يشعر به الطائر فعلياً'),
          _detailRow('💨 تأثير سرعة الهواء', 'يخفض الحرارة المحسوسة (Wind Chill)', 'كلما زادت سرعة الهواء قلّت الحرارة التي يشعر بها الطائر'),
          _detailRow('💧 تأثير الرطوبة', 'يزيد الحرارة المحسوسة', 'الرطوبة العالية تمنع التبخر الفعال'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF1A2030), borderRadius: BorderRadius.circular(10)),
            child: const Text('💡 ملاحظة: الحرارة التي تقرأها الحساسات ليست بالضرورة ما يشعر به الطائر. يجب دائماً متابعة الحرارة المحسوسة.',
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  // ══════════════════════════════════════════
  // نظام الإنذار والمستشار المباشر
  // ══════════════════════════════════════════
  Widget _buildDiagnosticBanner() {
    final sections = _curCtrl.sections;
    if (sections.isEmpty) return const SizedBox.shrink();

    final avgTemp = sections.map((s) => s.temperature).reduce((a, b) => a + b) / sections.length;
    final avgHumidity = sections.map((s) => s.humidity).reduce((a, b) => a + b) / sections.length;
    final avgPressure = sections.map((s) => s.pressure.abs()).reduce((a, b) => a + b) / sections.length;
    
    final idealTemp = widget.recommendation?.idealTemp ?? widget.outsideTemp;
    final stockingDensity = (widget.birdCount * widget.dayNumber * 0.05) / widget.barn.floorArea;

    bool highPressure = avgPressure > 35; // ضغط عالي يجهد الشفاطات
    bool deadZone = avgPressure < 5 && _curCtrl.config.runningFanCount > 0; // ضغط معدوم = شبابيك مفتوحة جداً

    final solutions = VentilationSolutions.suggestFromAnalysis(
      idealTemp: idealTemp,
      insideTemp: avgTemp,
      outsideTemp: widget.outsideTemp,
      humidity: avgHumidity,
      stockingDensity: stockingDensity,
      dayNumber: widget.dayNumber,
      hasSensorErrors: deadZone, // استخدام مناطق ميتة كمؤشر لسوء التوزيع
    );

    if (solutions.isEmpty && !highPressure && !deadZone) return const SizedBox.shrink();

    String warningText = '';
    Color bannerColor = const Color(0xFFFFB300).withOpacity(0.9);
    IconData icon = Icons.info_outline;

    if (highPressure) {
      warningText = 'خطر: الضغط الساكن مرتفع جداً (${avgPressure.toStringAsFixed(0)} Pa)! افتح الشبابيك أكثر لتجنب اختناق القطيع وإجهاد الشفاطات.';
      bannerColor = const Color(0xFFE53935).withOpacity(0.9);
      icon = Icons.warning_amber_rounded;
    } else if (deadZone) {
      warningText = 'تحذير: ضغط منخفض جداً! الهواء يسقط مباشرة على الطيور. أغلق بعض الشبابيك.';
      bannerColor = const Color(0xFFFFB300).withOpacity(0.9);
      icon = Icons.air;
    } else if (solutions.isNotEmpty) {
      warningText = '${VentilationSolutions.categoryLabels[solutions.first.category]} - اضغط لعرض إرشادات المستشار الآلي';
      if (solutions.first.severity == IssueSeverity.critical) {
        bannerColor = const Color(0xFFE53935).withOpacity(0.9);
        icon = Icons.warning_amber_rounded;
      }
    }

    return GestureDetector(
      onTap: solutions.isNotEmpty ? () => _showSolutionsDialog(solutions) : null,
      child: Container(
        width: double.infinity,
        color: bannerColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: Colors.black87, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                warningText,
                style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            if (solutions.isNotEmpty)
               const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black87),
          ],
        ),
      ),
    );
  }

  void _showSolutionsDialog(List<VentilationSolution> solutions) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A2030),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: Color(0xFFFFB300)),
                  const SizedBox(width: 8),
                  const Text('المستشار الآلي', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const Text('تحليل الإعدادات الحالية يشير إلى المخاطر التالية:', style: TextStyle(color: Color(0xFF6688AA), fontSize: 13)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: solutions.length,
                  itemBuilder: (context, index) {
                    final sol = solutions[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1520), 
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sol.severity == IssueSeverity.critical ? Colors.red.withOpacity(0.3) : const Color(0xFF2A3A4A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(VentilationSolutions.categoryLabels[sol.category] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: sol.severity == IssueSeverity.critical ? Colors.red.withOpacity(0.2) : Colors.orange.withOpacity(0.2), 
                                  borderRadius: BorderRadius.circular(4)
                                ),
                                child: Text(
                                  sol.severity == IssueSeverity.critical ? 'حرج' : 'متوسط', 
                                  style: TextStyle(color: sol.severity == IssueSeverity.critical ? Colors.redAccent : Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold)
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(sol.title, style: const TextStyle(color: Color(0xFF00BCD4), fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(sol.description, style: const TextStyle(color: Color(0xFFB0C4DE), fontSize: 12, height: 1.4)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// لوحة تحكم التهوية الحالية
  Widget _currentControlPanel() {
    final outsideTemp = _curCtrl.config.outsideTemp;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1520),
        border: Border(bottom: BorderSide(color: Color(0xFF1A2A3A))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ✅ صف 1: Slider الحرارة الخارجية
        Row(children: [
          const Text('🌡️', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          const Text('خارجية:', style: TextStyle(color: Colors.white70, fontSize: 10)),
          const SizedBox(width: 4),
          Text('${outsideTemp.toStringAsFixed(0)}°C',
            style: const TextStyle(color: Color(0xFF00BCD4), fontSize: 12, fontWeight: FontWeight.bold)),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: const Color(0xFF00BCD4),
                inactiveTrackColor: const Color(0xFF1A2A3A),
                thumbColor: const Color(0xFF00BCD4),
                overlayColor: const Color(0xFF00BCD4).withOpacity(0.15),
              ),
              child: Slider(
                value: outsideTemp.clamp(5.0, 50.0),
                min: 5, max: 50,
                divisions: 45,
                onChanged: (v) {
                  _outsideTempCtrl.text = v.toStringAsFixed(0);
                  _curCtrl.setOutsideTemp(v);
                  setState(() {});
                },
              ),
            ),
          ),
        ]),
        // ✅ صف جديد: Slider الحرارة الداخلية
        Row(children: [
          const Text('🏠', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          const Text('داخلية:', style: TextStyle(color: Colors.white70, fontSize: 10)),
          const SizedBox(width: 4),
          Text('${(_curCtrl.config.actualInsideTemp ?? outsideTemp).toStringAsFixed(0)}°C',
            style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold)),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: Colors.orangeAccent,
                inactiveTrackColor: const Color(0xFF1A2A3A),
                thumbColor: Colors.orangeAccent,
                overlayColor: Colors.orangeAccent.withOpacity(0.15),
              ),
              child: Slider(
                value: (_curCtrl.config.actualInsideTemp ?? outsideTemp).clamp(5.0, 50.0),
                min: 5, max: 50,
                divisions: 45,
                onChanged: (v) {
                  _insideTempCtrl.text = v.toStringAsFixed(0);
                  _curCtrl.setInsideTemp(v);
                  setState(() {});
                },
              ),
            ),
          ),
        ]),
        // صف 2: شبابيك مفتوحة + نسبة الفتح
        Row(children: [
          Expanded(child: _miniInput(_openWindowsCtrl, '🪟 شبابيك مفتوحة', 'عدد', (v) {
            _applyWindowSettings();
          })),
          const SizedBox(width: 6),
          Expanded(child: _miniInput(_windowOpenPctCtrl, '📐 نسبة الفتح', '%', (v) {
            _applyWindowSettings();
          })),
        ]),
        // صف جديد: خيارات الشبابيك المتقدمة
        Row(children: [
          Expanded(child: CheckboxListTile(
            title: const Text('فتح تبادلي', style: TextStyle(color: Colors.white70, fontSize: 11)),
            value: _staggeredWindows,
            dense: true,
            activeColor: const Color(0xFF00BCD4),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) { setState(() { _staggeredWindows = v ?? false; _applyWindowSettings(); }); },
          )),
          Expanded(child: CheckboxListTile(
            title: const Text('في التحضين فقط', style: TextStyle(color: Colors.white70, fontSize: 11)),
            value: _broodingZoneWindows,
            dense: true,
            activeColor: const Color(0xFF00BCD4),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) { setState(() { _broodingZoneWindows = v ?? false; _applyWindowSettings(); }); },
          )),
        ]),
        const SizedBox(height: 4),
        // صف 3: ملخص الحسابات + THI
        Wrap(spacing: 8, runSpacing: 4, children: [
          _infoBadge('💨 سرعة هواء', '${_curCtrl.config.avgAirSpeed.toStringAsFixed(2)} م/ث'),
          _infoBadge('⚡ شفاطات شغالة', '${_curCtrl.config.runningFanCount}'),
          _infoBadge('📏 ضغط', '${sections.isNotEmpty ? sections.first.pressure.toStringAsFixed(0) : "—"} Pa'),
          _infoBadge('🌡️ محسوسة', '${sections.isNotEmpty ? sections[sections.length ~/ 2].effectiveTemp.toStringAsFixed(1) : "—"}°C'),
          // ✅ مؤشر THI
          Builder(builder: (context) {
            final thi = ThermalMath.calcTHI(
              _curCtrl.config.outsideTemp,
              _curCtrl.config.outsideHumidity,
            );
            final isStress = thi > 79;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isStress ? const Color(0xFFE53935).withOpacity(0.15) : const Color(0xFF1A2030),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isStress ? const Color(0xFFE53935).withOpacity(0.5) : const Color(0xFF2A3A4A)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('🌡 THI ', style: TextStyle(
                  color: isStress ? const Color(0xFFEF9A9A) : const Color(0xFF6688AA),
                  fontSize: 9)),
                Text(thi.toStringAsFixed(0), style: TextStyle(
                  color: isStress ? const Color(0xFFEF5350) : const Color(0xFF00BCD4),
                  fontSize: 11, fontWeight: FontWeight.bold)),
              ]),
            );
          }),
        ]),
      ]),
    );
  }

  List<dynamic> get sections => _curCtrl.sections;

  /// تطبيق إعدادات الشبابيك
  void _applyWindowSettings() {
    final openPct = double.tryParse(_windowOpenPctCtrl.text) ?? 100;
    
    if (_staggeredWindows || _broodingZoneWindows) {
      _curCtrl.setStaggeredWindows(
        _staggeredWindows,
        openPct,
        broodingZoneOnly: _broodingZoneWindows,
        broodingZoneLength: widget.barn.barnLength * 0.35,
      );
    } else {
      final openCount = int.tryParse(_openWindowsCtrl.text) ?? 0;
      final windows = _curCtrl.config.windows;
      for (int i = 0; i < windows.length; i++) {
        final idx = _curCtrl.config.equipment.indexOf(windows[i]);
        if (i < openCount) {
          _curCtrl.config.equipment[idx].isRunning = true;
          _curCtrl.config.equipment[idx].openPercent = openPct.clamp(0, 100);
        } else {
          _curCtrl.config.equipment[idx].isRunning = false;
          _curCtrl.config.equipment[idx].openPercent = 0;
        }
      }
      _curCtrl.calculator.recalculate();
      setState(() {});
    }
  }

  /// لوحة الشفاطات
  Widget _fanPanel(VizController ctrl) {
    final fans = ctrl.config.fans;
    if (fans.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1520),
        border: Border(bottom: BorderSide(color: Color(0xFF1A2A3A))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const Text('⚡ ', style: TextStyle(fontSize: 12)),
            ...List.generate(fans.length, (i) {
              final fan = fans[i];
              final idx = ctrl.config.equipment.indexOf(fan);
              return Padding(
                padding: const EdgeInsets.only(left: 4),
                child: GestureDetector(
                  onTap: () { ctrl.toggleEquipment(idx); setState(() {}); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: fan.isRunning
                          ? const Color(0xFF00BCD4).withOpacity(0.2)
                          : const Color(0xFF1A2030),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: fan.isRunning
                            ? const Color(0xFF00BCD4)
                            : const Color(0xFF2A3A4A)),
                    ),
                    child: Text(fan.label,
                      style: TextStyle(
                        color: fan.isRunning
                            ? const Color(0xFF00BCD4)
                            : const Color(0xFF556677),
                        fontSize: 10, fontWeight: FontWeight.w600)),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── ويدجات مساعدة ──

  Widget _miniInput(TextEditingController ctrl, String label, String suffix, ValueChanged<String> onChanged) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF6688AA), fontSize: 9),
        suffixText: suffix,
        suffixStyle: const TextStyle(color: Color(0xFF6688AA), fontSize: 10),
        filled: true, fillColor: const Color(0xFF1A2030),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF2A3A4A))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF2A3A4A))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF00BCD4))),
      ),
    );
  }

  Widget _infoBadge(String label, String value, {bool tappable = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tappable ? const Color(0xFF1A2535) : const Color(0xFF1A2030),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tappable ? const Color(0xFF00BCD4).withOpacity(0.4) : const Color(0xFF2A3A4A)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: const TextStyle(color: Color(0xFF6688AA), fontSize: 9)),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(color: Color(0xFF00BCD4), fontSize: 11, fontWeight: FontWeight.bold)),
        if (tappable) ...[const SizedBox(width: 3), const Icon(Icons.info_outline_rounded, size: 9, color: Color(0xFF00BCD4))],
      ]),
    );
  }
}
