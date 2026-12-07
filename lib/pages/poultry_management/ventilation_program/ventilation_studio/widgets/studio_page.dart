// studio_page.dart
// واجهة استوديو التهوية الذكي (Pro Upgrade: تحكم فردي، Quick Dock، نافذة الشباك، وصفة قياسية، خطة 24س تفاعلية)

import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/ventilation_controller.dart';
import '../../models/barn_data.dart';
import '../../models/cycle_day_temp.dart';
import '../../models/ventilation_cycle.dart';
import '../../views/barn_setup_page.dart';
import '../engine/barn_layout.dart';
import '../engine/climate_engine.dart';
import '../engine/diurnal_weather.dart';
import '../engine/standard_planner.dart';
import '../studio_controller.dart';
import 'barn3d_view.dart';
import 'palettes.dart';
import 'plan_view_painter.dart';
import 'scenario_controls.dart';
import 'section_view_painter.dart';

class VentilationStudioPage extends StatelessWidget {
  final BarnData barn;
  final VentilationCycle? cycle;
  final int day;
  final int barnIndex;
  final CycleDayTemp? initialDayData;
  final VentilationController? parentController;
  final StudioTab initialTab;
  final StudioLayer initialLayer;
  final bool initialShowBirds;

  const VentilationStudioPage({
    super.key,
    required this.barn,
    required this.cycle,
    required this.day,
    this.barnIndex = 0,
    this.initialDayData,
    this.parentController,
    this.initialTab = StudioTab.standard,
    this.initialLayer = StudioLayer.effective,
    this.initialShowBirds = true,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StudioController(
        barn: barn,
        cycle: cycle,
        day: day,
        barnIndex: barnIndex,
        initialDayData: initialDayData,
        parentController: parentController,
        initialTab: initialTab,
        initialLayer: initialLayer,
        initialShowBirds: initialShowBirds,
      ),
      child: const _StudioBody(),
    );
  }
}

class _StudioBody extends StatelessWidget {
  const _StudioBody();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<StudioController>();

