// section_view_painter.dart
// المقطع العرضي الديناميكي للعنبر المرتبط بموضع sectionX الفعلي وزوايا الشبابيك ونقطة السقوط

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../engine/barn_layout.dart';
import '../engine/climate_engine.dart';
import '../engine/lumped_solver.dart';
import '../studio_controller.dart';
import 'palettes.dart';

class SectionViewWidget extends StatelessWidget {
  final BarnLayout layout;
  final SimulationResult result;
  final double sectionX;
  final double targetTemp;
  final int day;
  final ValueChanged<double> onSectionXChanged;
  final double height;

  const SectionViewWidget({
    super.key,
    required this.layout,
    required this.result,
    required this.sectionX,
    required this.targetTemp,
    required this.day,
    required this.onSectionXChanged,
    this.height = 280,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: StudioColors.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: StudioColors.border),
      ),
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: SectionViewPainter(
                layout: layout,
                result: result,
                sectionX: sectionX,
                targetTemp: targetTemp,
                day: day,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Text(
                  'مقطع عند ${sectionX.toStringAsFixed(0)} م',
                  style: const TextStyle(color: StudioColors.accent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: Slider(
                    value: sectionX.clamp(0.0, layout.length),
                    min: 0.0,
                    max: math.max(1.0, layout.length),
                    activeColor: StudioColors.accent,
                    onChanged: onSectionXChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionViewPainter extends CustomPainter {
  final BarnLayout layout;
  final SimulationResult result;
  final double sectionX;
  final double targetTemp;
  final int day;

  const SectionViewPainter({
    required this.layout,
    required this.result,
    required this.sectionX,
    required this.targetTemp,
    required this.day,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final W = layout.width;
    final H = layout.height;
    const ridgeAdd = 1.2;
    final totalH = H + ridgeAdd;

    const padX = 32.0;
    const padTop = 30.0;
    const padBot = 36.0;
    final availW = math.max(40.0, size.width - padX * 2);
    final availH = math.max(40.0, size.height - padTop - padBot);
    final scale = math.min(availW / W, availH / totalH);

    final drawW = W * scale;
    final leftPx = (size.width - drawW) * 0.5;
    final floorPy = size.height - padBot;

    double px(double y) => leftPx + y * scale;
    double py(double z) => floorPy - z * scale;

    final outsideBrooding = layout.broodingActive &&
        (sectionX < layout.domainX0 || sectionX > layout.domainX1);

    // 1. تدرج حراري لشريحة sectionX عبر العرض (أو معزول إذا كان خارج التحضين)
    final field = result.field;
    if (outsideBrooding) {
      canvas.drawRect(
        Rect.fromLTWH(leftPx, py(H), drawW, H * scale),
        Paint()..color = const Color(0xFF0B0F17).withValues(alpha: 0.85),
      );
    } else {
      final i = ((sectionX - field.x0) / field.dx).floor().clamp(0, field.nx - 1);
      final cellW = drawW / field.ny;
      final stops = HeatmapPalettes.stopsFor(
        StudioLayer.temp,
        targetTemp: targetTemp,
        idealSpeed: 0.5,
      );
      for (int j = 0; j < field.ny; j++) {
        final c = field.idx(i, j);
        final col = HeatmapPalettes.sampleColor(field.t[c], stops);
        canvas.drawRect(
          Rect.fromLTWH(leftPx + j * cellW, py(H), cellW + 0.5, H * scale),
          Paint()..color = col.withValues(alpha: 0.35),
        );
        if (j % 3 == 0 || field.ny <= 10) {
          _drawText(
            canvas,
            '${field.t[c].toStringAsFixed(0)}°',
            Offset(leftPx + (j + 0.5) * cellW, py(H * 0.35)),
            9,
            Colors.white70,
          );
        }
      }
    }

    // 2. هيكل العنبر (جدران + سقف جمالوني بميل 1.2 م)
    final framePath = Path()
      ..moveTo(px(0), py(0))
      ..lineTo(px(0), py(H))
      ..lineTo(px(W * 0.5), py(H + ridgeAdd))
      ..lineTo(px(W), py(H))
      ..lineTo(px(W), py(0))
      ..close();
    canvas.drawPath(
      framePath,
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    if (outsideBrooding) {
      _drawText(
        canvas,
        'خارج منطقة التحضين (معزول بستارة)',
        Offset(size.width * 0.5, py(H * 0.5)),
        12,
        StudioColors.orange,
      );
      return;
    }

    // 3. الطيور على الأرضية
    final birdColor = day < 14 ? const Color(0xFFFACC15) : const Color(0xFFF8FAFC);
    final birdCountOnRow = (W * 2.5).round().clamp(10, 60);
    for (int b = 0; b < birdCountOnRow; b++) {
      final y = 0.4 + (b + 0.5) / birdCountOnRow * (W - 0.8);
      canvas.drawCircle(
        Offset(px(y), py(0.12)),
        2.5,
        Paint()..color = birdColor,
      );
    }

    // 4. الشبابيك والرمية الديناميكية في هذا المقطع (sectionX)
    final lumped = result.lumped;
    final sc = result.scenario;
    final isTunnel = sc.tunnelInletOpen || lumped.tunnelSpeed >= 1.0;

    if (isTunnel) {
      final symSize = (4.0 + lumped.tunnelSpeed * 2.5).clamp(4.0, 12.0);
      for (final yFrac in [0.2, 0.4, 0.6, 0.8]) {
        final center = Offset(px(W * yFrac), py(H * 0.45));
        canvas.drawCircle(
          center,
          symSize,
          Paint()
            ..color = StudioColors.accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.drawCircle(center, 2.0, Paint()..color = StudioColors.accent);
      }
    } else {
      // البحث عن أقرب شباك في كل جانب ضمن مجال تأثير sectionX
      int? findNearestSideWindow(WallSide side) {
        final sideCount = layout.windows.where((w) => w.side == side).length;
        if (sideCount == 0) return null;
        final spacing = layout.length / sideCount;
        final maxDist = math.max(2.5, spacing * 0.6);
        int? bestIdx;
        double bestDist = double.infinity;
        for (int idx = 0; idx < layout.windows.length; idx++) {
          final w = layout.windows[idx];
          if (w.side != side) continue;
          final d = (w.centerX - sectionX).abs();
          if (d <= maxDist && d < bestDist) {
            bestDist = d;
            bestIdx = idx;
          }
        }
        return bestIdx;
      }

      void drawSideSection(WallSide side) {
        final isLeft = side == WallSide.left;
        final wallY = isLeft ? 0.0 : W;
        final dir = isLeft ? 1.0 : -1.0;
        final winIdx = findNearestSideWindow(side);
        final angleDeg = (winIdx != null && winIdx < sc.windowAngleDeg.length)
            ? sc.windowAngleDeg[winIdx]
            : 0.0;

        if (winIdx == null || angleDeg <= 1.0) {
          // جدار مغلق عند هذا المقطع
          _drawText(
            canvas,
            'مغلق',
            Offset(px(wallY) - dir * 14, py(H * 0.55)),
            9,
            StudioColors.dimText,
          );
          return;
        }

        final w = layout.windows[winIdx];
        final thetaRad = angleDeg * math.pi / 180.0;
        final openCm = w.height * math.sin(thetaRad) * 100.0;

        // رسم الضلفة بالزاوية الحقيقية
        final hinge = Offset(px(wallY), py(w.sill));
        final tipY = wallY + dir * w.height * math.sin(thetaRad);
        final tipZ = w.sill + w.height * math.cos(thetaRad);
        canvas.drawLine(
          hinge,
          Offset(px(tipY), py(tipZ)),
          Paint()
            ..color = StudioColors.accent
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );

        _drawText(
          canvas,
          '${angleDeg.toStringAsFixed(0)}° (${openCm.toStringAsFixed(1)} سم)',
          Offset(px(wallY) + dir * 28, py(w.sill + w.height + 0.25)),
          8.5,
          const Color(0xFF7DD3FC),
        );

        if (lumped.qOnCmh <= 50) return;

        // رسم قوس مسار الهواء بتدرج لوني ونقطة السقوط
        final dropDist = lumped.dropPointM.clamp(0.6, W * 0.92);
        final endY = (wallY + dir * dropDist).clamp(0.3, W - 0.3);
        final isEarlyDrop = lumped.jetStatus == JetStatus.earlyDrop;
        final endZ = isEarlyDrop ? 0.25 : (lumped.jetStatus == JetStatus.ideal ? H * 0.65 : 0.45);
        final start = Offset(px(wallY), py(w.sill + w.height * 0.5));
        final ctrlPt = Offset(px(wallY + dir * dropDist * 0.45), py(H + ridgeAdd * 0.32));
        final endPt = Offset(px(endY), py(endZ));

        final jetPath = Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(ctrlPt.dx, ctrlPt.dy, endPt.dx, endPt.dy);

        final shader = LinearGradient(
          colors: isEarlyDrop
              ? const [Color(0xFF38BDF8), Color(0xFF22C55E), Color(0xFFEF4444)]
              : const [Color(0xFF38BDF8), Color(0xFF22C55E)],
        ).createShader(Rect.fromPoints(start, endPt));

        canvas.drawPath(
          jetPath,
          Paint()
            ..shader = shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );

        // علامة نقطة السقوط على الأرضية
        final dropFloor = Offset(px(endY), py(0.22));
        canvas.drawCircle(
          dropFloor,
          4.5,
          Paint()..color = isEarlyDrop ? StudioColors.red : StudioColors.green,
        );
      }

      drawSideSection(WallSide.left);
      drawSideSection(WallSide.right);

      if (lumped.qOnCmh > 50 &&
          (lumped.jetStatus == JetStatus.earlyDrop || lumped.jetStatus == JetStatus.overshoot)) {
        _drawText(
          canvas,
          'نقطة السقوط: ${lumped.dropPointM.toStringAsFixed(1)} م'
          '${lumped.jetStatus == JetStatus.earlyDrop ? " (تيار بارد مبكر ⚠️)" : ""}',
          Offset(size.width * 0.5, py(H + ridgeAdd) - 12),
          10,
          lumped.jetStatus == JetStatus.earlyDrop ? StudioColors.red : StudioColors.orange,
        );
      }
    }

    // 5. شريط المعلومات الفيزيائية
    _drawText(
      canvas,
      'ΔP ${lumped.deltaP.toStringAsFixed(1)} Pa  |  دخول ${lumped.vJet.toStringAsFixed(1)} م/ث  |  سقوط ${lumped.dropPointM.toStringAsFixed(1)} م / ${W.toStringAsFixed(0)} م',
      Offset(size.width * 0.5, floorPy + 18),
      10,
      StudioColors.brightText,
    );
  }

  void _drawText(Canvas canvas, String text, Offset center, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width * 0.5, center.dy - tp.height * 0.5));
  }

  @override
  bool shouldRepaint(covariant SectionViewPainter oldDelegate) => true;
}
