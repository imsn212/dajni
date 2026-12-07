// cycle_dashboard_page.dart — V8 (Full Redesign — Vibrant & Alive)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/ventilation_controller.dart';
import '../models/ventilation_cycle.dart';
import 'day_analysis_page.dart';
import 'day_options_page.dart';
import 'start_cycle_page.dart';
import 'barn_setup_page.dart';
import '../models/barn_data.dart';
import '../ventilation_studio/engine/diurnal_weather.dart';
import 'solutions_page.dart';

class CycleDashboardPage extends StatefulWidget {
  const CycleDashboardPage({super.key});
  @override
  State<CycleDashboardPage> createState() => _CycleDashboardPageState();
}

class _CycleDashboardPageState extends State<CycleDashboardPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  // ── لوحة الألوان الجديدة ─────────────────────────────────────────
  static const _bg        = Color(0xFF0D1117);   // خلفية عميقة
  static const _surface   = Color(0xFF161B22);   // سطح البطاقات
  static const _border    = Color(0xFF30363D);   // حدود ناعمة
  static const _blue      = Color(0xFF58A6FF);   // أزرق GitHub حيوي
  static const _green     = Color(0xFF3FB950);   // أخضر ناجح
  static const _orange    = Color(0xFFF78166);   // برتقالي دافئ
  static const _purple    = Color(0xFFBC8CFF);   // بنفسجي
  static const _cyan      = Color(0xFF79C0FF);   // سماوي فاتح
  static const _dimText   = Color(0xFF8B949E);   // نص ثانوي
  static const _brightText = Color(0xFFF0F6FC);  // نص رئيسي مضيء

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<VentilationController>().loadAll());
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // خلفية نجمية متحركة
          _StarfieldBg(),
          Column(children: [
            _buildAppBar(),
            Expanded(
              child: Consumer<VentilationController>(
                builder: (ctx, ctrl, _) {
                  if (ctrl.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: _blue),
                    );
                  }
                  if (ctrl.activeCycle == null) return _noActiveCycle(ctrl);
                  return _activeCycleView(ctrl);
                },
              ),
            ),
          ]),
        ],
      ),
    );
  }

  // ── AppBar مخصص ────────────────────────────────────────────────────
  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          bottom: 12,
          left: 16,
          right: 8),
      decoration: BoxDecoration(
        color: _surface.withOpacity(0.95),
        border: const Border(bottom: BorderSide(color: _border, width: 1)),
      ),
      child: Row(children: [
        // الشعار
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1F6FEB), Color(0xFF0D4A9F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF1F6FEB).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: const Icon(Icons.air_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('نظام التهوية الذكي',
              style: TextStyle(
                  color: _brightText,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
          Text('Ventilation AI',
              style: TextStyle(
                  color: _dimText, fontSize: 10, letterSpacing: 1.5)),
        ]),
        const Spacer(),
        _appBarBtn(Icons.menu_book_rounded, _purple, 'الحلول',
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const VentilationSolutionsPage()))),
        const SizedBox(width: 4),
        _appBarBtn(Icons.add_home_rounded, _green, 'عنبر', _addBarn),
      ]),
    );
  }

  Widget _appBarBtn(IconData ic, Color c, String tip, VoidCallback fn) =>
      Tooltip(
        message: tip,
        child: GestureDetector(
          onTap: fn,
          child: Container(
            width: 38,
            height: 38,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: c.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.withOpacity(0.25)),
            ),
            child: Icon(ic, color: c, size: 18),
          ),
        ),
      );

  // ── لا توجد دورة ───────────────────────────────────────────────────
  Widget _noActiveCycle(VentilationController ctrl) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 48),
          // أيقونة مركزية
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [_blue.withOpacity(0.2), Colors.transparent],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.air_outlined, size: 60, color: _blue.withOpacity(0.6)),
          ),
          const SizedBox(height: 20),
          const Text('لا توجد دورة تهوية نشطة',
              style: TextStyle(
                  color: _brightText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ابدأ دورة جديدة لتفعيل نظام التهوية الذكي',
              style: TextStyle(color: _dimText, fontSize: 13),
              textAlign: TextAlign.center),
          const SizedBox(height: 36),
          if (ctrl.barns.isEmpty) ...[
            _glowBox(
              icon: Icons.warning_amber_rounded,
              iconColor: _orange,
              title: 'لا يوجد عنابر مُضافة',
              subtitle: 'أضف عنباراً واحداً على الأقل قبل بدء الدورة',
              borderColor: _orange,
            ),
            const SizedBox(height: 20),
            _bigBtn('إضافة عنبر جديد', Icons.add_home_rounded, _green, _addBarn),
          ] else ...[
            _bigBtn('▶ بدء دورة جديدة', Icons.play_arrow_rounded, _blue,
                () => _startCycle(ctrl)),
            const SizedBox(height: 20),
            _barnsListCard(ctrl),
          ],
        ]),
      );

  // ── الدورة النشطة ─────────────────────────────────────────────────
  Widget _activeCycleView(VentilationController ctrl) {
    final cycle = ctrl.activeCycle!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(children: [
        _cycleHeader(cycle, ctrl),
        const SizedBox(height: 16),
        _statsRow(cycle, ctrl),
        const SizedBox(height: 16),
        _barnsRow(ctrl),
        const SizedBox(height: 16),
        _progressSection(cycle),
        const SizedBox(height: 16),
        _daysGridCard(cycle, ctrl),
        const SizedBox(height: 20),
        _actionButtons(ctrl, cycle),
      ]),
    );
  }

  // ── رأس الدورة ─────────────────────────────────────────────────────
  Widget _cycleHeader(VentilationCycle cycle, VentilationController ctrl) {
    final breed = ctrl.activeBreed;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1F2D45), Color(0xFF161B22)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF1F6FEB).withOpacity(0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF1F6FEB).withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 8))
        ],
      ),
      child: Row(children: [
        // أيقونة متوهجة
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) => Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1F6FEB).withOpacity(0.3 + _pulse.value * 0.15),
                  const Color(0xFF0D4A9F).withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF1F6FEB)
                        .withOpacity(0.3 + _pulse.value * 0.2),
                    blurRadius: 20 + _pulse.value * 10,
                    spreadRadius: 2)
              ],
            ),
            child: const Icon(Icons.air_rounded, color: _blue, size: 30),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _green.withOpacity(0.4)),
                ),
                child: const Text('نشطة',
                    style: TextStyle(
                        color: _green, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text(
                'دورة ${cycle.barnCount} ${cycle.barnCount == 1 ? "عنبر" : "عنابر"}',
                style: const TextStyle(
                    color: _brightText,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ]),
            const SizedBox(height: 6),
            Text(
              breed != null ? '🐔 ${breed.name}' : '🐔 غير محدد',
              style: const TextStyle(color: _dimText, fontSize: 13),
            ),
          ]),
        ),
        // شارة اليوم
        _dayBadge(cycle.currentDay, cycle.totalDays),
      ]),
    );
  }

  // ── شريط الإحصائيات ─────────────────────────────────────────────────
  Widget _statsRow(VentilationCycle cycle, VentilationController ctrl) {
    return Row(children: [
      Expanded(
          child: _statCard(
              icon: Icons.pets_rounded,
              iconColor: _purple,
              label: 'إجمالي الطيور',
              value: '${cycle.totalBirdCount}',
              unit: 'طائر')),
      const SizedBox(width: 10),
      Expanded(
          child: _statCard(
              icon: Icons.hourglass_bottom_rounded,
              iconColor: _orange,
              label: 'متبقي',
              value: '${cycle.totalDays - cycle.currentDay}',
              unit: 'يوم')),
      const SizedBox(width: 10),
      Expanded(
          child: _statCard(
              icon: Icons.calendar_today_rounded,
              iconColor: _cyan,
              label: 'بدأت',
              value: '${cycle.startDate.day}/${cycle.startDate.month}',
              unit: '${cycle.startDate.year}')),
    ]);
  }

  Widget _statCard(
      {required IconData icon,
      required Color iconColor,
      required String label,
      required String value,
      required String unit}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(
                color: _brightText,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        Text(unit, style: const TextStyle(color: _dimText, fontSize: 10)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: _dimText, fontSize: 9),
            textAlign: TextAlign.center),
      ]),
    );
  }

  // ── شريط التقدم ─────────────────────────────────────────────────────
  Widget _progressSection(VentilationCycle cycle) {
    final progress = cycle.progress;
    final pct = (progress * 100).toStringAsFixed(0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.timeline_rounded, color: _blue, size: 16),
          const SizedBox(width: 8),
          const Text('تقدم الدورة',
              style: TextStyle(
                  color: _brightText,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const Spacer(),
          Text('يوم ${cycle.currentDay} من ${cycle.totalDays}',
              style: const TextStyle(color: _dimText, fontSize: 11)),
        ]),
        const SizedBox(height: 12),
        Stack(children: [
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: _border,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F6FEB), Color(0xFF3FB950)],
                ),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFF1F6FEB).withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
              ),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Text('$pct% مكتمل',
            style: TextStyle(
                color: _blue.withOpacity(0.8),
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }

  // ── صف العنابر ────────────────────────────────────────────────────
  Widget _barnsRow(VentilationController ctrl) {
    if (ctrl.activeBarns.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ctrl.activeBarns.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final barn = ctrl.activeBarns[i];
          final birdCount = ctrl.activeCycle!.birdCountForBarn(i);
          return Container(
            width: 150,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _cyan.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child:
                          const Icon(Icons.house_rounded, size: 14, color: _cyan),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text(barn.name,
                            style: const TextStyle(
                                color: _brightText,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis))
                  ]),
                  const SizedBox(height: 6),
                  Text('$birdCount طائر',
                      style:
                          const TextStyle(color: _dimText, fontSize: 11)),
                  Text(barn.equipmentSummary,
                      style: const TextStyle(color: _cyan, fontSize: 10),
                      overflow: TextOverflow.ellipsis),
                ]),
          );
        },
      ),
    );
  }

  // ── شبكة الأيام ───────────────────────────────────────────────────
  Widget _daysGridCard(VentilationCycle cycle, VentilationController ctrl) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.calendar_month_rounded, color: _blue, size: 18),
          const SizedBox(width: 8),
          const Text('أيام الدورة',
              style: TextStyle(
                  color: _brightText,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _blue.withOpacity(0.3)),
            ),
            child: Text('${cycle.totalDays} يوم',
                style: const TextStyle(
                    color: _blue, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ]),
        const SizedBox(height: 4),
        const Text('اضغط على أي يوم لفتح التحليل',
            style: TextStyle(color: _dimText, fontSize: 11)),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1.0),
          itemCount: cycle.totalDays + 2,
          itemBuilder: (_, index) {
            if (index == cycle.totalDays + 1) {
              return GestureDetector(
                onTap: () => _extendCycle(ctrl, 1),
                child: Container(
                  decoration: BoxDecoration(
                    color: _surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: _purple.withOpacity(0.5), width: 1.5),
                  ),
                  child: const Center(
                    child: Icon(Icons.add_rounded, color: _purple, size: 20),
                  ),
                ),
              );
            }
            final day = index;
            final isCurrent = day == cycle.currentDay;
            final hasData = ctrl.hasDayData(day);
            final isPast = day < cycle.currentDay && !hasData;

            Color bg;
            Color fg;
            List<BoxShadow>? shadow;
            Border? border;

            if (isCurrent) {
              bg = const Color(0xFF1F6FEB);
              fg = Colors.white;
              shadow = [
                BoxShadow(
                    color: const Color(0xFF1F6FEB).withOpacity(0.55),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: 0)
              ];
            } else if (hasData) {
              bg = _green.withOpacity(0.15);
              fg = _green;
              border = Border.all(color: _green.withOpacity(0.5), width: 1.5);
            } else if (isPast) {
              bg = const Color(0xFF21262D);
              fg = const Color(0xFF484F58);
            } else {
              bg = Colors.transparent;
              fg = const Color(0xFF30363D);
              border = Border.all(color: const Color(0xFF21262D), width: 1);
            }

            return GestureDetector(
              onTap: () => _openDayAnalysis(ctrl, day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: border,
                  boxShadow: shadow,
                ),
                child: Center(
                  child: Text(
                    day == 0 ? '٠' : '$day',
                    style: TextStyle(
                      color: fg,
                      fontSize: 14,
                      fontWeight: isCurrent || hasData
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        // مفتاح الألوان
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _legendDot(const Color(0xFF1F6FEB), 'اليوم الحالي'),
          const SizedBox(width: 16),
          _legendDot(_green, 'تم الإدخال'),
          const SizedBox(width: 16),
          _legendDot(const Color(0xFF30363D), 'قادم'),
        ]),
      ]),
    );
  }

  // ── أزرار الإجراءات ────────────────────────────────────────────────
  Widget _actionButtons(VentilationController ctrl, VentilationCycle cycle) {
    return Column(children: [
      _roundedBtn(
        label: '📝 إدخال بيانات يوم ${ctrl.nextDayNeedingInput}',
        color: _blue,
        onTap: () => _openDayAnalysis(ctrl, ctrl.nextDayNeedingInput),
        glow: true,
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
            child: _outlineBtn(
                label: 'إنهاء الدورة',
                icon: Icons.check_circle_outline_rounded,
                color: _orange,
                onTap: () => _confirmEndCycle(ctrl))),
        const SizedBox(width: 10),
        Expanded(
            child: _outlineBtn(
                label: 'حذف الدورة',
                icon: Icons.delete_outline_rounded,
                color: Colors.red.shade400,
                onTap: () => _confirmDeleteCycle(ctrl))),
      ]),
    ]);
  }

  // ── قائمة عنابر (حين لا توجد دورة) ───────────────────────────────
  Widget _barnsListCard(VentilationController ctrl) => Container(
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(children: [
              Icon(Icons.warehouse_rounded, color: _cyan, size: 18),
              SizedBox(width: 8),
              Text('العنابر المتوفرة',
                  style: TextStyle(
                      color: _brightText,
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 10),
          ...ctrl.barns.map((b) => _barnTile(b)),
          const SizedBox(height: 4),
        ]),
      );

  Widget _barnTile(BarnData b) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1117),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
        ),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _cyan.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.house_rounded, color: _cyan, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(b.name,
                    style: const TextStyle(
                        color: _brightText,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
                Text(
                    '${b.barnLength.toStringAsFixed(0)}م × ${b.barnWidth.toStringAsFixed(0)}م  •  ${b.equipmentSummary}',
                    style: const TextStyle(color: _dimText, fontSize: 10)),
              ])),
        ]),
      );

  // ── Navigation ────────────────────────────────────────────────────
  void _openDayAnalysis(VentilationController ctrl, int day) async {
    final existingData = ctrl.getDayData(day);
    final defaultMax = existingData?.maxOutsideTemp ?? 28.0;
    final defaultMin = existingData?.minOutsideTemp ?? 18.0;
    final defaultHum = existingData?.humidity ?? 55.0;
    final defaultWeight = existingData?.averageWeightGrams;

    bool singleReadingMode = false;
    final maxTempCtrl = TextEditingController(
        text: defaultMax.toStringAsFixed(1).replaceAll('.0', ''));
    final minTempCtrl = TextEditingController(
        text: defaultMin.toStringAsFixed(1).replaceAll('.0', ''));
    final singleTempCtrl = TextEditingController(
        text: defaultMax.toStringAsFixed(1).replaceAll('.0', ''));
    final hourCtrl = TextEditingController(text: DateTime.now().hour.toString());
    final rangeCtrl = TextEditingController(text: '10');
    final humCtrl =
        TextEditingController(text: defaultHum.toStringAsFixed(0));
    final weightCtrl = TextEditingController(
        text: defaultWeight != null ? defaultWeight.toStringAsFixed(0) : '');

    final result = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, setDialogState) => Dialog(
                backgroundColor: _surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _blue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _blue.withValues(alpha: 0.3)),
                      ),
                      child: const Icon(Icons.wb_sunny_rounded,
                          color: _orange, size: 32),
                    ),
                    const SizedBox(height: 14),
                    Text('اليوم $day',
                        style: const TextStyle(
                            color: _brightText,
                            fontWeight: FontWeight.bold,
                            fontSize: 20)),
                    const SizedBox(height: 4),
                    const Text('أدخل ظروف الطقس الخارجي',
                        style: TextStyle(color: _dimText, fontSize: 12)),
                    const SizedBox(height: 14),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('العظمى والصغرى', style: TextStyle(fontSize: 11))),
                        ButtonSegment(value: true, label: Text('قراءة واحدة', style: TextStyle(fontSize: 11))),
                      ],
                      selected: {singleReadingMode},
                      onSelectionChanged: (s) => setDialogState(() => singleReadingMode = s.first),
                    ),
                    const SizedBox(height: 16),
                    if (!singleReadingMode) ...[
                      _dialogField(
                          ctrl: maxTempCtrl,
                          label: '☀️ الحرارة العظمى نهاراً (°C)',
                          icon: Icons.thermostat_rounded,
                          iconColor: _orange),
                      const SizedBox(height: 10),
                      _dialogField(
                          ctrl: minTempCtrl,
                          label: '🌙 الحرارة الصغرى ليلاً (°C)',
                          icon: Icons.nightlight_round,
                          iconColor: _cyan),
                    ] else ...[
                      _dialogField(
                          ctrl: singleTempCtrl,
                          label: '🌡️ الحرارة الخارجية الحالية (°C)',
                          icon: Icons.thermostat_rounded,
                          iconColor: _orange),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(
                          child: _dialogField(
                              ctrl: hourCtrl,
                              label: 'ساعة القراءة (0-23)',
                              icon: Icons.schedule_rounded,
                              iconColor: _blue),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _dialogField(
                              ctrl: rangeCtrl,
                              label: 'المدى اليومي (°C)',
                              icon: Icons.swap_vert_rounded,
                              iconColor: _purple),
                        ),
                      ]),
                    ],
                    const SizedBox(height: 12),
                    _dialogField(
                        ctrl: humCtrl,
                        label: '💧 رطوبة الجو الخارجي (%)',
                        icon: Icons.water_drop_rounded,
                        iconColor: _cyan),
                    const SizedBox(height: 12),
                    _dialogField(
                        ctrl: weightCtrl,
                        label: '⚖️ متوسط وزن الطائر (جرام) — اختياري',
                        icon: Icons.monitor_weight_rounded,
                        iconColor: _purple),
                    const SizedBox(height: 20),
                    Row(children: [
                      Expanded(
                          child: TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('إلغاء',
                                  style: TextStyle(color: _dimText)))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1F6FEB),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: const Text('متابعة',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)))),
                    ]),
                  ]),
                ),
              ),
            ));

    if (result == true && mounted) {
      double tMax;
      double tMin;
      if (singleReadingMode) {
        final t = double.tryParse(singleTempCtrl.text) ?? 25.0;
        final h = double.tryParse(hourCtrl.text) ?? DateTime.now().hour.toDouble();
        final rg = double.tryParse(rangeCtrl.text) ?? 10.0;
        final est = DiurnalWeather.estimateFromReading(t, h, rg);
        tMax = est.$1;
        tMin = est.$2;
      } else {
        tMax = double.tryParse(maxTempCtrl.text) ?? 28.0;
        tMin = double.tryParse(minTempCtrl.text) ?? (tMax - 10.0);
        if (tMin > tMax) {
          final tmp = tMax;
          tMax = tMin;
          tMin = tmp;
        }
      }
      final hum = double.tryParse(humCtrl.text) ?? 55.0;
      final wt = double.tryParse(weightCtrl.text);

      await ctrl.saveDayData(
        day: day,
        maxTemp: tMax,
        minTemp: tMin,
        humidity: hum,
        averageWeightGrams: wt,
      );

      if (!mounted) return;
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                  value: ctrl,
                  child: DayOptionsPage(
                      day: day,
                      currentTemp: tMax,
                      maxTemp: tMax,
                      minTemp: tMin,
                      currentHumidity: hum))));
    }
  }

  Widget _dialogField(
          {required TextEditingController ctrl,
          required String label,
          required IconData icon,
          required Color iconColor}) =>
      TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: const TextStyle(
            color: _brightText, fontSize: 18, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: iconColor.withOpacity(0.8), fontSize: 13),
          filled: true,
          fillColor: const Color(0xFF0D1117),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: iconColor, width: 1.5)),
          prefixIcon: Icon(icon, color: iconColor, size: 20),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      );

  void _startCycle(VentilationController ctrl) => Navigator.push(context,
      MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
              value: ctrl, child: const StartCyclePage())));

  void _addBarn() async {
    final barn = await Navigator.push<BarnData>(
        context, MaterialPageRoute(builder: (_) => const BarnSetupPage()));
    if (barn != null && mounted) {
      await context.read<VentilationController>().addBarn(barn);
    }
  }

  void _extendCycle(VentilationController ctrl, [int days = 1]) async {
    await ctrl.extendActiveCycle(days);
    if (mounted) setState(() {});
  }

  void _confirmEndCycle(VentilationController ctrl) => showDialog(
      context: context,
      builder: (_) => _confirmDialog(
          title: 'إنهاء الدورة',
          message: 'هل تريد إنهاء الدورة الحالية؟',
          confirmLabel: 'إنهاء',
          confirmColor: _orange,
          onConfirm: () async {
            Navigator.pop(context);
            await ctrl.endActiveCycle();
          }));

  void _confirmDeleteCycle(VentilationController ctrl) => showDialog(
      context: context,
      builder: (_) => _confirmDialog(
          title: 'حذف الدورة',
          message: 'سيتم حذف الدورة وكل البيانات نهائياً!',
          confirmLabel: 'حذف',
          confirmColor: Colors.red.shade400,
          onConfirm: () async {
            Navigator.pop(context);
            await ctrl.deleteActiveCycle();
          }));

  Widget _confirmDialog(
          {required String title,
          required String message,
          required String confirmLabel,
          required Color confirmColor,
          required VoidCallback onConfirm}) =>
      Dialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title,
                style: TextStyle(
                    color: confirmColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 17)),
            const SizedBox(height: 10),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _dimText, fontSize: 13)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                  child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء',
                          style: TextStyle(color: _dimText)))),
              const SizedBox(width: 10),
              Expanded(
                  child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: confirmColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10))),
                      child: Text(confirmLabel))),
            ]),
          ]),
        ),
      );

  // ── أدوات مساعدة ──────────────────────────────────────────────────
  Widget _dayBadge(int current, int total) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1F6FEB), Color(0xFF0D4A9F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF1F6FEB).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$current',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1)),
          Text('/ $total',
              style: const TextStyle(color: Colors.white60, fontSize: 10)),
        ]),
      );

  Widget _roundedBtn(
      {required String label,
      required Color color,
      required VoidCallback onTap,
      bool glow = false}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.7)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: glow
                ? [
                    BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 6))
                  ]
                : null,
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
        ),
      );

  Widget _outlineBtn(
          {required String label,
          required IconData icon,
          required Color color,
          required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.35)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ]),
        ),
      );

  Widget _legendDot(Color c, String l) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(l, style: const TextStyle(color: _dimText, fontSize: 10)),
      ]);

  Widget _bigBtn(String label, IconData icon, Color color, VoidCallback fn) =>
      GestureDetector(
        onTap: fn,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 8))
            ],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ]),
        ),
      );

  Widget _glowBox(
          {required IconData icon,
          required Color iconColor,
          required String title,
          required String subtitle,
          required Color borderColor}) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor.withOpacity(0.4)),
        ),
        child: Row(children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    color: iconColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            if (subtitle.isNotEmpty)
              Text(subtitle,
                  style: const TextStyle(color: _dimText, fontSize: 11)),
          ])),
        ]),
      );
}

// ── خلفية نجمية زخرفية ──────────────────────────────────────────────
class _StarfieldBg extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarfieldPainter(),
      size: Size.infinite,
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  static const _stars = [
    Offset(0.05, 0.08), Offset(0.15, 0.22), Offset(0.32, 0.07),
    Offset(0.48, 0.18), Offset(0.62, 0.04), Offset(0.78, 0.13),
    Offset(0.92, 0.25), Offset(0.1, 0.45), Offset(0.88, 0.42),
    Offset(0.22, 0.72), Offset(0.55, 0.65), Offset(0.73, 0.80),
    Offset(0.38, 0.90), Offset(0.91, 0.68), Offset(0.03, 0.85),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.06);
    for (final s in _stars) {
      canvas.drawCircle(Offset(s.dx * size.width, s.dy * size.height), 1.5, paint);
    }
    // توهج الزاوية
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFF1F6FEB).withOpacity(0.08), Colors.transparent],
        radius: 0.6,
      ).createShader(Rect.fromLTWH(0, 0, size.width * 0.6, size.height * 0.4));
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width * 0.6, size.height * 0.4), glow);
  }

  @override
  bool shouldRepaint(_) => false;
}
