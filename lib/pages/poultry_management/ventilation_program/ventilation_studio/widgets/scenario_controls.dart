// scenario_controls.dart
// شريط التحكم السريع الملاصق للخريطة + لوحة التحكم المتقدمة للتشغيل الفعلي

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/barn_data.dart';
import '../engine/barn_layout.dart';
import '../engine/climate_engine.dart';
import '../engine/scenario.dart';
import '../studio_controller.dart';
import 'palettes.dart';

/// شريط التحكم السريع الملاصق لمنطقة العرض في وضع تشغيلي
class QuickControlDock extends StatelessWidget {
  final StudioController controller;

  const QuickControlDock({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final sc = c.activeActual;
    final res = c.actResult.lumped;
    final layout = c.layout;

    final openIndices = <int>[];
    for (int i = 0; i < sc.windowAngleDeg.length; i++) {
      if (sc.windowAngleDeg[i] > 0.5) openIndices.add(i);
    }
    final avgAngle = openIndices.isNotEmpty
        ? openIndices.map((i) => sc.windowAngleDeg[i]).reduce((a, b) => a + b) / openIndices.length
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: StudioColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: StudioColors.accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (layout.fans.isNotEmpty) ...[
            const Text(
              'الشفاطات (اضغط للتشغيل/الفصل):',
              style: TextStyle(color: StudioColors.dimText, fontSize: 10.5),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(layout.fans.length, (i) {
                  final on = i < sc.fanOn.length && sc.fanOn[i];
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: InkWell(
                      onTap: () => c.toggleFan(i),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: on
                              ? StudioColors.green.withValues(alpha: 0.2)
                              : StudioColors.card,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: on ? StudioColors.green : StudioColors.border,
                          ),
                        ),
                        child: Text(
                          'ش${i + 1}',
                          style: TextStyle(
                            color: on ? StudioColors.green : StudioColors.dimText,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
          ],

          if (layout.windows.isNotEmpty) ...[
            Row(
              children: [
                Text(
                  'زاوية الشبابيك (${avgAngle.toStringAsFixed(0)}°)',
                  style: const TextStyle(color: StudioColors.brightText, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  '${openIndices.length} شباك | ${res.avgWindowOpenCm.toStringAsFixed(1)} سم | '
                  '${res.openWindowAreaM2.toStringAsFixed(2)} م² | ${res.vJet.toStringAsFixed(1)} م/ث',
                  style: const TextStyle(color: StudioColors.accent, fontSize: 10),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: avgAngle.clamp(0.0, 90.0),
                min: 0.0,
                max: 90.0,
                activeColor: StudioColors.accent,
                onChanged: (deg) {
                  final target = openIndices.isNotEmpty
                      ? openIndices
                      : List<int>.generate(layout.windows.length, (i) => i);
                  c.setWindowsAngleBatch(target, deg);
                },
              ),
            ),
          ],

          // أزرار تبديل سريعة للتايمر والتبريد والتدفئة
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (sc.runningFanCount > 0)
                FilterChip(
                  label: Text(
                    sc.timerEnabled
                        ? 'تايمر ${sc.timerOnSec.toStringAsFixed(0)}/${sc.timerCycleSec.toStringAsFixed(0)}ث'
                        : 'تايمر',
                    style: const TextStyle(fontSize: 10),
                  ),
                  selected: sc.timerEnabled,
                  onSelected: (v) => c.setTimer(enabled: v),
                ),
              if (layout.hasCoolingPad)
                FilterChip(
                  label: const Text('خلايا التبريد', style: TextStyle(fontSize: 10)),
                  selected: sc.padWaterOn,
                  onSelected: c.setPad,
                ),
              if (layout.heaters.isNotEmpty)
                FilterChip(
                  label: Text(
                    sc.heaterMode == HeaterMode.off ? 'التدفئة: إيقاف' : 'التدفئة: شغالة',
                    style: const TextStyle(fontSize: 10),
                  ),
                  selected: sc.heaterMode != HeaterMode.off,
                  onSelected: (v) => c.setHeaterMode(
                    v ? HeaterMode.thermostat : HeaterMode.off,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ScenarioControls extends StatefulWidget {
  final StudioController controller;

  const ScenarioControls({super.key, required this.controller});

  @override
  State<ScenarioControls> createState() => _ScenarioControlsState();
}

class _ScenarioControlsState extends State<ScenarioControls> {
  bool _broodingWinsOnly = true;
  bool _showVfdSpeeds = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final sc = c.activeActual;
    final layout = c.layout;
    final isOpenBarn = layout.barnType == BarnType.open;

    final openIndices = <int>[];
    for (int i = 0; i < sc.windowAngleDeg.length; i++) {
      if (sc.windowAngleDeg[i] > 0.5) openIndices.add(i);
    }
    final avgAngle = openIndices.isNotEmpty
        ? openIndices.map((i) => sc.windowAngleDeg[i]).reduce((a, b) => a + b) / openIndices.length
        : 0.0;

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
              const Icon(Icons.tune_rounded, color: StudioColors.accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'إعدادات التشغيل (${c.isDayPeriod ? "فترة النهار" : "فترة الليل"})',
                  style: const TextStyle(
                    color: StudioColors.brightText,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: c.copyStandardToActual,
                icon: const Icon(Icons.content_copy_rounded, size: 15),
                label: const Text('نسخ القياسي', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
          const Divider(color: StudioColors.border, height: 18),

          // 1. الشفاطات + التايمر + VFD
          if (layout.fans.isNotEmpty) ...[
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'عدد الشفاطات الشغالة',
                    style: TextStyle(color: StudioColors.brightText, fontSize: 12),
                  ),
                ),
                _stepperBtn(Icons.remove, () => c.setFanCount(sc.runningFanCount - 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '${sc.runningFanCount} / ${layout.fans.length}',
                    style: const TextStyle(
                      color: StudioColors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                _stepperBtn(Icons.add, () => c.setFanCount(sc.runningFanCount + 1)),
              ],
            ),
            const SizedBox(height: 6),

            if (sc.runningFanCount > 0) ...[
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  'تشغيل التايمر على الشفاط الأخير',
                  style: TextStyle(color: StudioColors.brightText, fontSize: 12),
                ),
                value: sc.timerEnabled,
                activeThumbColor: StudioColors.accent,
                onChanged: (v) => c.setTimer(enabled: v),
              ),
              if (sc.timerEnabled) ...[
                _sliderRow(
                  label: 'زمن التشغيل: ${sc.timerOnSec.toStringAsFixed(0)} ث',
                  value: sc.timerOnSec.clamp(10, sc.timerCycleSec),
                  min: 10,
                  max: math.max(30, sc.timerCycleSec),
                  onChanged: (v) => c.setTimer(enabled: true, onSec: v),
                ),
                _sliderRow(
                  label: 'زمن الدورة: ${sc.timerCycleSec.toStringAsFixed(0)} ث',
                  value: sc.timerCycleSec.clamp(60, 600),
                  min: 60,
                  max: 600,
                  onChanged: (v) => c.setTimer(enabled: true, cycleSec: v),
                ),
              ],
              InkWell(
                onTap: () => setState(() => _showVfdSpeeds = !_showVfdSpeeds),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        _showVfdSpeeds ? Icons.expand_less : Icons.expand_more,
                        color: StudioColors.dimText,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'سرعات الشفاطات (VFD)',
                        style: TextStyle(color: StudioColors.dimText, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showVfdSpeeds)
                ...List.generate(layout.fans.length, (i) {
                  if (i >= sc.fanOn.length || !sc.fanOn[i]) return const SizedBox.shrink();
                  final sp = i < sc.fanSpeedPct.length ? sc.fanSpeedPct[i] : 100.0;
                  return _sliderRow(
                    label: 'شفاط ${i + 1}: ${sp.toStringAsFixed(0)}%',
                    value: sp.clamp(20, 100),
                    min: 20,
                    max: 100,
                    onChanged: (v) => c.setFanSpeed(i, v),
                  );
                }),
            ],
            const Divider(color: StudioColors.border, height: 18),
          ],

          // 2. الشبابيك بالزاوية والمجموعات أو الستارة
          if (isOpenBarn) ...[
            finalPctSlider(c, sc),
            _sliderRow(
              label: 'سرعة الرياح: ${c.wind.toStringAsFixed(1)} م/ث',
              value: c.wind,
              min: 0,
              max: 10,
              onChanged: (v) => c.setWind(v),
            ),
          ] else if (layout.windows.isNotEmpty) ...[
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'الشبابيك المفتوحة (أو انقر على المسقط)',
                    style: TextStyle(color: StudioColors.brightText, fontSize: 12),
                  ),
                ),
                _stepperBtn(
                  Icons.remove,
                  () => c.setWindowsEven(
                    openIndices.length - 1,
                    avgAngle > 0 ? avgAngle : 30.0,
                    broodingOnly: _broodingWinsOnly,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '${openIndices.length} / ${layout.windows.length}',
                    style: const TextStyle(color: StudioColors.accent, fontWeight: FontWeight.bold),
                  ),
                ),
                _stepperBtn(
                  Icons.add,
                  () => c.setWindowsEven(
                    openIndices.length + 1,
                    avgAngle > 0 ? avgAngle : 30.0,
                    broodingOnly: _broodingWinsOnly,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _presetChip('الكل', () {
                  final all = List<int>.generate(layout.windows.length, (i) => i);
                  c.setWindowsAngleBatch(all, avgAngle > 0 ? avgAngle : 30.0);
                }),
                if (layout.broodingActive)
                  _presetChip('التحضين', () {
                    c.setWindowsEven(layout.windows.length, avgAngle > 0 ? avgAngle : 30.0, broodingOnly: true);
                  }),
                _presetChip('يمين', () {
                  final r = <int>[];
                  for (int i = 0; i < layout.windows.length; i++) {
                    if (layout.windows[i].side == WallSide.right) r.add(i);
                  }
                  c.setWindowsAngleBatch(r, avgAngle > 0 ? avgAngle : 30.0);
                }),
                _presetChip('يسار', () {
                  final l = <int>[];
                  for (int i = 0; i < layout.windows.length; i++) {
                    if (layout.windows[i].side == WallSide.left) l.add(i);
                  }
                  c.setWindowsAngleBatch(l, avgAngle > 0 ? avgAngle : 30.0);
                }),
                _presetChip('تبادلي', () {
                  c.setWindowsEven((layout.windows.length / 2).ceil(), avgAngle > 0 ? avgAngle : 30.0, broodingOnly: _broodingWinsOnly);
                }),
                _presetChip('إغلاق الكل', () {
                  final all = List<int>.generate(layout.windows.length, (i) => i);
                  c.setWindowsAngleBatch(all, 0.0);
                }),
              ],
            ),
            const SizedBox(height: 6),
            _sliderRow(
              label: 'زاوية الفتح: ${avgAngle.toStringAsFixed(0)}° (${c.actResult.lumped.avgWindowOpenCm.toStringAsFixed(1)} سم)',
              value: avgAngle.clamp(0, 90),
              min: 0,
              max: 90,
              onChanged: (v) => c.setWindowsEven(
                math.max(1, openIndices.length),
                v,
                broodingOnly: _broodingWinsOnly,
              ),
            ),
            if (layout.broodingActive)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  'داخل منطقة التحضين فقط',
                  style: TextStyle(color: StudioColors.dimText, fontSize: 11),
                ),
                value: _broodingWinsOnly,
                activeColor: StudioColors.accent,
                onChanged: (v) {
                  setState(() => _broodingWinsOnly = v ?? true);
                  c.setWindowsEven(
                    openIndices.length,
                    avgAngle,
                    broodingOnly: _broodingWinsOnly,
                  );
                },
              ),
          ],

          // 3. خلايا التبريد والتقليب
          if (layout.hasCoolingPad) ...[
            const Divider(color: StudioColors.border, height: 18),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'فتح مدخل التبريد النفقي',
                style: TextStyle(color: StudioColors.brightText, fontSize: 12),
              ),
              value: sc.tunnelInletOpen,
              activeThumbColor: StudioColors.accent,
              onChanged: c.setTunnelInlet,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'تشغيل مياه خلايا التبريد',
                style: TextStyle(color: StudioColors.brightText, fontSize: 12),
              ),
              value: sc.padWaterOn,
              activeThumbColor: StudioColors.accent,
              onChanged: c.setPad,
            ),
          ],

          if (layout.circFans.isNotEmpty)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'مراوح التقليب (${layout.circFans.length})',
                style: const TextStyle(color: StudioColors.brightText, fontSize: 12),
              ),
              value: sc.circFansOn,
              activeThumbColor: StudioColors.purple,
              onChanged: c.setCirc,
            ),

          // 4. الهيترات
          if (layout.heaters.isNotEmpty) ...[
            const Divider(color: StudioColors.border, height: 18),
            const Text(
              'نظام التدفئة (الهيترات)',
              style: TextStyle(color: StudioColors.brightText, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<HeaterMode>(
              segments: const [
                ButtonSegment(value: HeaterMode.off, label: Text('إيقاف', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: HeaterMode.thermostat, label: Text('ثرموستات', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: HeaterMode.manual, label: Text('يدوي', style: TextStyle(fontSize: 11))),
              ],
              selected: {sc.heaterMode},
              onSelectionChanged: (s) => c.setHeaterMode(s.first),
            ),
            const SizedBox(height: 8),
            if (sc.heaterMode == HeaterMode.thermostat)
              _sliderRow(
                label: 'ضبط الحرارة: ${sc.heaterSetpoint.toStringAsFixed(1)}°C',
                value: sc.heaterSetpoint.clamp(18, 36),
                min: 18,
                max: 36,
                onChanged: (v) => c.setHeaterMode(HeaterMode.thermostat, setpoint: v),
              ),
            if (sc.heaterMode == HeaterMode.manual)
              Row(
                children: [
                  const Expanded(
                    child: Text('عدد الهيترات الشغالة', style: TextStyle(color: StudioColors.dimText, fontSize: 12)),
                  ),
                  _stepperBtn(
                    Icons.remove,
                    () => c.setHeaterMode(HeaterMode.manual, count: sc.heatersOnCount - 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${sc.heatersOnCount} / ${layout.heaters.length}',
                      style: const TextStyle(color: StudioColors.orange, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _stepperBtn(
                    Icons.add,
                    () => c.setHeaterMode(HeaterMode.manual, count: sc.heatersOnCount + 1),
                  ),
                ],
              ),
          ],

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: c.isSaving
                  ? null
                  : () async {
                      final ok = await c.saveActual();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok ? 'تم حفظ تشغيل اليوم بنجاح' : 'تعذر الحفظ'),
                          backgroundColor: ok ? StudioColors.green : StudioColors.red,
                        ),
                      );
                    },
              icon: const Icon(Icons.save_rounded, size: 18),
              label: Text(c.isSaving ? 'جاري الحفظ...' : 'حفظ كتشغيل اليوم'),
              style: ElevatedButton.styleFrom(
                backgroundColor: StudioColors.accent,
                foregroundColor: StudioColors.bg,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget finalPctSlider(StudioController c, VentScenario sc) {
    final pct = sc.windowOpen.isNotEmpty
        ? sc.windowOpen.reduce((a, b) => a + b) / sc.windowOpen.length
        : 0.0;
    return _sliderRow(
      label: 'فتح الستارة: ${pct.toStringAsFixed(0)}%',
      value: pct.clamp(0, 100),
      min: 0,
      max: 100,
      onChanged: c.setCurtain,
    );
  }

  Widget _presetChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 10, color: StudioColors.brightText)),
      backgroundColor: StudioColors.card,
      side: const BorderSide(color: StudioColors.border),
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
    );
  }

  Widget _stepperBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: StudioColors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: StudioColors.border),
        ),
        child: Icon(icon, color: StudioColors.brightText, size: 16),
      ),
    );
  }

  Widget _sliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: StudioColors.dimText, fontSize: 11)),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: StudioColors.accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