    if (!c.barn.barnLength.isFinite ||
        c.barn.barnLength <= 0 ||
        c.barn.barnWidth <= 0 ||
        c.barn.barnHeight <= 0) {
      return Scaffold(
        backgroundColor: StudioColors.bg,
        appBar: AppBar(
          backgroundColor: StudioColors.surface,
          title: Text('محاكي التهوية — يوم ${c.day} • ${c.barn.name}'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.straighten_rounded, color: StudioColors.orange, size: 52),
                const SizedBox(height: 14),
                const Text(
                  'أبعاد العنبر غير مكتملة',
                  style: TextStyle(color: StudioColors.brightText, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'يرجى إدخال الطول والعرض والارتفاع ومعدات العنبر لعرض المحاكاة الهندسية الحقيقية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: StudioColors.dimText, fontSize: 13),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    final updated = await Navigator.push<BarnData>(
                      context,
                      MaterialPageRoute(builder: (_) => BarnSetupPage(existingBarn: c.barn)),
                    );
                    if (updated != null && context.mounted) {
                      await c.parentController?.updateBarn(updated);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('تعديل بيانات العنبر'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: StudioColors.bg,
      appBar: AppBar(
        backgroundColor: StudioColors.surface,
        elevation: 0,
        title: Text(
          'محاكي التهوية — يوم ${c.day} • ${c.barn.name}',
          style: const TextStyle(color: StudioColors.brightText, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: StudioColors.accent),
            tooltip: 'تعديل سريع للدورة والتحضين',
            onPressed: () => _showQuickParamsSheet(context, c),
          ),
          if (c.layout.notes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.info_outline_rounded, color: StudioColors.orange),
              tooltip: 'ملاحظات العنبر',
              onPressed: () => _showNotesDialog(context, c.layout.notes),
            ),
        ],
      ),
      body: Column(
        children: [
          _WeatherStrip(controller: c),
          if (c.tMinEstimated)
            Container(
              width: double.infinity,
              color: StudioColors.orange.withValues(alpha: 0.14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: const Text(
                'تم تقدير الصغرى الليلية تلقائياً — يمكنك تعديلها من أيقونة التعديل في الشريط أعلاه.',
                style: TextStyle(color: StudioColors.orange, fontSize: 11),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: SegmentedButton<StudioTab>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: StudioTab.standard, label: Text('القياسي', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: StudioTab.actual, label: Text('تشغيلي', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: StudioTab.compare, label: Text('مقارنة', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: StudioTab.plan, label: Text('خطة 24 س', style: TextStyle(fontSize: 11))),
              ],
              selected: {c.tab},
              onSelectionChanged: (s) => c.setTab(s.first),
            ),
          ),
          Expanded(
            child: switch (c.tab) {
              StudioTab.standard => _SimTabView(controller: c, isActual: false),
              StudioTab.actual => _SimTabView(controller: c, isActual: true),
              StudioTab.compare => _CompareTabView(controller: c),
              StudioTab.plan => _Plan24hTabView(controller: c),
            },
          ),
        ],
      ),
    );
  }

  void _showQuickParamsSheet(BuildContext context, StudioController c) {
    final dayCtrl = TextEditingController(text: c.day.toString());
    final weightCtrl = TextEditingController(
      text: c.manualWeightG != null ? c.manualWeightG!.toStringAsFixed(0) : '',
    );
    final birdsCtrl = TextEditingController(text: c.birdCountOverride.toString());
    final broodLenCtrl = TextEditingController(
      text: (c.broodingLengthOverride ?? 0).toStringAsFixed(0),
    );
    final broodDistCtrl = TextEditingController(
      text: (c.broodingDistOverride ?? 0).toStringAsFixed(0),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: StudioColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تعديل سريع للدورة ومنطقة التحضين',
                style: TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _sheetField(dayCtrl, 'العمر (يوم 0–42)')),
                  const SizedBox(width: 10),
                  Expanded(child: _sheetField(weightCtrl, 'الوزن الفعلي (جم — اختياري)')),
                ],
              ),
              const SizedBox(height: 10),
              _sheetField(birdsCtrl, 'عدد الطيور في العنبر'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _sheetField(broodLenCtrl, 'طول التحضين (م — 0 = الكل)')),
                  const SizedBox(width: 10),
                  Expanded(child: _sheetField(broodDistCtrl, 'بداية التحضين من الباب (م)')),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    c.updateQuickParams(
                      newDay: int.tryParse(dayCtrl.text),
                      newWeightG: double.tryParse(weightCtrl.text) ?? 0,
                      newBirdCount: int.tryParse(birdsCtrl.text),
                      newBroodingLength: double.tryParse(broodLenCtrl.text) ?? 0,
                      newBroodingDist: double.tryParse(broodDistCtrl.text) ?? 0,
                    );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: StudioColors.accent,
                    foregroundColor: StudioColors.bg,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('تطبيق وإعادة المحاكاة', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: StudioColors.brightText, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: StudioColors.dimText, fontSize: 11),
        filled: true,
        fillColor: StudioColors.bg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showNotesDialog(BuildContext context, List<String> notes) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: StudioColors.surface,
        title: const Text('ملاحظات هندسية على العنبر', style: TextStyle(color: StudioColors.brightText, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: notes
              .map((n) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $n', style: const TextStyle(color: StudioColors.dimText, fontSize: 12)),
                  ))
              .toList(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً')),
        ],
      ),
    );
  }
}

class _WeatherStrip extends StatelessWidget {
  final StudioController controller;

  const _WeatherStrip({required this.controller});

