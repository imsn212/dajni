// viz_controls.dart — شريط أدوات التحكم في المحاكاة (V3)
// V3: toggle إخفاء/إظهار البيانات بالضغط المزدوج على الـ chip المفعّل
import 'package:flutter/material.dart';
import '../controllers/viz_controller.dart';
import '../models/viz_data.dart';
import '../utils/viz_colors.dart';

class VizControls extends StatelessWidget {
  final VizController controller;
  final VoidCallback onChanged;
  final bool isPaused;
  final VoidCallback onTogglePause;

  const VizControls({
    super.key,
    required this.controller,
    required this.onChanged,
    this.isPaused = false,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1520),
        border: Border(top: BorderSide(color: Color(0xFF1A2A3A), width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── صف الأزرار الرئيسية ──
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              // ✅ زر تشغيل/إيقاف
              _pauseButton(),
              const SizedBox(width: 8),
              // ✅ V3: ضغطة واحدة = تفعيل، ضغطة ثانية على المفعّل = إخفاء
              _heatmapChip(
                '🌡 حرارة',
                VizHeatmapType.temperature,
                controller,
                onChanged,
              ),
              _heatmapChip(
                '💧 رطوبة',
                VizHeatmapType.humidity,
                controller,
                onChanged,
              ),
              _heatmapChip(
                '💨 سرعة',
                VizHeatmapType.airSpeed,
                controller,
                onChanged,
              ),
              _heatmapChip(
                '📊 ضغط',
                VizHeatmapType.pressure,
                controller,
                onChanged,
              ),
              const SizedBox(width: 8),
              _chip('🔵 جسيمات', controller.showParticles, () {
                controller.toggleParticles(); onChanged();
              }),
              _chip('🐥 طيور', controller.showBirds, () {
                controller.toggleBirds(); onChanged();
              }),
            ]),
          ),
          const SizedBox(height: 6),
          // ── معلومات سريعة ──
          Row(children: [
            _info('شفاطات', '${controller.config.runningFanCount}/${controller.config.fans.length}'),
            _info('سرعة', '${controller.config.avgAirSpeed.toStringAsFixed(2)} م/ث'),
            _info('خارجي', '${controller.config.outsideTemp.toStringAsFixed(0)}°C'),
            _info('FPS', controller.fps.toStringAsFixed(0)),
          ]),
          // ✅ ملخص تحليل Dead Zones
          _buildDeadZoneSummary(),
          // ✅ V3: شريط بيان الـ toggle عند الإخفاء
          if (!controller.showHeatmap)
            _buildHiddenHeatmapBadge(),
        ],
      ),
    );
  }

  // ✅ V3: Chip الخريطة مع منطق toggle مزدوج
  Widget _heatmapChip(
    String label,
    VizHeatmapType type,
    VizController ctrl,
    VoidCallback onChanged,
  ) {
    final isActiveType = ctrl.heatmapType == type;
    final isVisible = ctrl.showHeatmap;
    // مفعّل وظاهر = active
    // مفعّل لكن مخفي = خافت مع أيقونة eye-off
    // غير مفعّل = inactive
    final isActive = isActiveType && isVisible;
    final isHidden = isActiveType && !isVisible;

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: GestureDetector(
        onTap: () {
          if (isActiveType && isVisible) {
            // ضغطة ثانية على المفعّل → إخفاء
            ctrl.toggleHeatmap();
          } else if (isActiveType && !isVisible) {
            // ضغطة على المخفي → إظهار
            ctrl.toggleHeatmap();
          } else {
            // تفعيل نوع جديد
            ctrl.setHeatmap(type);
          }
          onChanged();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isActive
                ? VizColors.teal.withOpacity(0.2)
                : isHidden
                    ? VizColors.teal.withOpacity(0.07)
                    : const Color(0xFF162030),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive
                  ? VizColors.teal
                  : isHidden
                      ? VizColors.teal.withOpacity(0.3)
                      : const Color(0xFF2A3A4A),
              width: 1,
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? VizColors.teal
                    : isHidden
                        ? VizColors.teal.withOpacity(0.5)
                        : VizColors.labelDim,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isHidden) ...[
              const SizedBox(width: 3),
              Icon(
                Icons.visibility_off_rounded,
                size: 10,
                color: VizColors.teal.withOpacity(0.5),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  // بادج يوضح أن الخريطة مخفية
  Widget _buildHiddenHeatmapBadge() {
    final typeLabel = {
      VizHeatmapType.temperature: 'الحرارة',
      VizHeatmapType.humidity: 'الرطوبة',
      VizHeatmapType.airSpeed: 'السرعة',
      VizHeatmapType.pressure: 'الضغط',
    }[controller.heatmapType]!;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2030),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF2A3A4A)),
        ),
        child: Row(children: [
          Icon(Icons.visibility_off_rounded, size: 12, color: VizColors.labelDim),
          const SizedBox(width: 6),
          Text(
            'خريطة $typeLabel مخفية — اضغط عليها مجدداً لإظهارها',
            style: TextStyle(color: VizColors.labelDim, fontSize: 9),
          ),
        ]),
      ),
    );
  }

  Widget _pauseButton() {
    return GestureDetector(
      onTap: onTogglePause,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isPaused
              ? VizColors.warm.withOpacity(0.2)
              : VizColors.teal.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isPaused ? VizColors.warm : VizColors.teal,
            width: 1,
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            color: isPaused ? VizColors.warm : VizColors.teal,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            isPaused ? 'استمرار' : 'إيقاف',
            style: TextStyle(
              color: isPaused ? VizColors.warm : VizColors.teal,
              fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ]),
      ),
    );
  }

  Widget _buildDeadZoneSummary() {
    if (controller.config.avgAirSpeed > 0.15 || controller.config.runningFanCount == 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: VizColors.deadZone.withOpacity(0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: VizColors.deadZone.withOpacity(0.3)),
        ),
        child: const Text(
          '⚠ سرعة الهواء منخفضة جداً — قد توجد مناطق ركود',
          style: TextStyle(color: Color(0xFFE57373), fontSize: 10, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: active ? VizColors.teal.withOpacity(0.2) : const Color(0xFF162030),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active ? VizColors.teal : const Color(0xFF2A3A4A), width: 1),
          ),
          child: Text(label, style: TextStyle(
            color: active ? VizColors.teal : VizColors.labelDim,
            fontSize: 11, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Expanded(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: VizColors.labelDim, fontSize: 8)),
      ]),
    );
  }
}
