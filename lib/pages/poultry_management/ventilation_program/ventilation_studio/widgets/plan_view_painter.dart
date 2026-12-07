// plan_view_painter.dart
// المسقط الأفقي للعنبر بمقياس حقيقي + خريطة حرارية + مناطق ميتة + أسهم سرعة + جسيمات + طيور + تفاعل

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../models/cycle_day_temp.dart';
import '../engine/barn_layout.dart';
import '../engine/climate_engine.dart';
import '../engine/field_solver.dart';
import '../engine/scenario.dart';
import '../studio_controller.dart';
import 'palettes.dart';

class _AirParticle {
  double x = 0;
  double y = 0;
  double px = 0;
  double py = 0;
  double age = 0;
  double maxAge = 3.0;
}

class PlanViewWidget extends StatefulWidget {
  final BarnLayout layout;
  final SimulationResult? result; // null في وضع المعاينة الهندسية فقط
  final StudioLayer layer;
  final double targetTemp;
  final double idealSpeed;
  final int day;
  final bool showAir;
  final bool showBirds;
  final CycleDayTemp? dayData;
  final void Function(int windowIndex)? onWindowTap;
  final void Function(int fanIndex)? onFanTap;
  final double height;

  const PlanViewWidget({
    super.key,
    required this.layout,
    required this.result,
    required this.layer,
    required this.targetTemp,
    required this.idealSpeed,
    required this.day,
    this.showAir = true,
    this.showBirds = true,
    this.dayData,
    this.onWindowTap,
    this.onFanTap,
    this.height = 280,
  });

  @override
  State<PlanViewWidget> createState() => _PlanViewWidgetState();
}