  @override
  Widget build(BuildContext context) {
    final wh = DiurnalWeather.atHour(
      hour: controller.hour,
      tMax: controller.tMax,
      tMin: controller.tMin,
      rhMean: controller.rhMean,
      wind: controller.wind,
    );
    final isDay = controller.isDayPeriod;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      decoration: const BoxDecoration(
        color: StudioColors.surface,
        border: Border(bottom: BorderSide(color: StudioColors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                color: isDay ? StudioColors.orange : StudioColors.accent,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${controller.hour.toString().padLeft(2, '0')}:00',
                style: const TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(width: 10),
              _pill('خارجي ${wh.tOut.toStringAsFixed(1)}°C', StudioColors.orange),
              const SizedBox(width: 6),
              _pill('رطوبة ${wh.rhOut.toStringAsFixed(0)}%', StudioColors.accent),
              const SizedBox(width: 6),
              _pill('رياح ${wh.wind.toStringAsFixed(1)} م/ث', StudioColors.dimText),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: StudioColors.accent, size: 18),
                visualDensity: VisualDensity.compact,
                onPressed: () => _editWeatherDialog(context, controller),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: controller.hour.toDouble(),
              min: 0,
              max: 23,
              divisions: 23,
              activeColor: isDay ? StudioColors.orange : StudioColors.accent,
              onChanged: (v) => controller.setHour(v.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String txt, Color col) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(txt, style: TextStyle(color: col, fontSize: 10.5, fontWeight: FontWeight.w600)),
    );
  }

  void _editWeatherDialog(BuildContext context, StudioController c) {
    final maxCtrl = TextEditingController(text: c.tMax.toStringAsFixed(1));
    final minCtrl = TextEditingController(text: c.tMin.toStringAsFixed(1));
    final rhCtrl = TextEditingController(text: c.rhMean.toStringAsFixed(0));
    final rangeCtrl = TextEditingController(text: c.range.toStringAsFixed(0));
    final windCtrl = TextEditingController(text: c.wind.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: StudioColors.surface,
        title: const Text('تعديل بيانات الطقس الخارجي', style: TextStyle(color: StudioColors.brightText, fontSize: 15)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _numField(maxCtrl, 'العظمى نهاراً (°C)'),
              const SizedBox(height: 8),
              _numField(minCtrl, 'الصغرى ليلاً (°C)'),
              const SizedBox(height: 8),
              _numField(rhCtrl, 'متوسط الرطوبة الخارجية (%)'),
              const SizedBox(height: 8),
              _numField(rangeCtrl, 'المدى الحراري الافتراضي (°C)'),
              const SizedBox(height: 8),
              _numField(windCtrl, 'سرعة الرياح (م/ث)'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final mx = double.tryParse(maxCtrl.text) ?? c.tMax;
              final mn = double.tryParse(minCtrl.text) ?? c.tMin;
              final rh = double.tryParse(rhCtrl.text) ?? c.rhMean;
              final rg = double.tryParse(rangeCtrl.text) ?? c.range;
              final wd = double.tryParse(windCtrl.text) ?? c.wind;
              c.setWeather(
                maxT: mx,
                minT: math.min(mn, mx),
                rh: rh,
                dayRange: rg,
                windSpeed: wd,
                estimatedMin: false,
              );
              Navigator.pop(ctx);
            },
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
  }

  Widget _numField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: StudioColors.brightText, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: StudioColors.dimText, fontSize: 12),
        filled: true,
        fillColor: StudioColors.bg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _SimTabView extends StatelessWidget {
  final StudioController controller;
  final bool isActual;

  const _SimTabView({required this.controller, required this.isActual});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final res = isActual ? c.actResult : c.stdResult;
    final viewH = (MediaQuery.sizeOf(context).height * 0.38).clamp(235.0, 330.0);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _modeChip('مسقط', StudioViewMode.plan2d, c),
              const SizedBox(width: 6),
              _modeChip('مقطع', StudioViewMode.section, c),
              const SizedBox(width: 6),
              _modeChip('3D', StudioViewMode.view3d, c),
              const SizedBox(width: 10),
              _layerChip('محسوسة', StudioLayer.effective, c),
              const SizedBox(width: 4),
              _layerChip('حرارة', StudioLayer.temp, c),
              const SizedBox(width: 4),
              _layerChip('سرعة', StudioLayer.speed, c),
              const SizedBox(width: 4),
              _layerChip('رطوبة', StudioLayer.humidity, c),
              const SizedBox(width: 4),
              _layerChip('مناطق ميتة', StudioLayer.deadZones, c),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('الهواء', style: TextStyle(fontSize: 10)),
                selected: c.showAir,
                onSelected: (_) => c.toggleAir(),
              ),
              const SizedBox(width: 4),
              FilterChip(
                label: const Text('الطيور', style: TextStyle(fontSize: 10)),
                selected: c.showBirds,
                onSelected: (_) => c.toggleBirds(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        switch (c.view) {
          StudioViewMode.plan2d => PlanViewWidget(
              layout: c.layout,
              result: res,
              layer: c.layer,
              targetTemp: c.birds.targetTemp,
              idealSpeed: c.birds.idealAirSpeed,
              day: c.day,
              showAir: c.showAir,
              showBirds: c.showBirds,
              dayData: c.initialDayData,
              onFanTap: isActual ? c.toggleFan : null,
              onWindowTap: isActual ? (idx) => _openWindowSheet(context, c, idx) : null,
              height: viewH,
            ),
          StudioViewMode.section => SectionViewWidget(
              layout: c.layout,
              result: res,
              sectionX: c.sectionX,
              targetTemp: c.birds.targetTemp,
              day: c.day,
              onSectionXChanged: c.setSectionX,
              height: viewH,
            ),
          StudioViewMode.view3d => Barn3DView(
              layout: c.layout,
              result: res,
              layer: c.layer,
              targetTemp: c.birds.targetTemp,
              idealSpeed: c.birds.idealAirSpeed,
              day: c.day,
              showBirds: c.showBirds,
              height: viewH,
              onFanTap: isActual ? c.toggleFan : null,
              onWindowTap: isActual ? (idx) => _openWindowSheet(context, c, idx) : null,
              onFallback2D: () => c.setView(StudioViewMode.plan2d),
            ),
        },
        const SizedBox(height: 10),

        if (isActual) ...[
          QuickControlDock(controller: c),
          const SizedBox(height: 12),
        ],

        _KpiGrid(result: res, birdsTarget: c.birds.targetTemp),
        const SizedBox(height: 12),

        _CompanyTargetCard(controller: c),
        const SizedBox(height: 12),

        if (isActual)
          ScenarioControls(controller: c)
        else
          _StandardRationaleCard(result: res),
        const SizedBox(height: 12),

        _BulletsCard(
          title: 'التفسير الفيزيائي والحراري',
          icon: Icons.psychology_rounded,
          color: StudioColors.accent,
          items: res.insights,
        ),
        const SizedBox(height: 12),

        _BulletsCard(
          title: 'تشخيص توزيع القطيع',
          icon: Icons.pets_rounded,
          color: StudioColors.orange,
          items: res.chicks.diagnosis,
        ),
      ],
    );
  }

  void _openWindowSheet(BuildContext context, StudioController c, int winIndex) {
    if (winIndex < 0 || winIndex >= c.layout.windows.length) return;
    final w = c.layout.windows[winIndex];
    final maxCm = w.height * 100.0;

    showModalBottomSheet(
      context: context,
      backgroundColor: StudioColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: c,
        builder: (_, _) {
          final deg = winIndex < c.activeActual.windowAngleDeg.length
              ? c.activeActual.windowAngleDeg[winIndex]
              : 0.0;
          final openCm = w.height * math.sin(deg * math.pi / 180.0) * 100.0;
          final areaM2 = w.width * (openCm / 100.0);
          final res = c.actResult.lumped;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.window_rounded, color: StudioColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'شباك ${w.id} (${w.side == WallSide.left ? "أيسر" : "أيمن"} • ${w.centerX.toStringAsFixed(1)} م)',
                        style: const TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                    Text(
                      '${areaM2.toStringAsFixed(3)} م² | ${res.vJet.toStringAsFixed(1)} م/ث',
                      style: const TextStyle(color: StudioColors.green, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('زاوية الفتح: ${deg.toStringAsFixed(0)}°', style: const TextStyle(color: StudioColors.dimText, fontSize: 12)),
                Slider(
                  value: deg.clamp(0, 90),
                  min: 0,
                  max: 90,
                  activeColor: StudioColors.accent,
                  onChanged: (v) => c.setWindowAngle(winIndex, v),
                ),
                Text('الفتحة العمودية: ${openCm.toStringAsFixed(1)} سم (الأقصى ${maxCm.toStringAsFixed(0)} سم)',
                    style: const TextStyle(color: StudioColors.dimText, fontSize: 12)),
                Slider(
                  value: openCm.clamp(0, maxCm),
                  min: 0,
                  max: math.max(1.0, maxCm),
                  activeColor: StudioColors.green,
                  onChanged: (v) => c.setWindowOpeningCm(winIndex, v),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    _quickAngleBtn('مغلق 0°', () => c.setWindowAngle(winIndex, 0)),
                    _quickAngleBtn('ضيق 15°', () => c.setWindowAngle(winIndex, 15)),
                    _quickAngleBtn('نصف 45°', () => c.setWindowAngle(winIndex, 45)),
                    _quickAngleBtn('كامل 90°', () => c.setWindowAngle(winIndex, 90)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final targets = <int>[];
                      for (int i = 0; i < c.layout.windows.length; i++) {
                        final win = c.layout.windows[i];
                        if (!c.layout.broodingActive ||
                            (win.centerX >= c.layout.domainX0 && win.centerX <= c.layout.domainX1)) {
                          targets.add(i);
                        }
                      }
                      c.setWindowsAngleBatch(targets, deg);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.select_all_rounded, size: 16),
                    label: Text(
                      c.layout.broodingActive
                          ? 'تطبيق على كل شبابيك التحضين'
                          : 'تطبيق على كل الشبابيك',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _quickAngleBtn(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label, style: const TextStyle(color: StudioColors.brightText, fontSize: 11)),
      backgroundColor: StudioColors.card,
      onPressed: onTap,
    );
  }

  Widget _modeChip(String label, StudioViewMode m, StudioController c) {
    final sel = c.view == m;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 11, color: sel ? StudioColors.bg : StudioColors.brightText)),
      selected: sel,
      selectedColor: StudioColors.accent,
      backgroundColor: StudioColors.card,
      onSelected: (_) => c.setView(m),
    );
  }

  Widget _layerChip(String label, StudioLayer l, StudioController c) {
    final sel = c.layer == l;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 10, color: sel ? StudioColors.bg : StudioColors.dimText)),
      selected: sel,
      selectedColor: StudioColors.green,
      backgroundColor: StudioColors.surface,
      onSelected: (_) => c.setLayer(l),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final SimulationResult result;
  final double birdsTarget;

  const _KpiGrid({required this.result, required this.birdsTarget});

  @override
  Widget build(BuildContext context) {
    final l = result.lumped;
    final f = result.field;
    final ch = result.chicks;
    final teDiff = (ch.birdAvgEffectiveTemp - birdsTarget).abs();
    final teColor = teDiff <= 1.5
        ? StudioColors.green
        : (teDiff <= 3.0 ? StudioColors.orange : StudioColors.red);
    final deadColor = f.deadZonePercent < 10
        ? StudioColors.green
        : (f.deadZonePercent < 20 ? StudioColors.orange : StudioColors.red);
    final heatHasDeficit = l.heatingDeficitKw > 0.5;

    final cards = [
      ('المحسوسة', '${ch.birdAvgEffectiveTemp.toStringAsFixed(1)}°C', teColor),
      ('الداخلية', '${ch.birdAvgTemp.toStringAsFixed(1)}°C', StudioColors.brightText),
      ('الرطوبة', '${ch.birdAvgRh.toStringAsFixed(0)}%', StudioColors.accent),
      ('السرعة (طيور)', '${ch.birdAvgAirSpeed.toStringAsFixed(2)} م/ث', StudioColors.accent),
      ('ACH / التبديل', '${l.ach.toStringAsFixed(1)}/س • ${l.exchangeMinutes.toStringAsFixed(1)} د', StudioColors.green),
      ('المناطق الميتة', '${f.deadZonePercent.toStringAsFixed(0)}%', deadColor),
      ('الضغط / السقوط', '${l.deltaP.toStringAsFixed(0)} Pa / ${l.dropPointM.toStringAsFixed(1)} م', StudioColors.purple),
      (
        heatHasDeficit ? 'التدفئة (عجز ⚠️)' : 'التدفئة (مطلوب)',
        heatHasDeficit
            ? '${l.heatersKw.toStringAsFixed(1)} / ${l.requiredHeatKw.toStringAsFixed(1)} kW'
            : '${l.requiredHeatKw.toStringAsFixed(1)} kW',
        heatHasDeficit ? StudioColors.red : StudioColors.orange,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 58,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (_, i) {
        final (title, val, col) = cards[i];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: StudioColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: StudioColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(color: StudioColors.dimText, fontSize: 10)),
              const SizedBox(height: 2),
              Text(val, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 12.5)),
            ],
          ),
        );
      },
    );
  }
}

