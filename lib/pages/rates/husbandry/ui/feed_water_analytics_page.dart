// feed_water_analytics_page.dart
part of 'husbandry_page.dart';

class _FeedWaterAnalyticsPage extends StatefulWidget {
  final _FarmAnalysisResult r;
  final int count;
  final int age;
  final double temp;
  const _FeedWaterAnalyticsPage({required this.r,required this.count,required this.age,required this.temp});
  @override State<_FeedWaterAnalyticsPage> createState() => _FeedWaterAnalyticsPageState();
}

class _FeedWaterAnalyticsPageState extends State<_FeedWaterAnalyticsPage> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  _FarmAnalysisResult get r => widget.r;
  int    get age   => widget.age;
  int    get count => widget.count;
  double get temp  => widget.temp;

  static const _bg   = Color(0xFF0A1628);
  static const _card = Color(0xFF111F33);
  static const _c2   = Color(0xFF1C2F48);
  static const _gr   = Color(0xFF8FA3B1);

  @override void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  @override void dispose()   { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _card, foregroundColor: Colors.white, elevation: 0,
      title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('تحليل العلف والمياه', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text('نظام دعم القرار', style: TextStyle(fontSize: 10, color: Color(0xFF8FA3B1))),
      ]),
      actions: const [Padding(padding: EdgeInsets.all(12), child: Text('🐔', style: TextStyle(fontSize: 22)))],
    ),
    body: ListView(padding: const EdgeInsets.fromLTRB(12,12,12,24), children: [
      _statusBanner(),
      const SizedBox(height: 10),
      _twoCol(_farmCard(), _circleCard()),
      const SizedBox(height: 10),
      _envSection(),
      const SizedBox(height: 10),
      if (r.actualFeed != null) ...[_compareCard(), const SizedBox(height: 10)],
      _chartButtons(),
      const SizedBox(height: 10),
      _metricsCard(),
      const SizedBox(height: 10),
      if (r.recommendations.isNotEmpty) _recsCard(),
    ]),
  );

  // ── Status banner ─────────────────────────────────
  Widget _statusBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [r.statusColor.withOpacity(0.25), r.statusColor.withOpacity(0.05)]),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: r.statusColor.withOpacity(0.4)),
    ),
    child: Row(children: [
      Icon(_statusIcon(), color: r.statusColor, size: 22),
      const SizedBox(width: 10),
      Expanded(child: Text(_statusWord(), style: TextStyle(color: r.statusColor, fontWeight: FontWeight.bold, fontSize: 14))),
      if (r.performance != null)
        Text('${r.performance!.toStringAsFixed(0)}%', style: TextStyle(color: r.statusColor, fontSize: 22, fontWeight: FontWeight.bold)),
    ]),
  );

  IconData _statusIcon() => r.status == 'good' ? Icons.check_circle_rounded : r.status == 'critical' ? Icons.error_rounded : Icons.warning_amber_rounded;
  String   _statusWord() => r.status == 'good' ? 'أداء جيد ✅' : r.status == 'critical' ? 'حالة حرجة 🔴' : 'يحتاج انتباه ⚠️';

  // ── Farm data card ────────────────────────────────
  Widget _farmCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('🏡 بيانات المزرعة'),
    const SizedBox(height: 10),
    _row2('الطيور',     '$count طائر',
          'العمر',      '$age يوم'),
    _row2('الحرارة',   '${temp.toStringAsFixed(0)}°C',
          'الرطوبة',   r.humidity != null ? '${r.humidity!.toStringAsFixed(0)}%' : '—'),
    if (r.density != null)
      _row2('الكثافة', '${r.density!.toStringAsFixed(1)} ط/م²',
            'التهوية',  r.ventilationM3h != null ? '${r.ventilationM3h!.toStringAsFixed(0)} م³/س' : '—'),
    if (r.totalLiveWeight != null)
      _row2('الوزن الحي', '${r.totalLiveWeight!.toStringAsFixed(0)} كجم',
            'وزن/كجم',   r.ventPerKg != null ? '${r.ventPerKg!.toStringAsFixed(1)} م³/س' : '—'),
  ]));

  // ── Performance circle ────────────────────────────
  Widget _circleCard() => _box(Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    _ttl('الأداء'),
    const SizedBox(height: 12),
    SizedBox(width: 140, height: 140,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(
          value: ((r.performance ?? 100) / 100).clamp(0.0, 1.2),
          strokeWidth: 10, backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation<Color>(r.statusColor),
        )),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${(r.performance ?? 100).toStringAsFixed(0)}%',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: r.statusColor)),
          Text('أداء المزرعة', style: TextStyle(fontSize: 9, color: r.statusColor.withOpacity(0.7))),
        ]),
      ]),
    ),
    const SizedBox(height: 10),
    Text('متوقع: ${r.expectedFeed.toStringAsFixed(0)} كجم', style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
    if (r.actualFeed != null)
      Text('فعلي: ${r.actualFeed!.toStringAsFixed(0)} كجم', style: TextStyle(color: r.statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
  ]));

  // ── Environmental section ─────────────────────────
  Widget _envSection() {
    final idealTemp = HusbandryCalculator.getIdealTemperature(r.breed, age);
    final tDiff = temp - idealTemp;
    final tStatus = tDiff.abs() <= 2 ? 'مثالية ✓' : tDiff > 0 ? '+${tDiff.toStringAsFixed(0)}° عن المثالي' : '${tDiff.toStringAsFixed(0)}° عن المثالي';
    final tColor  = tDiff.abs() <= 2 ? Colors.green : tDiff.abs() <= 4 ? Colors.orange : Colors.red;
    final hum = r.humidity;
    final hStatus = hum == null ? '—' : hum > 75 ? 'مرتفعة' : hum < 45 ? 'منخفضة' : 'مناسبة';
    final hColor  = hum == null ? _gr : hum > 75 || hum < 45 ? Colors.orange : Colors.green;
    final den = r.density;
    final dStatus = den == null ? '—' : den > 33 ? 'عالية ⚠️' : den > 28 ? 'مقبولة' : 'مناسبة';
    final dColor  = den == null ? _gr : den > 33 ? Colors.red : den > 28 ? Colors.orange : Colors.green;
    final vent = r.ventilationM3h;
    final vColor  = r.ventColor ?? _gr;
    final vStatus = r.ventStatus ?? '—';

    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _ttl('🌿 الظروف البيئية'),
        Text('مثالي للعمر $age يوم: ${idealTemp.toStringAsFixed(0)}°C', style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        _eCard('🌡️', 'الحرارة', '${temp.toStringAsFixed(0)}°C', tStatus, tColor, () => _showTempSheet(context)),
        const SizedBox(width: 8),
        _eCard('💧', 'الرطوبة', hum != null ? '${hum.toStringAsFixed(0)}%' : '—', hStatus, hColor, () => _showHumSheet(context)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        _eCard('💨', 'التهوية', vent != null ? '${vent.toStringAsFixed(0)} م³/س' : '—', vStatus, vColor, () => _showVentSheet(context)),
        const SizedBox(width: 8),
        _eDensityCard(den, dStatus, dColor),
      ]),
      const SizedBox(height: 6),
      const Text('اضغط على البطاقة لعرض الجداول القياسية', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 9)),
    ]));
  }

  Widget _eCard(String em, String lbl, String val, String status, Color clr, VoidCallback? onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _c2, borderRadius: BorderRadius.circular(12),
          border: onTap != null ? Border.all(color: clr.withOpacity(0.3), width: 1) : null,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(em, style: const TextStyle(fontSize: 20)),
            const Spacer(),
            if (onTap != null) Icon(Icons.info_outline_rounded, color: clr.withOpacity(0.6), size: 14),
          ]),
          const SizedBox(height: 6),
          Text(lbl,    style: const TextStyle(fontSize: 11, color: Color(0xFF8FA3B1))),
          const SizedBox(height: 2),
          Text(val,    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(status, style: TextStyle(fontSize: 10, color: clr, fontWeight: FontWeight.w600)),
        ]),
      ),
    ),
  );

  Widget _eDensityCard(double? den, String dStatus, Color dColor) {
    final wDen = den != null ? den * (BreedGuide.of(r.breed).bodyWeightAt(age) / 1000.0) : null;
    final val  = den != null
        ? '${den.toStringAsFixed(1)} ط/م²${wDen != null ? "\n${wDen.toStringAsFixed(1)} كجم/م²" : ""}'
        : '—';
    return Expanded(
      child: GestureDetector(
        onTap: den != null ? () => _showDensitySheet(context) : null,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _c2, borderRadius: BorderRadius.circular(12),
            border: den != null ? Border.all(color: dColor.withOpacity(0.3)) : null,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('👥', style: TextStyle(fontSize: 20)),
              const Spacer(),
              if (den != null) Icon(Icons.info_outline_rounded, color: dColor.withOpacity(0.6), size: 14),
            ]),
            const SizedBox(height: 6),
            const Text('الكثافة', style: TextStyle(fontSize: 11, color: Color(0xFF8FA3B1))),
            const SizedBox(height: 2),
            Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 2),
            Text(dStatus, style: TextStyle(fontSize: 10, color: dColor, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  // جدول الكثافة بالوزن — ملون حسب كثافة الوزن
  void _showDensitySheet(BuildContext ctx) {
    final area = r.density != null ? count / r.density! : null;
    if (area == null) return;
    _showBeautifulSheet(ctx, '👥 كثافة التسكين', [
      DataColumn(label: Text('العمر',           style: _hStyle())),
      DataColumn(label: Text('وزن/ط (جر)',       style: _hStyle())),
      DataColumn(label: Text('كث عدد (ط/م²)', style: _hStyle())),
      DataColumn(label: Text('كث وزن (كج/م²)', style: _hStyle())),
      DataColumn(label: Text('الحالة',           style: _hStyle())),
    ], List.generate(35, (i) {
      final d       = i + 1;
      final stdBird = BreedGuide.of(r.breed).bodyWeightAt(d) / 1000.0;
      final birdDen = r.density!;
      final wDen2   = birdDen * stdBird;
      final isNow   = d == age;
      // تلوين حسب كثافة الوزن: أخضر جيد / أصفر مقبول / برتقالي تحذير / أحمر حرجة
      final wColor = wDen2 <= 20 ? Colors.green
                   : wDen2 <= 30 ? const Color(0xFFB8CC00)   // أصفر خضراء
                   : wDen2 <= 38 ? Colors.orange
                   : Colors.red;
      final wLabel = wDen2 <= 20 ? 'جيدة ✅' : wDen2 <= 30 ? 'مقبولة' : wDen2 <= 38 ? 'مرتفعة ⚠️' : 'حرجة 🔴';
      final rowBg = isNow ? const Color(0xFF1A3A5C)
                  : wDen2 > 38 ? Colors.red.withOpacity(0.08)
                  : wDen2 > 30 ? Colors.orange.withOpacity(0.06)
                  : Colors.transparent;
      return DataRow(
        color: WidgetStateProperty.all(rowBg),
        cells: [
          _dc('يوم $d', isNow),
          _dc('${(stdBird * 1000).toStringAsFixed(0)} جر', isNow),
          _dc('${birdDen.toStringAsFixed(1)} ط/م²', isNow),
          DataCell(Text('${wDen2.toStringAsFixed(1)} كجم/م²', style: TextStyle(color: wColor, fontSize: 11, fontWeight: FontWeight.w600))),
          DataCell(Text(wLabel, style: TextStyle(color: wColor, fontSize: 11, fontWeight: FontWeight.bold))),
        ],
      );
    }));
  }

  // ── Ventilation sheet (5 columns) ────────────────────────────
  void _showVentSheet(BuildContext ctx) {
    _showBeautifulSheet(ctx, '💨 التهوية القياسية (م³/ساعة)', [
      DataColumn(label: Text('العمر',          style: _hStyle())),
      DataColumn(label: Text('وزن/طائر',        style: _hStyle())),
      DataColumn(label: Text('وزن كلي',         style: _hStyle())),
      DataColumn(label: Text('تهوية/كجم',       style: _hStyle())),
      DataColumn(label: Text('تهوية كلية',      style: _hStyle())),
    ], List.generate(35, (i) {
      final d       = i + 1;
      final stdBird = BreedGuide.of(r.breed).bodyWeightAt(d) / 1000.0;
      final totalW  = count * stdBird;
      const ventPkg = 2.0; // م³/س/كجم معيار متوسط
      final totalV  = totalW * ventPkg;
      final isNow   = d == age;
      return DataRow(
        color: WidgetStateProperty.all(isNow ? const Color(0xFF1A3A5C) : Colors.transparent),
        cells: [
          _dc('يوم $d', isNow),
          _dc('${(stdBird * 1000).toStringAsFixed(0)} جر', isNow),
          _dc('${totalW.toStringAsFixed(0)} كجم', isNow),
          DataCell(Text('$ventPkg م³/س', style: TextStyle(color: isNow ? Colors.white70 : const Color(0xFF8FA3B1), fontSize: 11))),
          DataCell(Text('${totalV.toStringAsFixed(0)} م³/س', style: TextStyle(color: isNow ? Colors.amber : const Color(0xFF8FA3B1), fontSize: 11, fontWeight: isNow ? FontWeight.bold : FontWeight.normal))),
        ],
      );
    }));
  }

  // ── Beautiful Bottom Sheet ─────────────────────────────────
  void _showTempSheet(BuildContext ctx) => _showBeautifulSheet(ctx, '🌡️ درجات الحرارة القياسية', [
    DataColumn(label: Text('العمر', style: _hStyle())),
    DataColumn(label: Text('المثالية °C', style: _hStyle())),
    DataColumn(label: Text('الحالية °C', style: _hStyle())),
    DataColumn(label: Text('التقييم', style: _hStyle())),
  ], List.generate(35, (i) {
    final d = i + 1;
    final ideal = HusbandryCalculator.getIdealTemperature(r.breed, d);
    final isNow = d == age;
    final diff  = isNow ? temp - ideal : 0.0;
    final tEval = isNow ? (diff.abs() <= 2 ? 'مثالية ✅' : diff > 0 ? '+${diff.toStringAsFixed(0)}° ⚠️' : '${diff.toStringAsFixed(0)}° ⚠️') : '—';
    final eColor = isNow ? (diff.abs() <= 2 ? Colors.green : Colors.orange) : const Color(0xFF8FA3B1);
    return DataRow(
      color: WidgetStateProperty.all(isNow ? const Color(0xFF1A3A5C) : Colors.transparent),
      cells: [
        _dc('يوم $d', isNow),
        _dc('${ideal.toStringAsFixed(0)}°C', isNow),
        DataCell(Text(isNow ? '${temp.toStringAsFixed(0)}°C' : '—', style: TextStyle(color: isNow ? Colors.white : const Color(0xFF8FA3B1), fontSize: 11))),
        DataCell(Text(tEval, style: TextStyle(color: eColor, fontSize: 11, fontWeight: FontWeight.w600))),
      ],
    );
  }));

  void _showHumSheet(BuildContext ctx) => _showBeautifulSheet(ctx, '💧 الرطوبة القياسية', [
    DataColumn(label: Text('العمر',    style: _hStyle())),
    DataColumn(label: Text('النطاق %',  style: _hStyle())),
    DataColumn(label: Text('الفعلي %',  style: _hStyle())),
    DataColumn(label: Text('التقييم',  style: _hStyle())),
  ], List.generate(35, (i) {
    final d = i + 1;
    final lo = d <= 7 ? 60 : d <= 21 ? 55 : 50;
    final hi = d <= 7 ? 70 : d <= 21 ? 65 : 60;
    final isNow = d == age;
    final hum = r.humidity;
    String eval = '—'; Color eColor = const Color(0xFF8FA3B1);
    if (isNow && hum != null) {
      eval = hum >= lo && hum <= hi ? 'مناسبة ✅' : hum > hi ? 'مرتفعة ⚠️' : 'منخفضة ⚠️';
      eColor = eval.contains('✅') ? Colors.green : Colors.orange;
    }
    return DataRow(
      color: WidgetStateProperty.all(isNow ? const Color(0xFF1A3A5C) : Colors.transparent),
      cells: [
        _dc('يوم $d', isNow),
        _dc('$lo-$hi%', isNow),
        DataCell(Text(isNow && hum != null ? '${hum.toStringAsFixed(0)}%' : '—', style: TextStyle(color: isNow ? Colors.white : const Color(0xFF8FA3B1), fontSize: 11))),
        DataCell(Text(eval, style: TextStyle(color: eColor, fontSize: 11, fontWeight: FontWeight.w600))),
      ],
    );
  }));

  // ── Shared beautiful sheet renderer ────────────────────────
  void _showBeautifulSheet(BuildContext ctx, String title, List<DataColumn> cols, List<DataRow> rows) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.70, minChildSize: 0.45, maxChildSize: 0.95,
        builder: (_, sc) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0D1B2A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            // Handle
            Center(child: Container(margin: const EdgeInsets.only(top: 10), width: 36, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            // Header
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1A3A5C), Color(0xFF142235)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                const Spacer(),
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(8)),
                  child: Text('اليوم $age مميز', style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold))),
              ]),
            ),
            const SizedBox(height: 8),
            // Table
            Expanded(child: SingleChildScrollView(
              controller: sc,
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Theme(data: ThemeData(dividerColor: Colors.white10),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFF142235)),
                    headingTextStyle: const TextStyle(color: Colors.white70, fontSize: 11),
                    dataRowColor: WidgetStateProperty.resolveWith((s) => Colors.transparent),
                    dataTextStyle: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 11),
                    dividerThickness: 0.4,
                    columnSpacing: 20,
                    horizontalMargin: 16,
                    columns: cols, rows: rows,
                  ),
                ),
              ),
            )),
          ]),
        ),
      ),
    );
  }

  DataCell _dc(String text, bool isNow) => DataCell(Text(text,
      style: TextStyle(color: isNow ? Colors.white : const Color(0xFF8FA3B1), fontSize: 11,
          fontWeight: isNow ? FontWeight.bold : FontWeight.normal)));

  TextStyle _hStyle() => const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11);

  // ── Feed & Water comparison ───────────────────────
  Widget _compareCard() {
    final pct  = r.performance!;
    final dev  = r.deviation!;
    final fill = ((pct - 80) / 40).clamp(0.0, 1.0);
    final barC = pct >= 95 && pct <= 110 ? Colors.green : pct < 95 ? Colors.orange : Colors.red;
    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ttl('🌾 مقارنة الاستهلاك'),
      const SizedBox(height: 12),
      // العلف
      Row(children: [
        Expanded(child: _statBox('فعلي', '${r.actualFeed!.toStringAsFixed(0)} كجم', r.statusColor)),
        const SizedBox(width: 8),
        Expanded(child: _statBox('متوقع', '${r.expectedFeed.toStringAsFixed(0)} كجم', _gr)),
        const SizedBox(width: 8),
        Expanded(child: _statBox('فرق', '${dev >= 0 ? '+' : ''}${dev.toStringAsFixed(0)} كجم',
            dev < -0.5 ? Colors.orange : Colors.green)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        const Text('80%', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: ClipRRect(borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: fill, minHeight: 10,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(barC))),
        )),
        const Text('120%', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
      ]),
      const SizedBox(height: 6),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('أداء العلف: ${pct.toStringAsFixed(1)}%', style: TextStyle(color: barC, fontWeight: FontWeight.bold, fontSize: 12)),
        if (r.cumFeedExpected > 0) Text('تراكمي متوقع: ${r.cumFeedExpected.toStringAsFixed(0)} كجم',
            style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
      ]),
      // الماء
      if (r.actualWaterEntered != null) ...[
        const Divider(color: Colors.white10, height: 18),
        Row(children: [
          Expanded(child: _statBox('ماء فعلي', '${r.actualWaterEntered!.toStringAsFixed(0)} لتر', Colors.blue)),
          const SizedBox(width: 8),
          Expanded(child: _statBox('ماء متوقع', '${r.expectedWater.toStringAsFixed(0)} لتر', _gr)),
          const SizedBox(width: 8),
          Expanded(child: _statBox('فرق الماء', r.waterDeviation != null ? '${r.waterDeviation! >= 0 ? '+' : ''}${r.waterDeviation!.toStringAsFixed(0)} لتر' : '—',
              r.waterPerformance != null && r.waterPerformance! > 115 ? Colors.red : r.waterPerformance != null && r.waterPerformance! < 85 ? Colors.orange : Colors.green)),
        ]),
        if (r.waterPerformance != null) ...[
          const SizedBox(height: 6),
          Text('نسبة ماء/علف: ${r.tempFactor.toStringAsFixed(2)} × (المعامل الحراري)',
              style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
        ],
      ],
    ]));
  }

  Widget _statBox(String lbl, String val, Color clr) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: clr), textAlign: TextAlign.center),
      const SizedBox(height: 3),
      Text(lbl, style: const TextStyle(fontSize: 10, color: Color(0xFF8FA3B1)), textAlign: TextAlign.center),
    ]),
  );

  // ── Charts (tabbed) ───────────────────────────────
  // ── Chart buttons (opens chart as bottom sheet) ─────────────────
  Widget _chartButtons() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('📈 منحنيات الاستهلاك التراكمي'),
    const SizedBox(height: 6),
    const Text('اضغط لفتح الرسم البياني في نافذة كاملة', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 9)),
    const SizedBox(height: 14),
    Row(children: [
      _chartBtn('🌾 العلف التراكمي',
          'القياسي: ${r.cumFeedExpected.toStringAsFixed(0)} كجم',
          Colors.green, () => _showChartSheet(context, true)),
      const SizedBox(width: 10),
      _chartBtn('💧 الماء التراكمي',
          'القياسي: ${(r.cumFeedExpected * r.tempFactor).toStringAsFixed(0)} لتر',
          const Color(0xFF2196F3), () => _showChartSheet(context, false)),
    ]),
  ]));

  Widget _chartBtn(String title, String sub, Color clr, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [clr.withOpacity(0.22), clr.withOpacity(0.06)]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: clr.withOpacity(0.4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.show_chart_rounded, color: clr, size: 20),
            const Spacer(),
            Icon(Icons.open_in_new_rounded, color: clr.withOpacity(0.5), size: 14),
          ]),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(color: clr, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 3),
          Text(sub, style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
        ]),
      ),
    ),
  );

  void _showChartSheet(BuildContext ctx, bool isFeed) {
    final title = isFeed ? '🌾 استهلاك العلف التراكمي (كجم)' : '💧 استهلاك الماء التراكمي (لتر)';
    final exp    = isFeed ? r.expectedCumChart : r.expectedWaterCumChart;
    final act    = isFeed ? r.actualCumChart   : r.actualWaterCumChart;
    final expClr = isFeed ? Colors.green : const Color(0xFF2196F3);
    final actClr = isFeed ? r.statusColor : Colors.lightBlueAccent;
    showModalBottomSheet(
      context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.90, minChildSize: 0.6, maxChildSize: 0.95,
        builder: (_, _) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0A1628),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
          child: Column(children: [
            Center(child: Container(margin: const EdgeInsets.only(top: 10), width: 36, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child:
              Row(children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                const Spacer(),
                _leg(expClr, 'قياسي'),
                const SizedBox(width: 10),
                if (act.isNotEmpty) _leg(actClr, 'فعلي'),
              ]),
            ),
            const Padding(padding: EdgeInsets.only(left: 16, bottom: 6),
              child: Align(alignment: Alignment.centerLeft,
                child: Text('☜ اسحب أو قرص للتكبير', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 9)))),
            Expanded(child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
              child: InteractiveViewer(
                panEnabled: true, scaleEnabled: true,
                minScale: 0.7, maxScale: 6.0,
                boundaryMargin: const EdgeInsets.all(60),
                child: _chart(exp, act, expClr, actClr),
              ),
            )),
          ]),
        ),
      ),
    );
  }


  Widget _chart(List<FlSpot> exp, List<FlSpot> act, Color ec, Color ac) {
    if (exp.isEmpty) return const Center(child: Text('لا توجد بيانات', style: TextStyle(color: Color(0xFF8FA3B1))));
    final maxY = exp.isEmpty ? 100.0 : exp.last.y * 1.1;
    return LineChart(LineChartData(
      minX: 0.5, maxX: 36, minY: 0, maxY: maxY,
      backgroundColor: const Color(0xFF0A1628),
      clipData: FlClipData.all(),
      gridData: FlGridData(
        show: true, drawVerticalLine: true, horizontalInterval: (maxY / 5).ceilToDouble(),
        getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withOpacity(0.06), strokeWidth: 1),
        getDrawingVerticalLine:   (_) => FlLine(color: Colors.white.withOpacity(0.06), strokeWidth: 1),
      ),
      borderData: FlBorderData(show: true, border: Border.all(color: Colors.white.withOpacity(0.12))),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 26, interval: 7,
          getTitlesWidget: (v, m) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('${v.toInt()}', style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10))),
        )),
        leftTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 50, interval: (maxY / 5).ceilToDouble(),
          getTitlesWidget: (v, m) {
            if (v == 0) return const SizedBox.shrink();
            final s = v >= 1000 ? '${(v/1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0);
            return Text(s, style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 9));
          },
        )),
        topTitles:   AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => const Color(0xFF1C2F48),
          getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
            'يوم ${s.x.toInt()}: ${s.y.toStringAsFixed(0)}',
            const TextStyle(color: Colors.white, fontSize: 11),
          )).toList(),
        ),
      ),
      extraLinesData: ExtraLinesData(verticalLines: [
        VerticalLine(x: age.toDouble(), color: Colors.white30, strokeWidth: 1.5, dashArray: [5, 4],
          label: VerticalLineLabel(show: true, alignment: Alignment.topRight,
            labelResolver: (_) => ' يوم $age ', style: const TextStyle(color: Colors.white60, fontSize: 9, backgroundColor: Color(0xFF0A1628)))),
      ]),
      lineBarsData: [
        LineChartBarData(
          spots: exp, color: ec, isCurved: true, barWidth: 2.5,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: ec.withOpacity(0.1)),
        ),
        if (act.isNotEmpty) LineChartBarData(
          spots: act, color: ac, isCurved: true, barWidth: 2, dashArray: [6, 4],
          dotData: FlDotData(show: false),
        ),
      ],
    ));
  }

  Widget _leg(Color c, String lbl) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 14, height: 3, color: c),
    const SizedBox(width: 4),
    Text(lbl, style: const TextStyle(fontSize: 9, color: Color(0xFF8FA3B1))),
  ]);

  // ── Key Metrics (قياسي vs فعلي) ─────────────────────
  Widget _metricsCard() {
    final actFeedBird = r.actualFeed != null ? (r.actualFeed! / count * 1000) : null;
    final actWaterBird = r.actualWaterEntered != null ? (r.actualWaterEntered! / count * 1000) : null;
    return _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ttl('📊 مؤشرات رئيسية'),
      const SizedBox(height: 4),
      const Text('الأرقام: القياسي المحسوب ← ← الفعلي المدخل', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 9)),
      const SizedBox(height: 12),
      _mRow(Icons.restaurant_rounded, Colors.teal, 'علف / طائر / يوم',
          '${r.feedPerBird.toStringAsFixed(0)} جرام',
          actFeedBird != null ? '${actFeedBird.toStringAsFixed(0)} جرام' : null),
      _mRow(Icons.local_drink_rounded, Colors.blueAccent, 'ماء / طائر / يوم',
          '${r.waterPerBirdMl.toStringAsFixed(0)} مل',
          actWaterBird != null ? '${actWaterBird.toStringAsFixed(0)} مل' : null),
      _mRow(Icons.scale_rounded, Colors.green, 'إجمالي العلف اليوم',
          '${r.expectedFeed.toStringAsFixed(0)} كجم',
          r.actualFeed != null ? '${r.actualFeed!.toStringAsFixed(0)} كجم' : null),
      _mRow(Icons.water_drop_rounded, Colors.blue, 'إجمالي الماء اليوم',
          '${r.expectedWater.toStringAsFixed(0)} لتر',
          r.actualWaterEntered != null ? '${r.actualWaterEntered!.toStringAsFixed(0)} لتر' : null),
      _mRow(Icons.inventory_2_rounded, AppCalcColors.primaryLight, 'العلف التراكمي',
          '${r.cumFeedExpected.toStringAsFixed(0)} كجم',
          r.cumFeedActual != null ? '${r.cumFeedActual!.toStringAsFixed(0)} كجم' : null),
      if (r.totalLiveWeight != null)
        _mRow(Icons.monitor_weight_outlined, Colors.orange, 'الوزن الحي الإجمالي',
            '${r.totalLiveWeight!.toStringAsFixed(0)} كجم', null),
      if (r.ventPerKg != null)
        _mRow(Icons.air_rounded, r.ventColor ?? _gr, 'تهوية / كجم وزن حي',
            '${r.ventReqM3h?.toStringAsFixed(0) ?? '—'} م³/س (مطلوب)',
            '${r.ventilationM3h!.toStringAsFixed(0)} م³/س (فعلي)'),
      _mRow(Icons.thermostat_rounded, Colors.amber, 'معامل الحرارة',
          r.tempFactor.toStringAsFixed(2), null),
    ]));
  }

  Widget _mRow(IconData icon, Color clr, String lbl, String std, String? actual) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      Icon(icon, color: clr, size: 18),
      const SizedBox(width: 10),
      Expanded(child: Text(lbl, style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 11))),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Row(children: [
          const Text('قياسي: ', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 9)),
          Text(std, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
        if (actual != null) Row(children: [
          const Text('فعلي: ', style: TextStyle(color: Color(0xFF8FA3B1), fontSize: 9)),
          Text(actual, style: TextStyle(color: clr, fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
      ]),
    ]),
  );

  // ── Recommendations ───────────────────────────────
  Widget _recsCard() => _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ttl('💡 توصيات التحسين'),
    const SizedBox(height: 8),
    ...List.generate(r.recommendations.length, (i) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _c2, borderRadius: BorderRadius.circular(10),
        border: Border(right: BorderSide(color: r.statusColor, width: 3)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${i+1}', style: TextStyle(color: r.statusColor, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 8),
        Expanded(child: Text(r.recommendations[i], style: const TextStyle(fontSize: 12, height: 1.6, color: Colors.white70))),
      ]),
    )),
  ]));

  // ── Helpers ───────────────────────────────────────
  Widget _box(Widget c) => Container(
    width: double.infinity, padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.only(bottom: 2),
    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)),
    child: c,
  );
  Widget _twoCol(Widget a, Widget b) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Expanded(child: a), const SizedBox(width: 10), Expanded(child: b),
  ]));
  Widget _ttl(String t) => Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13));
  Widget _row2(String l1, String v1, String l2, String v2) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l1, style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
        Text(v1, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
      ])),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l2, style: const TextStyle(color: Color(0xFF8FA3B1), fontSize: 10)),
        Text(v2, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
      ])),
    ]),
  );
}