class _PlanViewWidgetState extends State<PlanViewWidget>
    with SingleTickerProviderStateMixin {
  static const double s0 = 8.0; // px per meter
  static const double pad = 28.0;

  late final TransformationController _transformCtrl;
  late final Ticker _ticker;
  final ValueNotifier<int> _tickNotifier = ValueNotifier<int>(0);
  final List<_AirParticle> _particles = [];
  final math.Random _rng = math.Random(123);

  ui.Image? _heatmapImage;
  SimulationResult? _lastImageResult;
  StudioLayer? _lastImageLayer;

  double _simTimeSec = 0.0;
  Duration _lastTick = Duration.zero;
  double _currentZoom = 1.0;
  bool _initialFitted = false;

  Offset? _tapBarnMeters;

  @override
  void initState() {
    super.initState();
    _transformCtrl = TransformationController()
      ..addListener(() {
        final z = _transformCtrl.value.getMaxScaleOnAxis();
        if ((z - _currentZoom).abs() > 0.02 && mounted) {
          setState(() => _currentZoom = z);
        }
      });

    for (int i = 0; i < 500; i++) {
      _particles.add(_AirParticle());
    }
    _respawnAll();

    _ticker = createTicker(_onTick);
    if (widget.result != null) {
      _ticker.start();
    }
    _rebuildHeatmapIfNeeded();
  }

  @override
  void didUpdateWidget(covariant PlanViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.result != null && !_ticker.isActive) {
      _ticker.start();
    } else if (widget.result == null && _ticker.isActive) {
      _ticker.stop();
    }
    if (oldWidget.layout.length != widget.layout.length ||
        oldWidget.layout.width != widget.layout.width) {
      _initialFitted = false;
    }
    _rebuildHeatmapIfNeeded();
  }

  void _rebuildHeatmapIfNeeded() {
    final res = widget.result;
    if (res == null) {
      _heatmapImage = null;
      return;
    }
    if (identical(res, _lastImageResult) && widget.layer == _lastImageLayer) {
      return;
    }
    _lastImageResult = res;
    _lastImageLayer = widget.layer;

    final field = res.field;
    final nx = field.nx;
    final ny = field.ny;
    final stops = HeatmapPalettes.stopsFor(
      widget.layer,
      targetTemp: widget.targetTemp,
      idealSpeed: widget.idealSpeed,
    );

    final bytes = Uint8List(nx * ny * 4);
    for (int py = 0; py < ny; py++) {
      final j = ny - 1 - py;
      for (int px = 0; px < nx; px++) {
        final i = nx - 1 - px;
        final c = field.idx(i, j);
        final val = switch (widget.layer) {
          StudioLayer.temp => field.t[c],
          StudioLayer.effective => field.te[c],
          StudioLayer.speed => field.vBird[c],
          StudioLayer.humidity => field.rh[c],
          StudioLayer.deadZones => field.deadZoneMask[c] == 1
              ? 1.0
              : (field.draftMask[c] == 1 ? 0.5 : 0.0),
        };
        final color = HeatmapPalettes.sampleColor(val, stops);
        final outIdx = (py * nx + px) * 4;
        bytes[outIdx] = (color.r * 255).round().clamp(0, 255);
        bytes[outIdx + 1] = (color.g * 255).round().clamp(0, 255);
        bytes[outIdx + 2] = (color.b * 255).round().clamp(0, 255);
        bytes[outIdx + 3] = 220;
      }
    }

    ui.decodeImageFromPixels(
      bytes,
      nx,
      ny,
      ui.PixelFormat.rgba8888,
      (img) {
        if (!mounted) return;
        setState(() => _heatmapImage = img);
      },
    );
  }

  void _respawnAll() {
    for (final p in _particles) {
      _respawnParticle(p, randomAge: true);
    }
  }

  void _respawnParticle(_AirParticle p, {bool randomAge = false}) {
    final l = widget.layout;
    final x0 = l.domainX0;
    final x1 = l.domainX1;
    final sc = widget.result?.scenario;

    final openWins = <LayoutWindow>[];
    if (sc != null) {
      for (int i = 0; i < l.windows.length; i++) {
        final ang = i < sc.windowAngleDeg.length ? sc.windowAngleDeg[i] : 0.0;
        if (ang > 1.0) {
          final w = l.windows[i];
          if (w.x1 >= x0 && w.x0 <= x1) openWins.add(w);
        }
      }
    }

    if (sc != null && sc.tunnelInletOpen && l.hasCoolingPad && _rng.nextDouble() < 0.7) {
      final pad = l.pads[_rng.nextInt(l.pads.length)];
      if (pad.wall == WallSide.front) {
        p.x = x0 + 0.3;
        p.y = pad.y0 + _rng.nextDouble() * math.max(0.5, pad.y1 - pad.y0);
      } else {
        p.x = (pad.x0 + _rng.nextDouble() * math.max(0.5, pad.x1 - pad.x0)).clamp(x0, x1);
        p.y = pad.wall == WallSide.left ? 0.3 : l.width - 0.3;
      }
    } else if (openWins.isNotEmpty && _rng.nextDouble() < 0.85) {
      final w = openWins[_rng.nextInt(openWins.length)];
      p.x = (w.x0 + _rng.nextDouble() * w.width).clamp(x0, x1);
      p.y = w.side == WallSide.left ? 0.3 : l.width - 0.3;
    } else {
      p.x = x0 + _rng.nextDouble() * math.max(1.0, x1 - x0);
      p.y = 0.4 + _rng.nextDouble() * math.max(0.5, l.width - 0.8);
    }

    p.px = p.x;
    p.py = p.y;
    p.maxAge = 2.0 + _rng.nextDouble() * 3.0;
    p.age = randomAge ? _rng.nextDouble() * p.maxAge : 0.0;
  }

  bool get _isTimerPhaseOn {
    final sc = widget.result?.scenario;
    if (sc == null || !sc.timerEnabled || sc.timerCycleSec <= 0) return true;
    return (_simTimeSec % sc.timerCycleSec) < sc.timerOnSec;
  }

  void _onTick(Duration elapsed) {
    final dtReal = _lastTick == Duration.zero
        ? 0.016
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.05);
    _lastTick = elapsed;

    _simTimeSec += dtReal * 10.0;

    final res = widget.result;
    if (res != null && widget.showAir) {
      final field = res.field;
      final useAvg = !_isTimerPhaseOn;
      final x0 = widget.layout.domainX0;
      final x1 = widget.layout.domainX1;
      final w = widget.layout.width;

      for (final p in _particles) {
        p.px = p.x;
        p.py = p.y;
        final (vx, vy) = field.sampleVelocity(p.x, p.y, averaged: useAvg);
        p.x += vx * dtReal * 6.0;
        p.y += vy * dtReal * 6.0;
        p.age += dtReal;

        if (p.age >= p.maxAge || p.x < x0 || p.x > x1 || p.y < 0 || p.y > w) {
          _respawnParticle(p);
        }
      }
    }

    _tickNotifier.value++;
  }

  void _fitWhole(double viewportW, double viewportH) {
    final canvasW = widget.layout.length * s0 + pad * 2;
    final canvasH = widget.layout.width * s0 + pad * 2;
    final scale = math.min(viewportW / canvasW, viewportH / canvasH).clamp(0.15, 4.0);
    final dx = (viewportW - canvasW * scale) * 0.5;
    final dy = (viewportH - canvasH * scale) * 0.5;
    _transformCtrl.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(scale, scale, 1.0, 1.0);
  }

  void _zoomThird(double viewportW, double viewportH) {
    final thirdW = (widget.layout.length / 3.0) * s0 + pad;
    final scale = (viewportW / thirdW).clamp(0.5, 8.0);
    final canvasW = widget.layout.length * s0 + pad * 2;
    final canvasH = widget.layout.width * s0 + pad * 2;
    final dx = viewportW - canvasW * scale;
    final dy = (viewportH - canvasH * scale) * 0.5;
    _transformCtrl.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(scale, scale, 1.0, 1.0);
  }

  void _handleTap(TapUpDetails details) {
    final scenePt = _transformCtrl.toScene(details.localPosition);
    final L = widget.layout.length;
    final W = widget.layout.width;
    final x = L - (scenePt.dx - pad) / s0;
    final y = W - (scenePt.dy - pad) / s0;

    // 1. النقر على شفاط
    if (widget.onFanTap != null) {
      for (int i = 0; i < widget.layout.fans.length; i++) {
        final f = widget.layout.fans[i];
        final hitR = math.max(1.6, f.diameterM * 1.1);
        final dist = math.sqrt((x - f.x) * (x - f.x) + (y - f.y) * (y - f.y));
        if (dist <= hitR) {
          widget.onFanTap!(i);
          return;
        }
      }
    }

    // 2. النقر على شباك
    if (widget.onWindowTap != null) {
      for (int i = 0; i < widget.layout.windows.length; i++) {
        final win = widget.layout.windows[i];
        final wy = win.side == WallSide.left ? 0.0 : W;
        if (x >= win.x0 - 1.0 && x <= win.x1 + 1.0 && (y - wy).abs() <= 1.8) {
          widget.onWindowTap!(i);
          return;
        }
      }
    }

    // 3. نقطة فحص
    if (x >= 0 && x <= L && y >= 0 && y <= W && widget.result != null) {
      setState(() => _tapBarnMeters = Offset(x, y));
    } else {
      setState(() => _tapBarnMeters = null);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _transformCtrl.dispose();
    _tickNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canvasW = widget.layout.length * s0 + pad * 2;
    final canvasH = widget.layout.width * s0 + pad * 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final vw = constraints.maxWidth;
        final vh = widget.height;
        final minScale = math.min(vw / canvasW, vh / canvasH).clamp(0.1, 1.0);

        if (!_initialFitted && vw > 0) {
          _initialFitted = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _fitWhole(vw, vh);
          });
        }

        return SizedBox(
          height: vh,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              color: StudioColors.bg,
              child: Stack(
                children: [
                  GestureDetector(
                    onTapUp: _handleTap,
                    child: InteractiveViewer(
                      transformationController: _transformCtrl,
                      constrained: false,
                      minScale: minScale,
                      maxScale: 10.0,
                      boundaryMargin: const EdgeInsets.all(120),
                      child: SizedBox(
                        width: canvasW,
                        height: canvasH,
                        child: CustomPaint(
                          painter: PlanViewPainter(
                            layout: widget.layout,
                            result: widget.result,
                            heatmapImage: _heatmapImage,
                            particles: _particles,
                            showAir: widget.showAir,
                            showBirds: widget.showBirds,
                            day: widget.day,
                            dayData: widget.dayData,
                            targetTemp: widget.targetTemp,
                            zoom: _currentZoom,
                            simTimeSec: () => _simTimeSec,
                            isTimerOn: () => _isTimerPhaseOn,
                            s0: s0,
                            pad: pad,
                            repaint: _tickNotifier,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 8,
                    left: 8,
                    child: Row(
                      children: [
                        _miniBtn('العنبر كامل', Icons.fit_screen_rounded, () => _fitWhole(vw, vh)),
                        const SizedBox(width: 6),
                        _miniBtn('تكبير', Icons.zoom_in_rounded, () => _zoomThird(vw, vh)),
                      ],
                    ),
                  ),

                  if (widget.result != null)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: PaletteLegend(
                        layer: widget.layer,
                        targetTemp: widget.targetTemp,
                        idealSpeed: widget.idealSpeed,
                      ),
                    ),

                  if (_tapBarnMeters != null && widget.result != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _buildTapTooltip(_tapBarnMeters!, widget.result!.field),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _miniBtn(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: StudioColors.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: StudioColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: StudioColors.accent),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: StudioColors.brightText, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildTapTooltip(Offset m, ClimateField f) {
    final i = ((m.dx - f.x0) / f.dx).floor().clamp(0, f.nx - 1);
    final j = (m.dy / f.dy).floor().clamp(0, f.ny - 1);
    final c = f.idx(i, j);
    final deadTag = f.deadZoneMask[c] == 1 ? ' • منطقة ميتة' : '';
    return GestureDetector(
      onTap: () => setState(() => _tapBarnMeters = null),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: StudioColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: StudioColors.accent),
        ),
        child: Text(
          '(${m.dx.toStringAsFixed(1)}م, ${m.dy.toStringAsFixed(1)}م)  '
          'حرارة ${f.t[c].toStringAsFixed(1)}° | محسوسة ${f.te[c].toStringAsFixed(1)}° | '
          'رطوبة ${f.rh[c].toStringAsFixed(0)}% | سرعة ${f.vBird[c].toStringAsFixed(2)} م/ث$deadTag',
          style: const TextStyle(color: StudioColors.brightText, fontSize: 10),
        ),
      ),
    );
  }
}

class PlanViewPainter extends CustomPainter {
  final BarnLayout layout;
  final SimulationResult? result;
  final ui.Image? heatmapImage;
  final List<_AirParticle> particles;
  final bool showAir;
  final bool showBirds;
  final int day;
  final CycleDayTemp? dayData;
  final double targetTemp;
  final double zoom;
  final double Function() simTimeSec;
  final bool Function() isTimerOn;
  final double s0;
  final double pad;

  PlanViewPainter({
    required this.layout,
    required this.result,
    required this.heatmapImage,
    required this.particles,
    required this.showAir,
    required this.showBirds,
    required this.day,
    required this.dayData,
    required this.targetTemp,
    required this.zoom,
    required this.simTimeSec,
    required this.isTimerOn,
    this.s0 = 8.0,
    this.pad = 28.0,
    super.repaint,
  });

  double _px(double x) => pad + (layout.length - x) * s0;
  double _py(double y) => pad + (layout.width - y) * s0;

  @override
  void paint(Canvas canvas, Size size) {
    final L = layout.length;
    final W = layout.width;
    final z = zoom.clamp(0.4, 10.0);

    final barnRect = Rect.fromLTWH(pad, pad, L * s0, W * s0);

    // 1. أرضية العنبر + الخريطة الحرارية
    canvas.drawRect(barnRect, Paint()..color = const Color(0xFF131A24));

    if (heatmapImage != null && result != null) {
      final domRect = Rect.fromLTRB(
        _px(layout.domainX1),
        _py(W),
        _px(layout.domainX0),
        _py(0),
      );
      canvas.drawImageRect(
        heatmapImage!,
        Rect.fromLTWH(0, 0, heatmapImage!.width.toDouble(), heatmapImage!.height.toDouble()),
        domRect,
        Paint()..filterQuality = FilterQuality.medium,
      );

      // تهشير نقاط السقوط البارد (draftMask)
      final f = result!.field;
      final draftPaint = Paint()
        ..color = StudioColors.red.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill;
      for (int j = 0; j < f.ny; j++) {
        for (int i = 0; i < f.nx; i++) {
          if (f.draftMask[f.idx(i, j)] == 1) {
            final cx = f.x0 + (i + 0.5) * f.dx;
            final cy = (j + 0.5) * f.dy;
            canvas.drawRect(
              Rect.fromCenter(
                center: Offset(_px(cx), _py(cy)),
                width: f.dx * s0,
                height: f.dy * s0,
              ),
              draftPaint,
            );
          }
        }
      }
    }

    // المنطقة المفصولة بستارة التحضين
    if (layout.broodingActive) {
      if (layout.domainX0 > 0.2) {
        _drawExcludedZone(
          canvas,
          Rect.fromLTRB(_px(layout.domainX0), _py(W), _px(0), _py(0)),
          z,
        );
      }
      if (layout.domainX1 < L - 0.2) {
        _drawExcludedZone(
          canvas,
          Rect.fromLTRB(_px(L), _py(W), _px(layout.domainX1), _py(0)),
          z,
        );
      }
    }

    // 2. الطيور
    if (showBirds && result != null && result!.chicks.dots.isNotEmpty) {
      final dotColor = day < 14 ? const Color(0xFFFACC15) : const Color(0xFFF8FAFC);
      final pts = result!.chicks.dots
          .map((d) => Offset(_px(d.x), _py(d.y)))
          .toList(growable: false);
      final ptSize = (result!.chicks.dotDiameterM * s0).clamp(1.8 / z, 8.0);
      canvas.drawPoints(
        ui.PointMode.points,
        pts,
        Paint()
          ..color = dotColor.withValues(alpha: 0.92)
          ..strokeWidth = ptSize
          ..strokeCap = StrokeCap.round,
      );
    }

    // 3. أسهم متجهات السرعة + جسيمات الهواء
    if (showAir && result != null) {
      final field = result!.field;
      final vecPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..strokeWidth = (1.1 / z).clamp(0.4, 1.8)
        ..strokeCap = StrokeCap.round;

      for (int j = 1; j < field.ny; j += 2) {
        for (int i = 2; i < field.nx; i += 4) {
          final c = field.idx(i, j);
          final vx = field.vx[c];
          final vy = field.vy[c];
          final sp = math.sqrt(vx * vx + vy * vy);
          if (sp < 0.08) continue;
          final xM = field.cellCenterX(i);
          final yM = field.cellCenterY(j);
          final lenM = (sp * 1.4).clamp(0.6, 2.2);
          final p1 = Offset(_px(xM), _py(yM));
          final p2 = Offset(_px(xM + (vx / sp) * lenM), _py(yM + (vy / sp) * lenM));
          canvas.drawLine(p1, p2, vecPaint);
        }
      }

      final tPaint = Paint()
        ..strokeWidth = (1.6 / z).clamp(0.5, 2.5)
        ..strokeCap = StrokeCap.round;

      for (final p in particles) {
        final localT = field.sampleTemp(p.x, p.y);
        final diff = localT - targetTemp;
        final Color c;
        if (diff < -2.0) {
          c = const Color(0xFF38BDF8);
        } else if (diff > 2.0) {
          c = const Color(0xFFF97316);
        } else {
          c = const Color(0xFFE2E8F0);
        }
        tPaint.color = c.withValues(alpha: 0.72);
        canvas.drawLine(
          Offset(_px(p.px), _py(p.py)),
          Offset(_px(p.x), _py(p.y)),
          tPaint,
        );
      }
    }

    // 4. الجدران بمقياس 0.25 م
    final wallPaint = Paint()
      ..color = const Color(0xFF64748B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5 / z, 0.25 * s0);
    canvas.drawRect(barnRect, wallPaint);

    // 5. خلايا التبريد
    final sc = result?.scenario;
    for (final padItem in layout.pads) {
      final active = sc != null && sc.tunnelInletOpen && sc.padWaterOn;
      final pColor = active ? const Color(0xFF0EA5E9) : const Color(0xFF38BDF8).withValues(alpha: 0.45);
      final Rect r;
      if (padItem.wall == WallSide.front) {
        r = Rect.fromLTRB(_px(0) - 3 / z, _py(padItem.y1), _px(0) + 3 / z, _py(padItem.y0));
      } else {
        final pyWall = _py(padItem.wall == WallSide.left ? 0 : W);
        r = Rect.fromLTRB(_px(padItem.x1), pyWall - 3 / z, _px(padItem.x0), pyWall + 3 / z);
      }
      canvas.drawRect(r, Paint()..color = pColor);
    }

    // 6. الشبابيك (فتحات + ضلفة بالزاوية الحقيقية)
    for (int i = 0; i < layout.windows.length; i++) {
      final w = layout.windows[i];
      final angleDeg = sc != null && i < sc.windowAngleDeg.length
          ? sc.windowAngleDeg[i]
          : 30.0;
      final isOpen = angleDeg > 0.5;
      final pyWall = _py(w.side == WallSide.left ? 0 : W);
      final xLeftPx = _px(w.x1);
      final xRightPx = _px(w.x0);

      canvas.drawLine(
        Offset(xLeftPx, pyWall),
        Offset(xRightPx, pyWall),
        Paint()
          ..color = isOpen ? const Color(0xFF38BDF8) : const Color(0xFF334155)
          ..strokeWidth = (3.5 / z).clamp(1.2, 5.0),
      );

      if (isOpen) {
        final frac = math.sin(angleDeg * math.pi / 180.0);
        final flapOut = (w.side == WallSide.left ? 1.0 : -1.0) * frac * 9.0 / z;
        canvas.drawLine(
          Offset(xLeftPx, pyWall),
          Offset(xRightPx, pyWall + flapOut),
          Paint()
            ..color = const Color(0xFF7DD3FC)
            ..strokeWidth = (1.8 / z).clamp(0.8, 3.0),
        );
      }

      if (z >= 0.8 || layout.windows.length <= 24) {
        _drawText(
          canvas,
          isOpen ? 'ش${w.id} ${angleDeg.toStringAsFixed(0)}°' : 'ش${w.id}',
          Offset((xLeftPx + xRightPx) * 0.5, pyWall + (w.side == WallSide.left ? 10 / z : -12 / z)),
          fontSize: 8.5 / z,
          color: isOpen ? const Color(0xFF7DD3FC) : StudioColors.dimText,
        );
      }
    }

    // 7. الشفاطات بقطرها الحقيقي + ريش دوارة + حلقة التايمر + رقم الشفاط
    final timerOnNow = isTimerOn();
    final tSec = simTimeSec();
    final runningIndices = <int>[];
    if (sc != null) {
      for (int i = 0; i < layout.fans.length; i++) {
        if (i < sc.fanOn.length && sc.fanOn[i]) runningIndices.add(i);
      }
    }

    for (int i = 0; i < layout.fans.length; i++) {
      final f = layout.fans[i];
      final isOn = sc != null ? (i < sc.fanOn.length && sc.fanOn[i]) : true;
      final isLastTimer = sc != null &&
          sc.timerEnabled &&
          runningIndices.isNotEmpty &&
          i == runningIndices.last;
      final spinning = isOn && (!isLastTimer || timerOnNow);

      final center = Offset(_px(f.x), _py(f.y));
      final rPx = math.max(4.5 / z, (f.diameterM * 0.5) * s0);

      canvas.drawCircle(
        center,
        rPx,
        Paint()..color = isOn ? const Color(0xFF0F172A) : const Color(0xFF1E293B),
      );
      canvas.drawCircle(
        center,
        rPx,
        Paint()
          ..color = isLastTimer
              ? (timerOnNow ? StudioColors.green : StudioColors.orange)
              : (isOn ? StudioColors.green : const Color(0xFF475569))
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isLastTimer ? 2.4 : 1.6) / z,
      );

      final angle = spinning ? tSec * 1.8 : 0.3;
      final bladePaint = Paint()
        ..color = spinning ? StudioColors.accent : StudioColors.dimText
        ..strokeWidth = (1.5 / z).clamp(0.7, 2.5);
      for (int b = 0; b < 3; b++) {
        final a = angle + b * (2.0 * math.pi / 3.0);
        canvas.drawLine(
          center,
          Offset(center.dx + math.cos(a) * rPx * 0.8, center.dy + math.sin(a) * rPx * 0.8),
          bladePaint,
        );
      }

      _drawText(
        canvas,
        '${f.id}',
        Offset(center.dx - (f.wall == WallSide.end ? rPx + 6 / z : 0), center.dy),
        fontSize: 7.5 / z,
        color: isOn ? StudioColors.brightText : StudioColors.dimText,
      );
    }

    // 8. الهيترات
    final heatActive = result != null && result!.lumped.heatersKw > 0.05;
    for (int i = 0; i < layout.heaters.length; i++) {
      final h = layout.heaters[i];
      final inDom = !layout.broodingActive || (h.x >= layout.domainX0 && h.x <= layout.domainX1);
      final isThisOn = heatActive &&
          inDom &&
          (sc?.heaterMode != HeaterMode.manual || i < (sc?.heatersOnCount ?? 0));
      final c = Offset(_px(h.x), _py(h.y));
      final r = math.max(3.5 / z, 0.3 * s0);
      if (isThisOn) {
        canvas.drawCircle(
          c,
          r * 2.2,
          Paint()..color = StudioColors.orange.withValues(alpha: 0.25),
        );
      }
      canvas.drawCircle(
        c,
        r,
        Paint()..color = isThisOn ? StudioColors.orange : const Color(0xFF475569),
      );
    }

    // 9. مراوح التقليب
    final circOn = sc?.circFansOn ?? false;
    for (final cf in layout.circFans) {
      final c = Offset(_px(cf.x), _py(cf.y));
      final sz = math.max(4.0 / z, 2.5 / z);
      canvas.drawCircle(
        c,
        sz,
        Paint()
          ..color = circOn ? StudioColors.purple : const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 / z,
      );
      canvas.drawLine(
        Offset(c.dx + sz * 1.4, c.dy),
        Offset(c.dx - sz * 1.4, c.dy),
        Paint()
          ..color = circOn ? StudioColors.purple : const Color(0xFF475569)
          ..strokeWidth = 1.2 / z,
      );
    }

    // 10. الحساسات + القراءات الفعلية
    final tempReadings = dayData?.actualTempReadingList ?? const <double>[];
    final humReadings = dayData?.actualHumidityReadingList ?? const <double>[];
    for (final s in layout.sensors) {
      final c = Offset(_px(s.x), _py(s.y));
      canvas.drawCircle(c, 3.2 / z, Paint()..color = Colors.white);
      String txt = s.label;
      if (s.kind == 'temp' && s.id - 1 < tempReadings.length && result != null) {
        final exp = result!.field.sampleTemp(s.x, s.y);
        txt = '${s.label}: ${tempReadings[s.id - 1].toStringAsFixed(1)}/${exp.toStringAsFixed(1)}°';
      } else if (s.kind == 'humidity' && s.id - 1 < humReadings.length) {
        txt = '${s.label}: ${humReadings[s.id - 1].toStringAsFixed(0)}%';
      }
      _drawText(canvas, txt, Offset(c.dx, c.dy - 8 / z), fontSize: 8.5 / z, color: Colors.white);
    }

    // 11. مسطرة 10 متر + تسميات
    for (double m = 0; m <= L; m += 10.0) {
      final xPx = _px(m);
      canvas.drawLine(
        Offset(xPx, pad + W * s0),
        Offset(xPx, pad + W * s0 + 5 / z),
        Paint()
          ..color = StudioColors.dimText
          ..strokeWidth = 1.0 / z,
      );
      _drawText(
        canvas,
        '${m.toStringAsFixed(0)}م',
        Offset(xPx, pad + W * s0 + 12 / z),
        fontSize: 8.5 / z,
        color: StudioColors.dimText,
      );
    }

    _drawText(
      canvas,
      'الباب / الأمام',
      Offset(_px(0) + 12 / z, pad - 11 / z),
      fontSize: 9.5 / z,
      color: StudioColors.accent,
    );
    _drawText(
      canvas,
      'جدار الشفاطات',
      Offset(_px(L) - 10 / z, pad - 11 / z),
      fontSize: 9.5 / z,
      color: StudioColors.green,
    );
  }

  void _drawExcludedZone(Canvas canvas, Rect rect, double z) {
    canvas.drawRect(rect, Paint()..color = const Color(0xFF0B0F17).withValues(alpha: 0.82));
    canvas.drawRect(
      rect,
      Paint()
        ..color = StudioColors.orange.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 / z,
    );
    _drawText(
      canvas,
      'مفصول بستارة التحضين',
      rect.center,
      fontSize: 10.0 / z,
      color: StudioColors.orange,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required Color color,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize.clamp(3.0, 20.0), fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width * 0.5, center.dy - tp.height * 0.5));
  }

  @override
  bool shouldRepaint(covariant PlanViewPainter oldDelegate) => true;
}