class _CompanyTargetCard extends StatelessWidget {
  final StudioController controller;

  const _CompanyTargetCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final b = controller.birds;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: StudioColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: StudioColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, color: StudioColors.green, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'مطلوب الشركة لهذا العمر (${b.feedPhase})',
                  style: const TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _stat('الحرارة المطلوبة', '${b.targetTemp.toStringAsFixed(1)}°C'),
              _stat('الرطوبة المثالية', '${b.targetRh.toStringAsFixed(0)}%'),
              _stat('الوزن', '${(b.weightKg * 1000).toStringAsFixed(0)} جم'),
              _stat('العلف/طائر', '${b.feedGPerBird.toStringAsFixed(0)} جم'),
              _stat('الماء/طائر', '${b.waterMlPerBird.toStringAsFixed(0)} مل'),
              _stat('التهوية الدنيا', '${b.minVentCmh.toStringAsFixed(0)} م³/س'),
              _stat('سرعة الهواء المثالية', '${b.idealAirSpeed.toStringAsFixed(2)} م/ث'),
              if (b.fcrTarget > 0) _stat('FCR المستهدف', b.fcrTarget.toStringAsFixed(2)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: StudioColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: const TextStyle(color: StudioColors.dimText, fontSize: 10)),
          Text(v, style: const TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}

class _StandardRationaleCard extends StatelessWidget {
  final SimulationResult result;

