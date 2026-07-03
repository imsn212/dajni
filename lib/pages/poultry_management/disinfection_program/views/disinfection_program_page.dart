// disinfection_program_page.dart
// برنامج التطهير الكامل — يشرح العملية خطوة بخطوة مع حاسبات مدمجة
import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/disinfection/services/disinfection_calculator.dart';

/// برنامج التطهير — شرح تفصيلي + حاسبات
class DisinfectionProgramPage extends StatefulWidget {
  const DisinfectionProgramPage({super.key});
  @override
  State<DisinfectionProgramPage> createState() => _DisinfectionProgramPageState();
}

class _DisinfectionProgramPageState extends State<DisinfectionProgramPage> {
  int _currentStep = 0;

  // ─── بيانات الحاسبات ──────────────────
  final _areaCtrl = TextEditingController();
  final _concCtrl = TextEditingController(text: '2.5');
  bool _hasDisease = false;

  // ─── نتائج ────────────────────────────
  double? _washWater;
  double? _totalSol;
  double? _pureDis;
  double? _diluteWater;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('برنامج التطهير', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        elevation: 0, centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── المقدمة ──
          _buildIntroCard(),
          const SizedBox(height: 16),
          // ── مدخل المساحة ──
          _buildAreaInput(),
          const SizedBox(height: 16),
          // ── خطوات التطهير ──
          ..._buildAllSteps(),
          const SizedBox(height: 16),
          // ── جدول المطهرات ──
          _buildDisinfectantsTable(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  /// بطاقة المقدمة
  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFC62828), Color(0xFFE53935)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.sanitizer_rounded, color: Colors.white, size: 28),
            SizedBox(width: 10),
            Text('دليل التطهير الكامل', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          SizedBox(height: 10),
          Text(
            'هذا الدليل يشرح لك عملية التطهير خطوة بخطوة من اليوم الأول (إزالة الطيور) حتى نهاية فترة الراحة الصحية وإعادة التجهيز.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  /// إدخال مساحة العنبر
  Widget _buildAreaInput() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('أدخل مساحة العنبر لحساب الكميات تلقائياً:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _areaCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'مساحة العنبر (م²)',
                  prefixIcon: const Icon(Icons.square_foot_rounded, size: 18, color: Color(0xFFC62828)),
                  filled: true, fillColor: const Color(0xFFF8F9FA),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  labelStyle: const TextStyle(fontSize: 12),
                ),
                onChanged: (_) => _calcAll(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _concCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'تركيز المطهر (%)',
                  prefixIcon: const Icon(Icons.science_rounded, size: 18, color: Color(0xFFC62828)),
                  filled: true, fillColor: const Color(0xFFF8F9FA),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  labelStyle: const TextStyle(fontSize: 12),
                ),
                onChanged: (_) => _calcAll(),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Text('يوجد أمراض متوطنة؟', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const Spacer(),
            Switch(value: _hasDisease, activeColor: const Color(0xFFC62828), onChanged: (v) => setState(() { _hasDisease = v; _calcAll(); })),
          ]),
        ],
      ),
    );
  }

  /// حساب كل الكميات
  void _calcAll() {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final conc = double.tryParse(_concCtrl.text) ?? 2.5;
    if (area > 0) {
      setState(() {
        _washWater = DisinfectionCalculator.calcWashingWater(area);
        _totalSol = DisinfectionCalculator.calcDisinfectionSolution(area);
        _pureDis = DisinfectionCalculator.calcPureDisinfectant(_totalSol!, conc);
        _diluteWater = DisinfectionCalculator.calcWaterForDisinfection(_totalSol!, _pureDis!);
      });
    }
  }

  /// بناء كل خطوات التطهير
  List<Widget> _buildAllSteps() {
    final breakdown = DisinfectionCalculator.getDowntimeBreakdown(_hasDisease);
    final recommended = DisinfectionCalculator.getRecommendedDowntime(_hasDisease);

    final steps = [
      _StepInfo(
        day: 'اليوم 1',
        title: 'إزالة الطيور والفرشة',
        icon: Icons.delete_sweep_rounded,
        color: const Color(0xFFC62828),
        duration: '${breakdown["catch_removal"] ?? 1} يوم',
        content: [
          '• إزالة جميع الطيور من العنبر',
          '• إزالة الفرشة بالكامل والمخلفات الصلبة',
          '• تفريغ المعالف والمساقي',
          '• إزالة أي معدات قابلة للإزالة (مساقي نبل، علافات)',
          '• كنس الأرضية والجدران جافاً لإزالة الغبار',
        ],
      ),
      _StepInfo(
        day: 'اليوم 2-${1 + (breakdown["cleaning"] ?? 3)}',
        title: 'الغسيل والتنظيف',
        icon: Icons.water_rounded,
        color: const Color(0xFF1565C0),
        duration: '${breakdown["cleaning"] ?? 3} أيام',
        calcResult: _washWater != null ? 'كمية مياه الغسيل: ${_washWater!.toStringAsFixed(0)} لتر (≈ ${(_washWater! / 1000).toStringAsFixed(1)} م³)' : null,
        content: [
          '• نقع الأسطح بالماء الساخن (إن أمكن) لمدة 2-4 ساعات',
          '• الغسيل بالضغط العالي من الأعلى للأسفل',
          '• تنظيف المعالف والمساقي بالفرشاة والمنظف',
          '• غسل خطوط المياه بمحلول كلور صدمي (50-100 ppm)',
          '• تنظيف فلاتر الهواء وخلايا التبريد',
          '• المعدل: 15-25 لتر ماء لكل م² من المساحة',
        ],
      ),
      _StepInfo(
        day: 'بعد الغسيل',
        title: 'التجفيف الكامل',
        icon: Icons.wb_sunny_rounded,
        color: const Color(0xFFE65100),
        duration: '${breakdown["drying"] ?? 2} أيام',
        content: [
          '• تشغيل المراوح والتهوية الكاملة لتجفيف العنبر',
          '• التأكد من جفاف كل الأسطح — الرطوبة تُبطل مفعول المطهرات',
          '• لا تبدأ التطهير الكيميائي على أسطح رطبة',
          '⚠️ الأسطح الرطبة تقلل فعالية المطهر بنسبة تصل إلى 50%',
        ],
      ),
      _StepInfo(
        day: 'بعد التجفيف',
        title: 'التطهير الكيميائي',
        icon: Icons.sanitizer_rounded,
        color: const Color(0xFF6A1B9A),
        duration: '${breakdown["disinfection"] ?? 2} أيام',
        calcResult: _totalSol != null ? 'المحلول: ${_totalSol!.toStringAsFixed(1)} لتر | المطهر: ${_pureDis!.toStringAsFixed(2)} لتر | الماء: ${_diluteWater!.toStringAsFixed(1)} لتر' : null,
        content: [
          '• رش جميع الأسطح بمحلول المطهر (0.3-0.5 لتر/م²)',
          '• ابدأ من الأعلى (السقف) ثم الجدران ثم الأرضية',
          '• اترك المطهر لمدة التلامس المطلوبة (15-30 دقيقة)',
          '• كرر التطهير مرة ثانية بعد الجفاف (تطهير مزدوج)',
          '• يمكن استخدام التبخير (Fumigation) كخطوة إضافية',
        ],
      ),
      _StepInfo(
        day: 'الأيام المتبقية',
        title: 'فترة الراحة الصحية',
        icon: Icons.schedule_rounded,
        color: const Color(0xFF2E7D32),
        duration: '${breakdown["sanitary_rest"] ?? 13} يوم',
        content: [
          '• إغلاق العنبر تماماً وعدم دخول أي شخص',
          '• الحد الأدنى المطلق لفترة الراحة: 14 يوم',
          '• الموصى به: $recommended يوم${_hasDisease ? " (بسبب وجود أمراض متوطنة)" : ""}',
          '• كل يوم إضافي يقلل الحمل الميكروبي بشكل كبير',
          '• عند نهاية الراحة: تجهيز الفرشة الجديدة + تشغيل الهيترات',
        ],
      ),
    ];

    return steps.asMap().entries.map((entry) {
      final i = entry.key;
      final step = entry.value;
      return _buildStepCard(step, i);
    }).toList();
  }

  /// بناء بطاقة خطوة واحدة
  Widget _buildStepCard(_StepInfo step, int index) {
    final isExpanded = _currentStep == index;
    return GestureDetector(
      onTap: () => setState(() => _currentStep = isExpanded ? -1 : index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isExpanded ? step.color.withOpacity(0.4) : const Color(0xFFE0E0E0)),
          boxShadow: isExpanded ? [BoxShadow(color: step.color.withOpacity(0.08), blurRadius: 12)] : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان
            Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: step.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(step.icon, color: step.color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(step.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('${step.day} — ${step.duration}', style: TextStyle(fontSize: 11, color: step.color)),
                ]),
              ),
              Icon(isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: const Color(0xFF95A5A6)),
            ]),
            // المحتوى المفصل
            if (isExpanded) ...[
              const SizedBox(height: 12),
              if (step.calcResult != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: step.color.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: step.color.withOpacity(0.15)),
                  ),
                  child: Row(children: [
                    Icon(Icons.calculate_rounded, size: 16, color: step.color),
                    const SizedBox(width: 8),
                    Expanded(child: Text(step.calcResult!, style: TextStyle(fontSize: 12, color: step.color, fontWeight: FontWeight.w600))),
                  ]),
                ),
              ...step.content.map((line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(line, style: const TextStyle(fontSize: 13, color: Color(0xFF5D6D7E), height: 1.5)),
              )),
            ],
          ],
        ),
      ),
    );
  }

  /// جدول المطهرات الشائعة
  Widget _buildDisinfectantsTable() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.science_rounded, size: 18, color: Color(0xFFC62828)),
            SizedBox(width: 8),
            Text('مرجع المطهرات الشائعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ]),
          const SizedBox(height: 12),
          ...DisinfectionCalculator.commonDisinfectants.map((d) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              _infoLine(Icons.science_rounded, 'التخفيف: ${d['dilution']}'),
              _infoLine(Icons.timer_rounded, 'وقت التلامس: ${d['contact']}'),
              _infoLine(Icons.info_outline_rounded, d['note']!),
            ]),
          )),
        ],
      ),
    );
  }

  Widget _infoLine(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Row(children: [
      Icon(icon, size: 13, color: const Color(0xFF95A5A6)),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D)))),
    ]),
  );

  @override
  void dispose() {
    _areaCtrl.dispose(); _concCtrl.dispose();
    super.dispose();
  }
}

/// بيانات خطوة تطهير
class _StepInfo {
  final String day, title, duration;
  final IconData icon;
  final Color color;
  final List<String> content;
  final String? calcResult;
  const _StepInfo({required this.day, required this.title, required this.icon, required this.color, required this.duration, required this.content, this.calcResult});
}
