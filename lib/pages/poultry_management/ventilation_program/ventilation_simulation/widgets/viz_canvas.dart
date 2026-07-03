// viz_canvas.dart — لوحة الرسم الرئيسية للمحاكاة
// تدمج VizPainter مع حلقة التحديث (Ticker) والتفاعل (Zoom/Pan)
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../controllers/viz_controller.dart';
import '../painters/viz_painter.dart';



class VizCanvas extends StatefulWidget {
  final VizController controller;
  const VizCanvas({super.key, required this.controller});

  @override
  State<VizCanvas> createState() => _VizCanvasState();
}

class _VizCanvasState extends State<VizCanvas> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _time = 0;
  Duration? _lastElapsed;

  bool get isPaused => widget.controller.isPaused;
  void togglePause() => setState(() => widget.controller.togglePause());

  // ── كاميرا ──
  final TransformationController _txCtrl = TransformationController();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  // ✅ إصلاح: استخدام dt حقيقي بدل ثابت 1/60
  void _onTick(Duration elapsed) {
    if (_lastElapsed != null) {
      final diff = (elapsed - _lastElapsed!).inMilliseconds;
      if (diff < 33) return; // تقييد الإطارات لـ ~30 إطار/ثانية
    }

    final dt = _lastElapsed == null
        ? 1 / 30.0
        : (elapsed - _lastElapsed!).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final clampedDt = dt.clamp(0.001, 0.05); // حد أقصى 50ms للاستقرار
    if (!widget.controller.isPaused) {
      _time += clampedDt;
      widget.controller.update(clampedDt);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    _txCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    return InteractiveViewer(
      transformationController: _txCtrl,
      minScale: 0.5,
      maxScale: 5.0,
      boundaryMargin: const EdgeInsets.all(200),
      panEnabled: true,
      scaleEnabled: true,
      child: RepaintBoundary(
        child: GestureDetector(
          onDoubleTap: () => setState(() => ctrl.toggleData()),
          child: CustomPaint(
            painter: VizPainter(
              config: ctrl.config,
              sections: ctrl.sections,
              particles: ctrl.particlePool.particles,
              time: _time,
              heatmapType: ctrl.heatmapType,
              showHeatmap: ctrl.showHeatmap,
              showParticles: ctrl.showParticles,
              showBirds: ctrl.showBirds,
              showData: ctrl.showData,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}