  const _StandardRationaleCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final sc = result.scenario;
    final l = result.lumped;
    final openWins = sc.windowAngleDeg.where((a) => a > 0.5).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: StudioColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: StudioColors.green.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: StudioColors.green, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'وصفة التشغيل القياسية (${l.modeLabel})',
                  style: const TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _recipeTag('الشفاطات', '${sc.runningFanCount}'),
              _recipeTag(
                'التايمر (300ث)',
                sc.timerEnabled
                    ? '${sc.timerOnSec.toStringAsFixed(0)}ث تشغيل / ${(sc.timerCycleSec - sc.timerOnSec).toStringAsFixed(0)}ث إيقاف'
                    : 'مستمر 100%',
              ),
              _recipeTag(
                'الشبابيك',
                '$openWins شباك • ${l.avgWindowAngleDeg.toStringAsFixed(0)}° (${l.avgWindowOpenCm.toStringAsFixed(1)} سم)',
              ),
              _recipeTag('الضغط / الدخول', '${l.deltaP.toStringAsFixed(1)} Pa • ${l.vJet.toStringAsFixed(1)} م/ث'),
              _recipeTag('الرمية / ACH', '${l.throwM.toStringAsFixed(1)} م • ${l.ach.toStringAsFixed(1)}/س'),
              _recipeTag(
                'التدفئة المطلوبة',
                '${l.requiredHeatKw.toStringAsFixed(1)} kW (${(l.requiredHeatKw / 12.8).toStringAsFixed(1)} كجم غاز/س)',
              ),
            ],
          ),
          if (l.heatingDeficitKw > 0.5) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: StudioColors.red.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: StudioColors.red.withValues(alpha: 0.5)),
              ),
              child: Text(
                '⚠️ عجز تدفئة ${l.heatingDeficitKw.toStringAsFixed(1)} kW — قدرة الدفايات المسجلة داخل التحضين غير كافية للوصول لدرجة الهدف.',
                style: const TextStyle(color: StudioColors.red, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...sc.rationale.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $r', style: const TextStyle(color: StudioColors.dimText, fontSize: 11.5)),
              )),
        ],
      ),
    );
  }

  Widget _recipeTag(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: StudioColors.card,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: const TextStyle(color: StudioColors.dimText, fontSize: 9.5)),
          Text(v, style: const TextStyle(color: StudioColors.accent, fontWeight: FontWeight.bold, fontSize: 11)),
        ],
      ),
    );
  }
}

