part of 'ventilation_page.dart';

class _VentAnalyticsPage extends StatelessWidget {
  final VentilationAnalysisResult r;
  const _VentAnalyticsPage({required this.r});

  static const _bg = Color(0xFF0A1628);
  static const _card = Color(0xFF111F33);
  static const _c2 = Color(0xFF1C2F48);
  static const _gr = Color(0xFF8FA3B1);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _card, foregroundColor: Colors.white, elevation: 0,
      title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('تحليل التهوية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text('نظام دعم القرار', style: TextStyle(fontSize: 10, color: Color(0xFF8FA3B1))),
      ]),
      actions: const [Padding(padding: EdgeInsets.all(12), child: Text('💨', style: TextStyle(fontSize: 22)))],
    ),
    body: ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 24), children: [
      _statusBanner(),
      const SizedBox(height: 10),
      _twoCol(_farmCard(), _circleCard()),
      const SizedBox(height: 10),
      _envSection(context),
      const SizedBox(height: 10),
      if (r.coolingPadArea != null) _coolingPadCard(),
      _compareCard(context),
      const SizedBox(height: 10),
      if (r.feedVentCorrelation != null) ...[_feedLink(), const SizedBox(height: 10)],
      _chartButton(context),
      const SizedBox(height: 10),
      _heatProductionCard(),
      const SizedBox(height: 10),
      _metricsCard(),
      const SizedBox(height: 10),
      if (r.problems.isNotEmpty) ...[_problemsCard(), const SizedBox(height: 10)],
      if (r.recommendations.isNotEmpty) _recsCard(),
    ]),
  );

  Widget _statusBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [r.statusColor.withOpacity(0.25), r.statusColor.withOpacity(0.05)]),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: r.statusColor.withOpacity(0.4)),
    ),
    child: Row(children: [
      Icon(r.status == 'good' ? Icons.check_circle_rounded : r.status == 'critical' ? Icons.error_rounded : Icons.warning_amber_rounded, color: r.statusColor, size: 22),
      const SizedBox(width: 10),
      Expanded(child: Text(
        r.status == 'good' ? 'تهوية جيدة ✅' : r.status == 'critical' ? 'حالة حرجة 🔴' : 'يحتاج انتباه ⚠️',
        style: TextStyle(color: r.statusColor, fontWeight: FontWeight.bold, fontSize: 14),
      )),
      Text('${r.score.toStringAsFixed(0)}%', style: TextStyle(color: r.statusColor, fontSize: 22, fontWeight: FontWeight.bold)),
    ]),
  );

  Widget _farmCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🏡 بيانات المزرعة'),
    const SizedBox(height: 10),
    _row2('الطيور', '${r.birdCount} طائر', 'العمر', '${r.age} يوم'),
    _row2('الحرارة', '${r.insideTemp.toStringAsFixed(0)}°C', 'نهار/ليل', '${r.outsideTempDay.toStringAsFixed(0)} / ${r.outsideTempNight.toStringAsFixed(0)}'),
    _row2('الرطوبة', '${r.humidity.toStringAsFixed(0)}%', 'الحجم', '${r.houseVolume.toStringAsFixed(0)} م³'),
    _row2('الوزن الحي', '${r.totalLiveWeight.toStringAsFixed(0)} كجم', 'المساحة', '${r.floorArea.toStringAsFixed(0)} م²'),
  ]));

  Widget _circleCard() => _box(Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    _ttl('كفاءة التهوية'),
    const SizedBox(height: 12),
    SizedBox(width: 140, height: 140,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(
          value: (r.score / 100).clamp(0.0, 1.0), strokeWidth: 10, backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation<Color>(r.statusColor),
        )),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${r.score.toStringAsFixed(0)}%', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: r.statusColor)),
          Text('التقييم الشامل', style: TextStyle(fontSize: 9, color: r.statusColor.withOpacity(0.7))),
        ]),
      ]),
    ),
    const SizedBox(height: 10),
    Text('فعلي: ${r.actualVentilation.toStringAsFixed(0)} م³/س', style: TextStyle(color: r.ventStatusColor, fontSize: 11, fontWeight: FontWeight.bold)),
    Text('مطلوب نهاراً: ${r.dayRequiredVent.toStringAsFixed(0)} م³/س', style: const TextStyle(color: _gr, fontSize: 10)),
  ]));

  Widget _envSection(BuildContext ctx) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🌿 الظروف البيئية (اضغط للحلول)'),
    const SizedBox(height: 10),
    Row(children: [
      Expanded(child: GestureDetector(onTap: () => _showTempSolutions(ctx), child: _eCard('🌡️', 'الحرارة الجافة', '${r.insideTemp.toStringAsFixed(1)}°C', r.tempStatus, r.tempColor))),
      const SizedBox(width: 8),
      Expanded(child: GestureDetector(onTap: () => _showEffectiveTempSolutions(ctx), child: _eCard('🤒', 'الحرارة المحسوسة', '${r.effectiveTemp.toStringAsFixed(1)}°C', r.effectiveTempStatus, r.effectiveTempColor))),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: GestureDetector(onTap: () => _showHumidSolutions(ctx), child: _eCard('💧', 'الرطوبة', '${r.humidity.toStringAsFixed(0)}%', r.humidStatus, r.humidColor))),
      const SizedBox(width: 8),
      Expanded(child: GestureDetector(onTap: () => _showAirSpeedSolutions(ctx), child: _eCard('💨', 'سرعة الهواء', '${r.airSpeedMs.toStringAsFixed(2)} م/ث', r.airSpeedStatus, r.airSpeedColor))),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: GestureDetector(onTap: () => _showACHSolutions(ctx), child: _eCard('🔄', 'تغيير الهواء/ساعة', '${r.ach.toStringAsFixed(0)} مرة', r.achStatus, r.achColor))),
      const SizedBox(width: 8),
      Expanded(child: GestureDetector(onTap: () => _showDensitySolutions(ctx), child: _eCard('🐔', 'كثافة التسكين', '${r.stockingDensity.toStringAsFixed(1)} كجم/م²', r.densityStatus, r.densityColor))),
    ]),
    if (r.inletArea != null) ...[
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: GestureDetector(onTap: () => _showInletSimulation(ctx), child: _eCard('🪟', 'الفتحات', '${r.inletAirSpeed?.toStringAsFixed(1)} م/ث', r.inletStatus ?? '—', r.inletColor ?? _gr))),
        const SizedBox(width: 8),
        Expanded(child: Container()),
      ]),
    ]
  ]));

  void _showDensitySolutions(BuildContext ctx) {
    showModalBottomSheet(context: ctx, isScrollControlled: true, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(ctx).size.height * 0.7,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('مؤشر كثافة التسكين (كجم/م²)', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text('دليل سلالة Ross 308 - تطور الكثافة على مساحة ${r.floorArea.toStringAsFixed(0)} م²', style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 20),
        Expanded(child: ListView.builder(
          itemCount: 35,
          itemBuilder: (ctx, idx) {
            final day = idx + 1;
            final weightKg = BreedGuide.of(BreedType.ross308).bodyWeightAt(day) / 1000.0;
            final density = (r.birdCount * weightKg) / r.floorArea;
            Color rowColor = density <= 28 ? Colors.green : density <= 35 ? Colors.greenAccent : density <= 39 ? Colors.orange : Colors.red;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('عمر $day يوم', style: TextStyle(color: day == r.age ? Colors.white : Colors.white54, fontWeight: day == r.age ? FontWeight.bold : FontWeight.normal)),
                  Text('${(weightKg * 1000).toStringAsFixed(0)} جم', style: const TextStyle(color: Colors.white54)),
                  Text('${density.toStringAsFixed(1)} كجم/م²', style: TextStyle(color: rowColor, fontWeight: day == r.age ? FontWeight.bold : FontWeight.normal)),
                ],
              ),
            );
          },
        )),
      ]),
    ));
  }

  void _showEffectiveTempSolutions(BuildContext ctx) {
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الحرارة المحسوسة للطائر: ${r.effectiveTemp.toStringAsFixed(1)}°C (المثالي: ${r.idealTemp.toStringAsFixed(1)}°C)', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (r.effectiveTemp - r.idealTemp > 2.5) ...[
        _sol('💨', 'زد سرعة الهواء (تأثير التبريد)', 'زيادة عدد المراوح (الشفاطات) يرفع سرعة الهواء مما يخفض حرارة الطائر المحسوسة فوراً دون تغيير حرارة الترمومتر.'),
        _sol('❄️', 'شغّل خلايا التبريد بحذر', 'خفض الحرارة الجافة باستخدام التبريد يقلل الحرارة المحسوسة بشرط ألا تتجاوز الرطوبة 75%.'),
        _sol('💧', 'راقب الرطوبة', 'الرطوبة العالية تمنع الطائر من تبريد نفسه (اللهاث)، كل زيادة 10% رطوبة ترفع الإحساس بالحرارة درجة مئوية.'),
      ] else if (r.effectiveTemp - r.idealTemp < -2.5) ...[
        _sol('🚫', 'أوقف التيارات الهوائية الباردة', 'سرعة الهواء تسبب تأثير تبريد زائد (Wind Chill). قلل عدد المراوح أو سرعة الهواء.'),
        _sol('🪟', 'تحكم في الفتحات', 'وجه الفتحات للأعلى لتسخين الهواء البارد قبل أن يسقط على الطيور.'),
        _sol('🔥', 'ارفع حرارة التدفئة', 'لتعويض الفقد الحراري إذا لزم الأمر.'),
      ] else ...[
        const Text('✅ الحرارة المحسوسة ممتازة ومناسبة جداً للطائر', style: TextStyle(color: Colors.green)),
      ],
      const SizedBox(height: 20),
    ])));
  }

  Widget _eCard(String em, String lbl, String val, String status, Color clr) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(em, style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 6),
      Text(lbl, style: const TextStyle(fontSize: 11, color: _gr)),
      const SizedBox(height: 2),
      Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      const SizedBox(height: 2),
      Text(status, style: TextStyle(fontSize: 10, color: clr, fontWeight: FontWeight.w600)),
    ]),
  );

  void _showTempSolutions(BuildContext ctx) {
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الحرارة: ${r.insideTemp.toStringAsFixed(1)}°C (المثالي: ${r.idealTemp.toStringAsFixed(1)}°C)', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (r.heatStress) ...[
        _sol('💨', 'زوّد التهوية', 'ارفع معدل التغيير (ACH) وسرعة الهواء لزيادة التبريد'),
        _sol('❄️', 'شغّل خلايا التبريد', 'إذا كانت الرطوبة أقل من 75%'),
        _sol('👥', 'قلل الكثافة', 'في الحالات الشديدة لتقليل الحرارة الناتجة من الطيور'),
      ] else if (r.coldStress) ...[
        _sol('🔥', 'شغّل التدفئة', 'أنت بحاجة إلى تعويض الفقد الحراري'),
        _sol('🔻', 'قلل التهوية', 'اضبطها على الحد الأدنى لتوفير الأكسجين فقط'),
      ] else ...[
        const Text('✅ الحرارة مثالية، استمر على نفس الإعدادات', style: TextStyle(color: Colors.green)),
      ],
      const SizedBox(height: 20),
    ])));
  }

  void _showHumidSolutions(BuildContext ctx) {
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الرطوبة: ${r.humidity.toStringAsFixed(0)}% (المثالي: 50% - 70%)', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (r.humidity > 70) ...[
        _sol('💨', 'زوّد التهوية الدنيا', 'للتخلص من الرطوبة الزائدة المتراكمة في العنبر'),
        _sol('🔥', 'شغّل التدفئة', 'رفع الحرارة قليلاً يساعد الهواء على حمل رطوبة أكثر وسحبها خارجاً'),
        _sol('💧', 'افحص المساقي', 'تأكد من عدم وجود تسريب للمياه في الفرشة'),
      ] else if (r.humidity < 40) ...[
        _sol('❄️', 'استخدم خلايا التبريد', 'لتزويد الهواء بالرطوبة الناقصة (إذا سمحت الحرارة)'),
        _sol('💧', 'رش رذاذ ماء', 'في الأجواء الحارة والجافة جداً لزيادة الرطوبة وتقليل الجفاف'),
      ] else ...[
        const Text('✅ الرطوبة مثالية، استمر على نفس الإعدادات', style: TextStyle(color: Colors.green)),
      ],
      const SizedBox(height: 20),
    ])));
  }

  void _showAirSpeedSolutions(BuildContext ctx) {
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('سرعة الهواء: ${r.airSpeedMs.toStringAsFixed(2)} م/ث', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (r.airSpeedColor == Colors.red || r.airSpeedColor == Colors.orange) ...[
        if (r.airSpeedMs > 2.5 && r.age <= 21)
          _sol('🚫', 'تيارات باردة (Draft)', 'سرعة الهواء عالية جداً بالنسبة لعمر الطيور، قلل المراوح أو افتح الفتحات أكثر.'),
        if (r.airSpeedMs < 1.0 && r.outsideTempDay > 25)
          _sol('🌀', 'سرعة بطيئة في الحر', 'لا يوجد تأثير تبريد (Wind chill). شغّل وضع النفق (Tunnel) وأغلق الفتحات الجانبية.'),
        _sol('🧹', 'صيانة المراوح', 'قد تكون المراوح غير نظيفة أو السيور مرخية مما يقلل سرعة الهواء المتولدة.'),
      ] else ...[
        const Text('✅ سرعة الهواء مناسبة لعمر الطيور والظروف الحالية', style: TextStyle(color: Colors.green)),
      ],
      const SizedBox(height: 20),
    ])));
  }

  void _showACHSolutions(BuildContext ctx) {
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('تغيير الهواء: ${r.ach.toStringAsFixed(0)} مرة/ساعة', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (r.achColor == Colors.red || r.achColor == Colors.orange) ...[
        if (r.outsideTempDay > 25 && r.ach < 45)
          _sol('💨', 'تغيير هواء بطيء للحر', 'في الصيف تحتاج تغيير هواء العنبر بالكامل مرة كل دقيقة (ACH 60). شغّل مراوح أكثر!'),
        if (r.outsideTempDay <= 15 && r.ach > 20)
          _sol('❄️', 'تغيير هواء سريع للبرد', 'تغيير الهواء سريع جداً ويهدر طاقة التدفئة. اعتمد على دورات زمنية قصيرة (Timer).'),
        _sol('⚠️', 'تنبيه', 'يجب ربط معدل تغيير الهواء مع سرعة الهواء المطلوبة.'),
      ] else ...[
        const Text('✅ معدل تغيير الهواء مثالي للوضع الحالي', style: TextStyle(color: Colors.green)),
      ],
      const SizedBox(height: 20),
    ])));
  }

  void _showInletSimulation(BuildContext ctx) {
    if (r.inletArea == null) return;
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('محاكاة فتحات التهوية (What If)', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text('كمية الهواء الحالية: ${r.actualVentilation.toStringAsFixed(0)} م³/س', style: const TextStyle(color: _gr, fontSize: 12)),
      const SizedBox(height: 16),
      _inletSimRow('100%', r.inletArea!),
      _inletSimRow('75%', r.inletArea! * 0.75),
      _inletSimRow('50%', r.inletArea! * 0.50),
      _inletSimRow('25%', r.inletArea! * 0.25),
      const SizedBox(height: 20),
    ])));
  }

  Widget _inletSimRow(String pct, double area) {
    final speed = VentilationCalculator.calcInletAirSpeed(r.actualVentilation, area);
    final isGood = speed >= 2.0 && speed <= 5.0;
    return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)), child: Row(children: [
      Text('فتح $pct', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      const Spacer(),
      Text('${speed.toStringAsFixed(1)} م/ث', style: TextStyle(color: isGood ? Colors.green : Colors.orange, fontWeight: FontWeight.bold, fontSize: 14)),
      const SizedBox(width: 10),
      Icon(isGood ? Icons.check_circle : Icons.warning, color: isGood ? Colors.green : Colors.orange, size: 16),
    ]));
  }

  Widget _sol(String em, String t, String d) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [Text(em, style: const TextStyle(fontSize: 20)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(d, style: const TextStyle(color: _gr, fontSize: 12))]))]));

  Widget _coolingPadCard() => Column(children: [
    _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ttl('❄️ خلايا التبريد'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _statBox('المساحة الكلية', '${r.coolingPadArea!.toStringAsFixed(1)} م²', r.coolingPadColor ?? _gr)),
        const SizedBox(width: 8),
        Expanded(child: _statBox('الحالة', r.coolingPadStatus ?? '', r.coolingPadColor ?? _gr)),
      ]),
      if (r.coolingRecommendation != null) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.withOpacity(0.3))),
          child: Row(children: [
            const Icon(Icons.timer_rounded, color: Colors.blue, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('توصية التشغيل بناءً على الرطوبة:', style: TextStyle(fontSize: 10, color: Colors.blue)),
              const SizedBox(height: 4),
              Text(r.coolingRecommendation!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
            ])),
          ]),
        ),
      ]
    ])),
    const SizedBox(height: 10),
  ]);

  Widget _compareCard(BuildContext ctx) {
    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ttl('💨 تحليل التهوية (مقارنة)'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _statBox('تهوية فعلية', r.actualVentilation.toStringAsFixed(0), r.ventStatusColor)),
        const SizedBox(width: 8),
        Expanded(child: GestureDetector(
          onTap: () => _showFanDetails(ctx, 'تهوية دنيا قياسية', r.requiredMinVent, r.fansRequiredMin, 'تستخدم للأعمار الصغيرة أو في الطقس البارد جداً للحفاظ على جودة الهواء وإزالة الرطوبة والأمونيا دون إحداث تيارات باردة (Draft).'),
          child: _statBox('دنيا قياسية', r.requiredMinVent.toStringAsFixed(0), Colors.indigo.shade300, sub: '${r.fansRequiredMin.toStringAsFixed(1)} مروحة')
        )),
        const SizedBox(width: 8),
        Expanded(child: GestureDetector(
          onTap: () => _showFanDetails(ctx, 'تهوية قصوى قياسية', r.requiredMaxVent, r.fansRequiredMax, 'تستخدم في الطقس الحار جداً للوصول لسرعة الهواء النفقية المطلوبة وتبريد الطيور بكفاءة.'),
          child: _statBox('قصوى قياسية', r.requiredMaxVent.toStringAsFixed(0), Colors.orange, sub: '${r.fansRequiredMax.toStringAsFixed(1)} مروحة')
        )),
      ]),
      const SizedBox(height: 10),
      Center(child: Text(r.ventStatusLabel, style: TextStyle(color: r.ventStatusColor, fontWeight: FontWeight.bold, fontSize: 13))),
    ]));
  }

  void _showFanDetails(BuildContext ctx, String title, double m3h, double fans, String desc) {
    showModalBottomSheet(context: ctx, backgroundColor: _bg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      const SizedBox(height: 20),
      _row2('التهوية المطلوبة:', '${m3h.toStringAsFixed(0)} م³/س', 'المراوح المطلوبة:', '${fans.toStringAsFixed(2)} مروحة'),
      const SizedBox(height: 15),
      if (fans < 1.0)
        Text('💡 تلميح: تحتاج أقل من مروحة واحدة. استخدم "مؤقت (Timer)" لتشغيل مروحة واحدة بنسبة ${(fans * 100).toStringAsFixed(0)}% من الوقت.', style: const TextStyle(color: Colors.amber))
      else
        Text('💡 تلميح: ستحتاج لتشغيل ${fans.floor()} مراوح بشكل دائم ومروحة إضافية بنسبة ${((fans - fans.floor()) * 100).toStringAsFixed(0)}% على مؤقت (Timer).', style: const TextStyle(color: Colors.amber)),
      const SizedBox(height: 20),
    ])));
  }

  Widget _statBox(String lbl, String val, Color clr, {String? sub}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: clr), textAlign: TextAlign.center),
      const SizedBox(height: 3),
      Text(lbl, style: const TextStyle(fontSize: 10, color: _gr), textAlign: TextAlign.center),
      if (sub != null) ...[
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(fontSize: 10, color: Colors.amber), textAlign: TextAlign.center),
      ]
    ]),
  );

  Widget _feedLink() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🌾 ربط التهوية بالعلف'),
    const SizedBox(height: 8),
    if (r.expectedFeedKg != null) Row(children: [
      Expanded(child: _statBox('متوقع', '${r.expectedFeedKg!.toStringAsFixed(0)} كجم', _gr)),
      const SizedBox(width: 8),
      Expanded(child: _statBox('فعلي', '${r.actualFeedKg?.toStringAsFixed(0) ?? "—"} كجم', r.feedCorrelationColor ?? _gr)),
      const SizedBox(width: 8),
      Expanded(child: _statBox('أداء', '${r.feedPerformance?.toStringAsFixed(0) ?? "—"}%', r.feedCorrelationColor ?? _gr)),
    ]),
    const SizedBox(height: 8),
    Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: (r.feedCorrelationColor ?? _gr).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(r.feedVentCorrelation ?? '', style: TextStyle(fontSize: 12, color: r.feedCorrelationColor ?? _gr, height: 1.5)),
    ),
  ]));

  Widget _heatProductionCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🔥 إنتاج الحرارة للطيور'),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: _statBox('إنتاج الطائر الواحد', (r.totalHeatProductionW / (r.birdCount > 0 ? r.birdCount : 1)).toStringAsFixed(1), Colors.orange, sub: 'وات/طائر')),
      const SizedBox(width: 8),
      Expanded(child: _statBox('إجمالي الطاقة الحرارية', '${(r.totalHeatProductionW / 1000).toStringAsFixed(2)} kW', Colors.orange, sub: 'الكلي (كيلوواط)')),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: _statBox('كمية الحرارة/ساعة', (r.totalHeatProductionKcal).toStringAsFixed(0), Colors.orange, sub: 'كيلو كالوري/ساعة')),
      const SizedBox(width: 8),
      Expanded(child: _statBox('كمية الحرارة/دقيقة', (r.totalHeatProductionKcal / 60).toStringAsFixed(0), Colors.orange, sub: 'كيلو كالوري/دقيقة')),
    ]),
  ]));

  Widget _chartButton(BuildContext ctx) => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📈 منحنى التهوية'),
    const SizedBox(height: 6),
    const Text('اضغط لفتح الرسم البياني', style: TextStyle(color: _gr, fontSize: 9)),
    const SizedBox(height: 14),
    GestureDetector(
      onTap: () => _showChartSheet(ctx),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [const Color(0xFF00838F).withOpacity(0.22), const Color(0xFF00838F).withOpacity(0.06)]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF00838F).withOpacity(0.4)),
        ),
        child: Row(children: [
          const Icon(Icons.show_chart_rounded, color: Color(0xFF00838F), size: 20),
          const SizedBox(width: 10),
          const Expanded(child: Text('التهوية المطلوبة vs الفعلية', style: TextStyle(color: Color(0xFF00838F), fontSize: 13, fontWeight: FontWeight.bold))),
          Icon(Icons.open_in_new_rounded, color: const Color(0xFF00838F).withOpacity(0.5), size: 14),
        ]),
      ),
    ),
  ]));

  void _showChartSheet(BuildContext ctx) {
    showModalBottomSheet(context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.90, minChildSize: 0.6, maxChildSize: 0.95,
        builder: (_, sc) => Container(
          decoration: const BoxDecoration(color: _bg, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
          child: Column(children: [
            Center(child: Container(margin: const EdgeInsets.only(top: 10), width: 36, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: Row(children: [
              const Text('💨 التهوية المطلوبة vs الفعلية', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
              const Spacer(),
              _leg(Colors.green, 'أدنى'), const SizedBox(width: 8),
              _leg(Colors.orange, 'أقصى'), const SizedBox(width: 8),
              _leg(Colors.cyan, 'فعلي'),
            ])),
            Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
              child: InteractiveViewer(panEnabled: true, scaleEnabled: true, minScale: 0.7, maxScale: 6.0, boundaryMargin: const EdgeInsets.all(60), child: _chart()),
            )),
          ]),
        ),
      ),
    );
  }

  Widget _chart() {
    if (r.ventMinChart.isEmpty) return const Center(child: Text('لا توجد بيانات', style: TextStyle(color: _gr)));
    final maxY = r.ventMaxChart.last.y * 1.2;
    return LineChart(LineChartData(
      minX: 0.5, maxX: 36, minY: 0, maxY: maxY, backgroundColor: _bg, clipData: const FlClipData.all(),
      gridData: FlGridData(show: true, horizontalInterval: (maxY / 5).ceilToDouble(),
        getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withOpacity(0.06), strokeWidth: 1),
        getDrawingVerticalLine: (_) => FlLine(color: Colors.white.withOpacity(0.06), strokeWidth: 1),
      ),
      borderData: FlBorderData(show: true, border: Border.all(color: Colors.white.withOpacity(0.12))),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 26, interval: 7,
          getTitlesWidget: (v, _) => Padding(padding: const EdgeInsets.only(top: 4), child: Text('${v.toInt()}', style: const TextStyle(color: _gr, fontSize: 10))))),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 50, interval: (maxY / 5).ceilToDouble(),
          getTitlesWidget: (v, _) => v == 0 ? const SizedBox.shrink() : Text(v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0), style: const TextStyle(color: _gr, fontSize: 9)))),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      extraLinesData: ExtraLinesData(verticalLines: [
        VerticalLine(x: r.age.toDouble(), color: Colors.white30, strokeWidth: 1.5, dashArray: [5, 4],
          label: VerticalLineLabel(show: true, alignment: Alignment.topRight, labelResolver: (_) => ' يوم ${r.age} ',
            style: const TextStyle(color: Colors.white60, fontSize: 9, backgroundColor: _bg))),
      ]),
      lineBarsData: [
        LineChartBarData(spots: r.ventMinChart, color: Colors.green, isCurved: true, barWidth: 2, dotData: const FlDotData(show: false), belowBarData: BarAreaData(show: true, color: Colors.green.withOpacity(0.08))),
        LineChartBarData(spots: r.ventMaxChart, color: Colors.orange, isCurved: true, barWidth: 2, dotData: const FlDotData(show: false)),
        LineChartBarData(spots: r.ventActualLine, color: Colors.cyan, isCurved: false, barWidth: 2.5, dashArray: [6, 4], dotData: const FlDotData(show: false)),
      ],
    ));
  }

  Widget _leg(Color c, String lbl) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 14, height: 3, color: c), const SizedBox(width: 4), Text(lbl, style: const TextStyle(fontSize: 9, color: _gr))]);

  Widget _metricsCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📊 مؤشرات رئيسية (دليل السلالة)'),
    const SizedBox(height: 12),
    _mRow(Icons.apps_rounded, r.densityColor, 'كثافة التسكين الحالية', 'الحد الأقصى 39 كجم/م²', '${r.stockingDensity.toStringAsFixed(1)} كجم/م²'),
    _mRow(Icons.straighten_rounded, r.airSpeedColor, 'سرعة الهواء الحالية', '${VentilationCalculator.getIdealAirSpeed(r.age).toStringAsFixed(1)} م/ث (مثالي)', '${r.airSpeedMs.toStringAsFixed(2)} م/ث (فعلي)'),
    _mRow(Icons.air_rounded, r.ventStatusColor, 'التهوية الفعلية', '', '${r.actualVentilation.toStringAsFixed(0)} م³/س'),
    _mRow(Icons.arrow_upward_rounded, Colors.orange, 'التهوية القصوى القياسية', '', '${r.requiredMaxVent.toStringAsFixed(0)} م³/س'),
    _mRow(Icons.arrow_downward_rounded, Colors.indigo.shade300, 'التهوية الدنيا القياسية', '', '${r.requiredMinVent.toStringAsFixed(0)} م³/س'),
    _mRow(Icons.loop_rounded, r.achColor, 'تغيير الهواء ACH', '40–60 (مثالي نهاراً)', '${r.ach.toStringAsFixed(0)}/ساعة'),
    if (r.heatingDeficit != null) _mRow(Icons.local_fire_department_rounded, Colors.orange, 'احتياج تدفئة', '', '${r.heatingDeficit!.toStringAsFixed(1)} كيلوواط'),
  ]));

  Widget _mRow(IconData icon, Color clr, String lbl, String std, String actual) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      Icon(icon, color: clr, size: 18), const SizedBox(width: 10),
      Expanded(child: Text(lbl, style: const TextStyle(color: _gr, fontSize: 11))),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (std.isNotEmpty) Row(children: [const Text('قياسي: ', style: TextStyle(color: _gr, fontSize: 9)), Text(std, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))]),
        if (actual.isNotEmpty) Row(children: [const Text('فعلي: ', style: TextStyle(color: _gr, fontSize: 9)), Text(actual, style: TextStyle(color: clr, fontSize: 11, fontWeight: FontWeight.bold))]),
      ]),
    ]),
  );

  Widget _problemsCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('⚠️ المشاكل المكتشفة'),
    const SizedBox(height: 8),
    ...r.problems.map((p) => Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: Colors.red.shade300, width: 3))),
      child: Text(p, style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.white70)),
    )),
  ]));

  Widget _recsCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('💡 توصيات التحسين'),
    const SizedBox(height: 8),
    ...List.generate(r.recommendations.length, (i) => Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: r.statusColor, width: 3))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${i + 1}', style: TextStyle(color: r.statusColor, fontWeight: FontWeight.bold, fontSize: 13)),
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
}
