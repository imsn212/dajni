// viz_painter.dart — الرسام الرئيسي للمحاكاة الهندسية (V2)
// طبقات الرسم (بالترتيب):
// 1. الأرضية  2. Brooding Zone  3. خريطة الحرارة  4. Dead Zones
// 5. الشبكة   6. المعدات        7. تدفق الهواء     8. الجسيمات
// 9. الطيور   10. الجدران       11. بيانات الشرائح
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/viz_data.dart';
import '../utils/viz_colors.dart';

class VizPainter extends CustomPainter {
  final VizConfig config;
  final List<BarnSection> sections;
  final List<VizParticle> particles;
  final double time;
  final VizHeatmapType heatmapType;
  final bool showHeatmap;
  final bool showParticles;
  final bool showBirds;
  final bool showData;

  // أحجام العنبر بالبكسل (تُحسب من حجم الكانفاس)
  late double _m;  // الهامش
  late double _bw; // عرض العنبر بالبكسل
  late double _bh; // طول العنبر بالبكسل

  // كاش للنصوص — يُعاد استخدامه بين الإطارات
  final Map<String, TextPainter> _textCache = {};

  VizPainter({
    required this.config,
    required this.sections,
    required this.particles,
    required this.time,
    this.heatmapType = VizHeatmapType.temperature,
    this.showHeatmap = true,
    this.showParticles = true,
    this.showBirds = true,
    this.showData = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _m = 50.0;
    _bw = size.width - _m * 2;
    _bh = size.height - _m * 2;
    if (_bw < 50 || _bh < 50) return;

    canvas.save();
    canvas.translate(_m, _m);
    canvas.clipRect(Rect.fromLTWH(-5, -5, _bw + 10, _bh + 10));

    _drawFloor(canvas);
    _drawBroodingZone(canvas);         // ✅ جديد
    if (showHeatmap) _drawHeatmap(canvas);
    _drawDeadZones(canvas);            // ✅ جديد
    _drawGrid(canvas);
    _drawEquipment(canvas);
    if (showParticles) _drawParticles(canvas);
    if (showBirds) _drawBirds(canvas);
    _drawWalls(canvas);

    canvas.restore();

    // تسميات خارج العنبر
    _drawOuterLabels(canvas, size);
  }

  // ═══════════════════════ 1. الأرضية ═══════════════════════
  void _drawFloor(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, _bw, _bh), const Radius.circular(4)),
      Paint()..color = const Color(0xFF0D1520));
  }

  // ═══════════════════════ 2. منطقة التحضين ═══════════════════════
  void _drawBroodingZone(Canvas canvas) {
    if (config.dayNumber > 14) return; // فقط في أول 14 يوم

    // منطقة التحضين: أول 30% من العنبر (منطقة الباب)
    final broodHeight = _bh * 0.35;
    final rect = Rect.fromLTWH(0, 0, _bw, broodHeight);

    // تدرج شفاف للخلفية
    canvas.drawRect(rect,
      Paint()..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          VizColors.broodingZone.withOpacity(0.08),
          VizColors.broodingZone.withOpacity(0.02),
        ],
      ).createShader(rect));

    // خط الحد
    canvas.drawLine(
      Offset(0, broodHeight),
      Offset(_bw, broodHeight),
      Paint()
        ..color = VizColors.broodingZone.withOpacity(0.5)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true);

    // تسمية منطقة التحضين
    _drawLabel(canvas,
      '🐣 منطقة التحضين — يوم ${config.dayNumber}',
      _bw / 2, broodHeight - 10,
      VizColors.broodingZone.withOpacity(0.85), 9);
  }

  // ═══════════════════════ 3. خريطة الحرارة ═══════════════════════
  void _drawHeatmap(Canvas canvas) {
    if (sections.isEmpty) return;
    final sh = _bh / sections.length;
    for (int i = 0; i < sections.length; i++) {
      final s = sections[i];
      final val = _heatmapValue(s);
      final color = _heatmapColor(val);
      final nextVal = i + 1 < sections.length ? _heatmapValue(sections[i + 1]) : val;
      final nextColor = _heatmapColor(nextVal);
      final rect = Rect.fromLTWH(0, i * sh, _bw, sh + 1);
      canvas.drawRect(rect,
        Paint()..shader = LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [color.withOpacity(0.48), nextColor.withOpacity(0.38)],
        ).createShader(rect));

      if (showData) {
        // ✅ V3: تسميات الحرارة بخلفية أوضح وأيقونة الوحدة
        final label = _heatmapLabel(s);
        final cy = i * sh + sh / 2;
        if (sh >= 14) {
          // أيقونة الوحدة
          final icon = _heatmapIcon();
          final iconX = _bw * 0.75;
          final labelX = _bw * 0.87;
          // خلفية مستديرة أوضح
          final textBg = Rect.fromCenter(center: Offset(labelX, cy), width: 80, height: 18);
          canvas.drawRRect(
            RRect.fromRectAndRadius(textBg, const Radius.circular(5)),
            Paint()..color = const Color(0xEE080C12));
          canvas.drawRRect(
            RRect.fromRectAndRadius(textBg, const Radius.circular(5)),
            Paint()..color = _heatmapAccentColor().withOpacity(0.25)
              ..style = PaintingStyle.stroke..strokeWidth = 0.8);
          _drawLabel(canvas, icon, iconX, cy, _heatmapAccentColor(), 9);
          _drawLabel(canvas, label, labelX, cy, Colors.white.withOpacity(0.9), 9);
        }
      }
    }
  }

  // ═══════════════════════ 4. Dead Zones ═══════════════════════
  void _drawDeadZones(Canvas canvas) {
    if (sections.isEmpty) return;
    final sh = _bh / sections.length;
    final deadPaint = Paint()
      ..color = VizColors.deadZone.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    final deadBorderPaint = Paint()
      ..color = VizColors.deadZone.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < sections.length; i++) {
      if (!sections[i].isDeadZone) continue;
      final rect = Rect.fromLTWH(0, i * sh, _bw, sh);
      canvas.drawRect(rect, deadPaint);
      canvas.drawRect(rect, deadBorderPaint);

      // أيقونة تحذير
      if (sh > 18) {
        _drawLabel(canvas, '⚠', 12, i * sh + sh / 2,
            VizColors.deadZone.withOpacity(0.8), 10);
      }
    }
  }

  String _heatmapLabel(BarnSection s) {
    switch (heatmapType) {
      case VizHeatmapType.temperature: return '${s.temperature.toStringAsFixed(1)}°';
      case VizHeatmapType.humidity: return '${s.humidity.toStringAsFixed(0)}%';
      case VizHeatmapType.airSpeed: return s.airSpeed.toStringAsFixed(2);
      case VizHeatmapType.pressure: return '${s.pressure.toStringAsFixed(0)} Pa';
    }
  }

  // ✅ V3: أيقونة تمثّل نوع الخريطة
  String _heatmapIcon() {
    switch (heatmapType) {
      case VizHeatmapType.temperature: return '🌡';
      case VizHeatmapType.humidity: return '💧';
      case VizHeatmapType.airSpeed: return '💨';
      case VizHeatmapType.pressure: return '📊';
    }
  }

  // ✅ V3: لون التمييز بناءً على نوع الخريطة
  Color _heatmapAccentColor() {
    switch (heatmapType) {
      case VizHeatmapType.temperature: return const Color(0xFFFF7043);
      case VizHeatmapType.humidity: return const Color(0xFF29B6F6);
      case VizHeatmapType.airSpeed: return const Color(0xFF66BB6A);
      case VizHeatmapType.pressure: return const Color(0xFFAB47BC);
    }
  }

  double _heatmapValue(BarnSection s) {
    switch (heatmapType) {
      case VizHeatmapType.temperature: return s.temperature;
      case VizHeatmapType.humidity: return s.humidity;
      case VizHeatmapType.airSpeed: return s.airSpeed;
      case VizHeatmapType.pressure: return s.pressure;
    }
  }

  // ✅ V2: استخدام دوال VizColors المتخصصة
  Color _heatmapColor(double val) {
    switch (heatmapType) {
      case VizHeatmapType.temperature:
        return VizColors.tempColor(val, config.idealTemp);
      case VizHeatmapType.humidity:
        return VizColors.humidityColor(val);
      case VizHeatmapType.airSpeed:
        return VizColors.airSpeedColor(val);
      case VizHeatmapType.pressure:
        return VizColors.pressureColor(val);
    }
  }

  // ═══════════════════════ 5. الشبكة ═══════════════════════
  void _drawGrid(Canvas canvas) {
    final p = Paint()..color = VizColors.grid.withOpacity(0.35)..strokeWidth = 0.5;
    final meterY = _bh / config.barnLength;
    final meterX = _bw / config.barnWidth;
    for (double y = 0; y <= config.barnLength; y += 10) {
      canvas.drawLine(Offset(0, y * meterY), Offset(_bw, y * meterY), p);
    }
    for (double x = 0; x <= config.barnWidth; x += 5) {
      canvas.drawLine(Offset(x * meterX, 0), Offset(x * meterX, _bh), p);
    }
  }

  // ═══════════════════════ 6. المعدات ═══════════════════════
  void _drawEquipment(Canvas canvas) {
    for (final eq in config.equipment) {
      final px = eq.xNorm * _bw;
      final py = eq.yNorm * _bh;
      switch (eq.type) {
        case VizEquipType.exhaustFan: _drawFan(canvas, px, py, eq);
        case VizEquipType.circulationFan: _drawCircFan(canvas, px, py, eq);
        case VizEquipType.coolingPad: _drawCoolingPad(canvas, px, py, eq);
        case VizEquipType.heater: _drawHeater(canvas, px, py, eq);
        case VizEquipType.window: _drawWindow(canvas, px, py, eq);
        case VizEquipType.inlet: _drawWindow(canvas, px, py, eq);
        case VizEquipType.sensor: _drawSensor(canvas, px, py, eq);
      }
    }
  }

  void _drawFan(Canvas c, double x, double y, VizEquipment eq) {
    final r = (_bw / max(config.fans.length, 1) / 3).clamp(10.0, 22.0);
    final col = eq.isActuallySpinning ? VizColors.fanOn : VizColors.fanOff;
    c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFF0A0E17));
    c.drawCircle(Offset(x, y), r,
      Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = 2);
    if (eq.isActuallySpinning) {
      // توهج
      c.drawCircle(Offset(x, y), r + 5,
        Paint()..color = col.withOpacity(0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      // شفرات دوارة
      final bp = Paint()..color = col..strokeWidth = 2..strokeCap = StrokeCap.round;
      for (int i = 0; i < 4; i++) {
        final a = time * 5 + i * pi / 2;
        c.drawLine(Offset(x, y), Offset(x + cos(a) * r * 0.7, y + sin(a) * r * 0.7), bp);
      }
    }
    c.drawCircle(Offset(x, y), 3, Paint()..color = col);
    _drawLabel(c, eq.label, x, y + r + 10, VizColors.fanOn.withOpacity(0.8), 8);
  }

  void _drawCircFan(Canvas c, double x, double y, VizEquipment eq) {
    final r = 10.0;
    final col = eq.isRunning ? VizColors.fanOn : VizColors.fanOff;
    c.drawCircle(Offset(x, y), r, Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = 1.5);
    if (eq.isRunning) {
      // دوامة الهواء حول المروحة
      final dazePaint = Paint()
        ..color = col.withOpacity(0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6;
      c.drawCircle(Offset(x, y), r * 2.5, dazePaint);
      for (int i = 0; i < 3; i++) {
        final a = time * 7 + i * 2 * pi / 3;
        c.drawLine(Offset(x, y), Offset(x + cos(a) * r * 0.6, y + sin(a) * r * 0.6),
          Paint()..color = col..strokeWidth = 1.2);
      }
    }
    _drawLabel(c, eq.label, x, y + r + 8, VizColors.labelDim, 7);
  }

  void _drawCoolingPad(Canvas c, double x, double y, VizEquipment eq) {
    // ✅ V2: حجم خلايا التبريد بناءً على عمق الخلايا الفعلي وموقعها
    final isFront = config.coolingPadPlacement == VizCoolingPadPlacement.front;
    
    Rect rect;
    double px = 0, py = 0, padW = 0, padH = 0;
    
    if (isFront) {
      padH = 10.0;
      padW = _bw * 0.6;
      px = (_bw - padW) / 2;
      py = 2.0;
      rect = Rect.fromLTWH(px, py, padW, padH);
    } else {
      final isLeft = x < _bw / 2;
      padW = 10.0;
      final padRatio = (config.coolingPadDepth / config.barnLength).clamp(0.05, 0.25);
      padH = (_bh * padRatio * 2).clamp(30.0, _bh * 0.6);
      px = isLeft ? 0.0 : _bw - padW;
      py = (_bh - padH) / 2;
      rect = Rect.fromLTWH(px, py, padW, padH);
    }

    if (eq.isRunning) {
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..shader = LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [VizColors.coolPad, VizColors.coolLight]).createShader(rect));
      // توهج
      c.drawRRect(RRect.fromRectAndRadius(rect.inflate(3), const Radius.circular(5)),
        Paint()..color = VizColors.coolPad.withOpacity(0.18)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      // قطرات مائية متحركة
      final dropPaint = Paint()..color = VizColors.coolLight.withOpacity(0.7)..strokeWidth = 1.5;
      for (int i = 0; i < 3; i++) {
        if (isFront) {
          final dropX = px + ((time * 40 + i * padW / 3) % padW);
          c.drawLine(Offset(dropX, py + padH / 2), Offset(dropX + 5, py + padH / 2), dropPaint);
        } else {
          final dropY = py + ((time * 40 + i * padH / 3) % padH);
          c.drawLine(Offset(px + padW / 2, dropY), Offset(px + padW / 2, dropY + 5), dropPaint);
        }
      }
    } else {
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = VizColors.fanOff);
    }
    c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()..color = VizColors.coolPad..style = PaintingStyle.stroke..strokeWidth = 1);
    _drawLabel(c, '💧', px + padW / 2, py + padH / 2, Colors.white, 10);
  }

  void _drawHeater(Canvas c, double x, double y, VizEquipment eq) {
    // ✅ V3 (5C): فصل الهيترات المتقاربة — كشف التقارب وإزاحة أفقية
    const r = 13.0;
    const overlapThreshold = 0.06; // نسبة yNorm

    // حساب الإزاحة الأفقية إذا كان هناك هيتر قريب
    final heaterEqs = config.equipment.where((e) => e.type == VizEquipType.heater).toList();
    final myIdx = heaterEqs.indexOf(eq);
    double offsetX = 0;

    if (myIdx > 0) {
      final others = heaterEqs.sublist(0, myIdx);
      final nearby = others.where((h) => (h.yNorm - eq.yNorm).abs() < overlapThreshold).toList();
      if (nearby.isNotEmpty) {
        // إزاحة يمين/يسار بالتبادل
        offsetX = myIdx.isOdd ? 28.0 : -28.0;

        // خط ناعم يربط الهيترات المتقاربة
        for (final n in nearby) {
          final nx = n.xNorm * _bw;
          final ny = n.yNorm * _bh;
          c.drawLine(
            Offset(x + offsetX, y),
            Offset(nx, ny),
            Paint()
              ..color = const Color(0xFFFFCC80).withOpacity(0.25)
              ..strokeWidth = 1
              ..style = PaintingStyle.stroke,
          );
        }
      }
    }

    final dx = x + offsetX;

    if (eq.isRunning) {
      c.drawCircle(Offset(dx, y), r + 6,
        Paint()..color = Color.lerp(VizColors.heaterOn, VizColors.hot,
          (sin(time * 3) + 1) / 2)!.withOpacity(0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    }
    final rect = Rect.fromCenter(center: Offset(dx, y), width: r * 2, height: r * 2);
    c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = eq.isRunning ? VizColors.heaterOn : VizColors.heaterOff);
    if (eq.isRunning) _drawLabel(c, '🔥', dx, y, Colors.white, 13);
    _drawLabel(c, eq.label, dx, y + r + 10, const Color(0xFFFFCC80), 8);
  }

  void _drawWindow(Canvas c, double x, double y, VizEquipment eq) {
    final isLeft = x < _bw / 2;
    final ww = 5.0;
    final wh = (_bh / max(config.windows.length / 2, 1)).clamp(15.0, 50.0);
    final wx = isLeft ? 0.0 : _bw - ww;
    final rect = Rect.fromLTWH(wx, y - wh / 2, ww, wh);

    final openRatio = eq.openPercent / 100;
    final col = eq.isRunning && openRatio > 0 ? VizColors.window : VizColors.fanOff;
    c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), Paint()..color = col);

    // سهم الهواء الداخل مع تأثير متحرك
    if (eq.isRunning && openRatio > 0) {
      final airCol = VizColors.airEntryColor(config.outsideTemp, config.idealTemp);
      final dir = isLeft ? 1.0 : -1.0;
      final arrowLen = 10.0 + openRatio * 18;
      // تذبذب بسيط للسهم
      final animOffset = sin(time * 4 + y * 0.1) * 2;
      final ax = wx + ww / 2 + dir * (arrowLen + animOffset);
      final ay = y;
      final ap = Paint()..color = airCol.withOpacity(0.75)..strokeWidth = 2..strokeCap = StrokeCap.round;
      c.drawLine(Offset(wx + ww / 2, ay), Offset(ax, ay), ap);
      c.drawLine(Offset(ax, ay), Offset(ax - dir * 5, ay - 4), ap);
      c.drawLine(Offset(ax, ay), Offset(ax - dir * 5, ay + 4), ap);
      // خطوط إضافية
      c.drawLine(Offset(wx + ww / 2, ay - 3), Offset(ax - dir * 5, ay - 3),
        Paint()..color = airCol.withOpacity(0.25)..strokeWidth = 1);
      c.drawLine(Offset(wx + ww / 2, ay + 3), Offset(ax - dir * 5, ay + 3),
        Paint()..color = airCol.withOpacity(0.25)..strokeWidth = 1);
    }
    final lx = isLeft ? 25.0 : _bw - 25;
    _drawLabel(c, eq.label, lx, y + wh / 2 + 6, VizColors.window.withOpacity(0.7), 7);
  }

  void _drawSensor(Canvas c, double x, double y, VizEquipment eq) {
    c.drawCircle(Offset(x, y), 8, Paint()..color = const Color(0xFF0D1B2A));
    c.drawCircle(Offset(x, y), 8,
      Paint()..color = VizColors.teal..style = PaintingStyle.stroke..strokeWidth = 1.5);
    // نبضة متحركة
    final pulsePaint = Paint()
      ..color = VizColors.teal.withOpacity(0.15 + sin(time * 2) * 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    c.drawCircle(Offset(x, y), 12 + sin(time * 2) * 2, pulsePaint);
    _drawLabel(c, '📡', x, y, Colors.white, 8);
    _drawLabel(c, eq.label, x, y + 14, VizColors.labelDim, 7);
  }

  // ═══════════════════════ 7+8. تدفق الهواء والجسيمات ═══════════════════════
  void _drawParticles(Canvas canvas) {
    // ── الجسيمات ──
    for (final p in particles) {
      if (!p.active) continue;
      final px = p.x * _bw;
      final py = p.y * _bh;
      if (px < -3 || px > _bw + 3 || py < -3 || py > _bh + 3) continue;
      final col = VizColors.tempColor(p.temp, config.idealTemp);
      final alpha = ((1 - p.age / p.maxAge) * 190).toInt().clamp(30, 190);
      // ذيل الجسيم
      final speed = sqrt(p.vx * p.vx + p.vy * p.vy);
      if (speed > 0.015) {
        final tl = speed * min(_bw, _bh) * 0.35;
        canvas.drawLine(Offset(px, py),
          Offset(px - p.vx / speed * tl, py - p.vy / speed * tl),
          Paint()..color = col.withAlpha(alpha ~/ 3)..strokeWidth = p.size * 0.45
            ..strokeCap = StrokeCap.round);
      }
      canvas.drawCircle(Offset(px, py), p.size, Paint()..color = col.withAlpha(alpha));
    }

    // ── أسهم اتجاه التدفق ──
    final arrowP = Paint()..color = VizColors.teal.withOpacity(0.07)..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final halfY = _bh * 0.5;

    // المرحلة 1: أسهم أفقية من الشبابيك نحو الوسط
    for (double ay = 20; ay < halfY; ay += 45) {
      canvas.drawLine(Offset(15, ay), Offset(38, ay), arrowP);
      canvas.drawLine(Offset(38, ay), Offset(32, ay - 4), arrowP);
      canvas.drawLine(Offset(38, ay), Offset(32, ay + 4), arrowP);
      canvas.drawLine(Offset(_bw - 15, ay), Offset(_bw - 38, ay), arrowP);
      canvas.drawLine(Offset(_bw - 38, ay), Offset(_bw - 32, ay - 4), arrowP);
      canvas.drawLine(Offset(_bw - 38, ay), Offset(_bw - 32, ay + 4), arrowP);
    }

    // المرحلة 2: أسهم طولية نحو الشفاطات
    for (int i = 0; i < 5; i++) {
      final ax = _bw * (i + 0.5) / 5;
      for (double ay = halfY; ay < _bh - 30; ay += 38) {
        canvas.drawLine(Offset(ax, ay), Offset(ax, ay + 22), arrowP);
        canvas.drawLine(Offset(ax, ay + 22), Offset(ax - 4, ay + 16), arrowP);
        canvas.drawLine(Offset(ax, ay + 22), Offset(ax + 4, ay + 16), arrowP);
      }
    }

    // منطقة الانتقال — أسهم منحنية
    final transP = Paint()..color = VizColors.teal.withOpacity(0.04)..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final ax = _bw * (i + 1) / 4;
      canvas.drawLine(Offset(ax - 12, halfY - 6), Offset(ax, halfY + 12), transP);
      canvas.drawLine(Offset(ax + 12, halfY - 6), Offset(ax, halfY + 12), transP);
    }
  }

  // ═══════════════════════ 9. الطيور ═══════════════════════
  void _drawBirds(Canvas canvas) {
    final rng = Random(42);
    final n = (config.birdCount / 120).clamp(15, 65).toInt();
    // حركة اهتزاز خفيفة بناءً على الوقت
    final vibration = sin(time * 1.5) * 0.5;
    
    final bool isBrooding = config.dayNumber <= 14;
    final maxBirdY = isBrooding ? max(20.0, _bh * 0.35 - 15) : _bh - 30;

    for (int i = 0; i < n; i++) {
      final bx = 15 + rng.nextDouble() * (_bw - 30);
      final by = 15 + rng.nextDouble() * maxBirdY + vibration;
      // لون الطائر يتغير حسب موقعه في خريطة الحرارة
      if (sections.isNotEmpty) {
        final si = ((by / _bh) * sections.length).clamp(0, sections.length - 1).toInt();
        final stress = sections[si].effectiveTemp - config.idealTemp;
        final birdColor = stress > 2
            ? Colors.orange.withOpacity(0.7)  // مجهد حراري
            : stress < -2
                ? Colors.lightBlue.withOpacity(0.7) // مجهد برد
                : Colors.white.withOpacity(0.65);   // طبيعي
        canvas.drawCircle(Offset(bx, by), 2, Paint()..color = birdColor);
      } else {
        canvas.drawCircle(Offset(bx, by), 2,
          Paint()..color = Colors.white.withOpacity(0.6));
      }
    }
  }

  // ═══════════════════════ 10. الجدران ═══════════════════════
  void _drawWalls(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, _bw, _bh);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = VizColors.wallGlow..style = PaintingStyle.stroke..strokeWidth = 2.5);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = VizColors.wallGlow.withOpacity(0.10)..style = PaintingStyle.stroke
        ..strokeWidth = 8..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5));
  }

  // ═══════════════════════ 11. بيانات الشرائح (أُزيلت بناءً على طلب المستخدم) ═══════════════════════
  // تم دمج عرض البيانات الأساسية مع Heatmap labels
  
  // ═══════════════════════ تسميات خارجية ═══════════════════════
  void _drawOuterLabels(Canvas canvas, Size size) {
    _drawLabel(canvas, '🚪 باب العنبر (مدخل الشبابيك الجانبية)',
      size.width / 2, _m - 20, VizColors.coolLight, 11);
    _drawLabel(canvas, '⚡ نهاية العنبر (شفاطات)',
      size.width / 2, _m + _bh + 18, VizColors.hotDeep, 11);
    _drawLabel(canvas, '${config.barnWidth.toStringAsFixed(0)} م عرض',
      size.width / 2, _m - 36, VizColors.labelDim, 9);

    // مقياس ألوان
    final lw = size.width * 0.42;
    final lx = (size.width - lw) / 2;
    final ly = _m + _bh + 34;
    for (int i = 0; i < 40; i++) {
      final t = i / 40.0;
      final temp = config.idealTemp - 5 + t * 12;
      canvas.drawRect(Rect.fromLTWH(lx + t * lw, ly, lw / 40 + 1, 8),
        Paint()..color = VizColors.tempColor(temp, config.idealTemp));
    }
    _drawLabel(canvas, '❄️', lx - 10, ly + 4, VizColors.cold, 10);
    _drawLabel(canvas, '🔥', lx + lw + 10, ly + 4, VizColors.hotDeep, 10);

    // طول على الجانب
    canvas.save();
    canvas.translate(_m - 30, _m + _bh / 2);
    canvas.rotate(-pi / 2);
    _drawLabel(canvas, '${config.barnLength.toStringAsFixed(0)} م طول', 0, 0, VizColors.labelDim, 9);
    canvas.restore();

    // Dead Zone legend (إذا كانت موجودة)
    if (sections.any((s) => s.isDeadZone)) {
      final dx = _m + 5.0;
      final dy = _m + _bh + 34.0;
      canvas.drawRect(Rect.fromLTWH(dx, dy, 12, 8),
        Paint()..color = VizColors.deadZone.withOpacity(0.5));
      _drawLabel(canvas, '⚠ ركود هواء', dx + 20, dy + 4,
        VizColors.deadZone.withOpacity(0.8), 8);
    }
  }

  // ── رسم نص مع كاش ──
  void _drawLabel(Canvas c, String t, double x, double y, Color col, double s) {
    final key = '$t|${col.value}|${s.toStringAsFixed(1)}';
    final tp = _textCache.putIfAbsent(key, () {
      final painter = TextPainter(
        text: TextSpan(text: t, style: TextStyle(color: col, fontSize: s, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.rtl,
      )..layout();
      return painter;
    });
    // تحديث اللون (لأن اللون قد يتغير مع الوقت)
    tp.paint(c, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  // ── للتوافق مع الكود القديم ──
  void _txt(Canvas c, String t, double x, double y, Color col, double s) {
    _drawLabel(c, t, x, y, col, s);
  }

  // ✅ V2: shouldRepaint محسن — لا يعيد الرسم إذا لم تتغير الجسيمات
  @override
  bool shouldRepaint(covariant VizPainter old) {
    if (showParticles) return true; // الجسيمات تتحرك كل frame
    return time != old.time ||
        heatmapType != old.heatmapType ||
        showHeatmap != old.showHeatmap ||
        showBirds != old.showBirds ||
        showData != old.showData;
  }
}