class _BulletsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  const _BulletsCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: StudioColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: StudioColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('• $item', style: const TextStyle(color: StudioColors.dimText, fontSize: 12, height: 1.4)),
              )),
        ],
      ),
    );
  }
}

class _CompareTabView extends StatelessWidget {
  final StudioController controller;

  const _CompareTabView({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('القياسي (الشركة)', style: TextStyle(color: StudioColors.green, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 6),
        PlanViewWidget(
          layout: c.layout,
          result: c.stdResult,
          layer: c.layer,
          targetTemp: c.birds.targetTemp,
          idealSpeed: c.birds.idealAirSpeed,
          day: c.day,
          showAir: c.showAir,
          showBirds: c.showBirds,
          height: 190,
        ),
        const SizedBox(height: 12),
        const Text('تشغيلي الحالي', style: TextStyle(color: StudioColors.accent, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 6),
        PlanViewWidget(
          layout: c.layout,
          result: c.actResult,
          layer: c.layer,
          targetTemp: c.birds.targetTemp,
          idealSpeed: c.birds.idealAirSpeed,
          day: c.day,
          showAir: c.showAir,
          showBirds: c.showBirds,
          height: 190,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: StudioColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: StudioColors.border),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  Expanded(flex: 3, child: Text('المؤشر', style: TextStyle(color: StudioColors.dimText, fontSize: 11))),
                  Expanded(flex: 2, child: Text('القياسي', style: TextStyle(color: StudioColors.green, fontSize: 11))),
                  Expanded(flex: 2, child: Text('تشغيلي', style: TextStyle(color: StudioColors.accent, fontSize: 11))),
                  Expanded(flex: 2, child: Text('الفرق', style: TextStyle(color: StudioColors.dimText, fontSize: 11))),
                ],
              ),
              const Divider(color: StudioColors.border),
              ...c.compareItems.map((item) {
                final col = switch (item.status) {
                  CompareStatus.good => StudioColors.green,
                  CompareStatus.warn => StudioColors.orange,
                  CompareStatus.bad => StudioColors.red,
                };
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          '${item.label} (${item.unit})',
                          style: const TextStyle(color: StudioColors.brightText, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(item.stdValue, style: const TextStyle(color: StudioColors.dimText, fontSize: 11)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(item.actValue, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(item.delta, style: TextStyle(color: col, fontSize: 11)),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

enum _PlanMetric { temp, rh, co2, heat }

class _Plan24hTabView extends StatefulWidget {
  final StudioController controller;

  const _Plan24hTabView({required this.controller});

  @override
  State<_Plan24hTabView> createState() => _Plan24hTabViewState();
}

class _Plan24hTabViewState extends State<_Plan24hTabView> {
  _PlanMetric _metric = _PlanMetric.temp;

  @override
  Widget build(BuildContext context) {
    final rows = widget.controller.planRows;
    if (rows.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final target = widget.controller.birds.targetTemp;

    List<FlSpot> spots(double Function(HourRow r) fn) =>
        rows.map((r) => FlSpot(r.hour.toDouble(), fn(r))).toList();

    final List<LineChartBarData> bars;
    final String unit;
    switch (_metric) {
      case _PlanMetric.temp:
        unit = '°';
        bars = [
          LineChartBarData(
            spots: spots((r) => r.weather.tOut),
            color: StudioColors.orange,
            barWidth: 1.8,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((_) => target),
            color: StudioColors.green,
            dashArray: [4, 4],
            barWidth: 1.5,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((r) => r.stdResult.ti),
            color: StudioColors.accent,
            barWidth: 2.2,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((r) => r.actResult.ti),
            color: StudioColors.purple,
            dashArray: [6, 3],
            barWidth: 3.0,
            dotData: const FlDotData(show: false),
          ),
        ];
        break;
      case _PlanMetric.rh:
        unit = '%';
        bars = [
          LineChartBarData(
            spots: spots((r) => r.weather.rhOut),
            color: StudioColors.orange,
            barWidth: 1.8,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((r) => r.stdResult.rhi),
            color: StudioColors.accent,
            barWidth: 2.2,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((r) => r.actResult.rhi),
            color: StudioColors.purple,
            dashArray: [6, 3],
            barWidth: 3.0,
            dotData: const FlDotData(show: false),
          ),
        ];
        break;
      case _PlanMetric.co2:
        unit = '';
        bars = [
          LineChartBarData(
            spots: spots((r) => r.stdResult.co2Ppm),
            color: StudioColors.accent,
            barWidth: 2.2,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((r) => r.actResult.co2Ppm),
            color: StudioColors.purple,
            dashArray: [6, 3],
            barWidth: 3.0,
            dotData: const FlDotData(show: false),
          ),
        ];
        break;
      case _PlanMetric.heat:
        unit = 'kW';
        bars = [
          LineChartBarData(
            spots: spots((r) => r.stdResult.requiredHeatKw),
            color: StudioColors.accent,
            barWidth: 2.2,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots((r) => r.actResult.requiredHeatKw),
            color: StudioColors.purple,
            dashArray: [6, 3],
            barWidth: 3.0,
            dotData: const FlDotData(show: false),
          ),
        ];
        break;
    }

    final merged = <(int start, int end, HourRow sample)>[];
    for (final r in rows) {
      if (merged.isEmpty) {
        merged.add((r.hour, r.hour, r));
      } else {
        final prev = merged.last.$3;
        final sameFans = prev.stdScenario.runningFanCount == r.stdScenario.runningFanCount;
        final samePad = prev.stdScenario.padWaterOn == r.stdScenario.padWaterOn;
        final sameTimer = prev.stdScenario.timerEnabled == r.stdScenario.timerEnabled &&
            (prev.stdScenario.timerOnSec - r.stdScenario.timerOnSec).abs() < 10.0;
        final sameAngle = (prev.stdResult.avgWindowAngleDeg - r.stdResult.avgWindowAngleDeg).abs() < 5.0;
        final sameHeat = (prev.stdResult.requiredHeatKw - r.stdResult.requiredHeatKw).abs() < 5.0;
        if (sameFans && samePad && sameTimer && sameAngle && sameHeat) {
          merged[merged.length - 1] = (merged.last.$1, r.hour, prev);
        } else {
          merged.add((r.hour, r.hour, r));
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SegmentedButton<_PlanMetric>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _PlanMetric.temp, label: Text('حرارة', style: TextStyle(fontSize: 10.5))),
            ButtonSegment(value: _PlanMetric.rh, label: Text('رطوبة', style: TextStyle(fontSize: 10.5))),
            ButtonSegment(value: _PlanMetric.co2, label: Text('CO₂', style: TextStyle(fontSize: 10.5))),
            ButtonSegment(value: _PlanMetric.heat, label: Text('تدفئة kW', style: TextStyle(fontSize: 10.5))),
          ],
          selected: {_metric},
          onSelectionChanged: (s) => setState(() => _metric = s.first),
        ),
        const SizedBox(height: 10),
        Container(
          height: 230,
          padding: const EdgeInsets.fromLTRB(8, 14, 14, 8),
          decoration: BoxDecoration(
            color: StudioColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: StudioColors.border),
          ),
          child: LineChart(
            LineChartData(
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (spots) => spots.map((s) {
                    return LineTooltipItem(
                      'س${s.x.toInt()}: ${s.y.toStringAsFixed(1)}$unit',
                      TextStyle(color: s.bar.color ?? Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                    );
                  }).toList(),
                ),
              ),
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 4,
                    getTitlesWidget: (v, _) => Text(
                      '${v.toInt()}',
                      style: const TextStyle(color: StudioColors.dimText, fontSize: 10),
                    ),
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (v, _) => Text(
                      '${v.toInt()}$unit',
                      style: const TextStyle(color: StudioColors.dimText, fontSize: 9.5),
                    ),
                  ),
                ),
              ),
              lineBarsData: bars,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children: [
            if (_metric == _PlanMetric.temp || _metric == _PlanMetric.rh)
              const _LegendDot('خارجي', StudioColors.orange),
            if (_metric == _PlanMetric.temp)
              const _LegendDot('مطلوب', StudioColors.green),
            const _LegendDot('قياسي', StudioColors.accent),
            const _LegendDot('تشغيلي (متقطع)', StudioColors.purple),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: StudioColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: StudioColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'جدول التشغيل القياسي على مدار 24 ساعة',
                style: TextStyle(color: StudioColors.brightText, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  SizedBox(width: 48, child: Text('الفترة', style: TextStyle(color: StudioColors.dimText, fontSize: 10))),
                  Expanded(flex: 3, child: Text('الشفاطات والتايمر', style: TextStyle(color: StudioColors.dimText, fontSize: 10))),
                  Expanded(flex: 2, child: Text('الشباك', style: TextStyle(color: StudioColors.dimText, fontSize: 10))),
                  SizedBox(width: 48, child: Text('تدفئة', style: TextStyle(color: StudioColors.dimText, fontSize: 10))),
                  SizedBox(width: 42, child: Text('حرارة', style: TextStyle(color: StudioColors.dimText, fontSize: 10))),
                ],
              ),
              const Divider(color: StudioColors.border),
              ...merged.map((m) {
                final (sH, eH, r) = m;
                final rangeLabel = sH == eH
                    ? '${sH.toString().padLeft(2, '0')}:00'
                    : '${sH.toString().padLeft(2, '0')}–${eH.toString().padLeft(2, '0')}';
                final sc = r.stdScenario;
                final res = r.stdResult;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(rangeLabel, style: const TextStyle(color: StudioColors.accent, fontSize: 10.5, fontWeight: FontWeight.bold)),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          '${sc.runningFanCount} ش'
                          '${sc.timerEnabled ? " (${sc.timerOnSec.toStringAsFixed(0)}/300ث)" : ""}'
                          '${sc.padWaterOn ? "+تبريد" : ""}',
                          style: const TextStyle(color: StudioColors.brightText, fontSize: 10.5),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${res.avgWindowAngleDeg.toStringAsFixed(0)}° / ${res.avgWindowOpenCm.toStringAsFixed(0)}سم',
                          style: const TextStyle(color: StudioColors.dimText, fontSize: 10),
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          '${res.requiredHeatKw.toStringAsFixed(0)} kW',
                          style: TextStyle(
                            color: res.heatingDeficitKw > 0.5 ? StudioColors.red : StudioColors.orange,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 42,
                        child: Text(
                          '${res.ti.toStringAsFixed(1)}°',
                          style: const TextStyle(color: StudioColors.green, fontSize: 10.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 3, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: StudioColors.dimText, fontSize: 10)),
      ],
    );
  }
}
