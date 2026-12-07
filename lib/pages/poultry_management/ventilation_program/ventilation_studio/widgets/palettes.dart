// palettes.dart
// لوحة الألوان الهندسية للواجهة والخرائط الحرارية والمناطق الميتة

import 'package:flutter/material.dart';
import '../studio_controller.dart';

class StudioColors {
  StudioColors._();

  static const Color bg = Color(0xFF0D1117);
  static const Color surface = Color(0xFF161B22);
  static const Color card = Color(0xFF1E293B);
  static const Color border = Color(0xFF30363D);
  static const Color brightText = Color(0xFFF8FAFC);
  static const Color dimText = Color(0xFF94A3B8);
  static const Color accent = Color(0xFF38BDF8);
  static const Color green = Color(0xFF22C55E);
  static const Color orange = Color(0xFFF59E0B);
  static const Color red = Color(0xFFEF4444);
  static const Color purple = Color(0xFFA855F7);
}

class PaletteStop {
  final double value;
  final Color color;
  final String label;

  const PaletteStop(this.value, this.color, this.label);
}

class HeatmapPalettes {
  HeatmapPalettes._();

  static List<PaletteStop> stopsFor(
    StudioLayer layer, {
    required double targetTemp,
    required double idealSpeed,
  }) {
    switch (layer) {
      case StudioLayer.temp:
      case StudioLayer.effective:
        return [
          PaletteStop(targetTemp - 6.0, const Color(0xFF1D4ED8), '-6°'),
          PaletteStop(targetTemp - 3.0, const Color(0xFF38BDF8), '-3°'),
          PaletteStop(targetTemp, const Color(0xFF22C55E), '${targetTemp.toStringAsFixed(0)}°'),
          PaletteStop(targetTemp + 3.0, const Color(0xFFFACC15), '+3°'),
          PaletteStop(targetTemp + 6.0, const Color(0xFFEF4444), '+6°'),
        ];
      case StudioLayer.speed:
        final id = idealSpeed.clamp(0.15, 3.5);
        return [
          const PaletteStop(0.0, Color(0xFF1E293B), '0.0'),
          PaletteStop(id, const Color(0xFF22C55E), id.toStringAsFixed(1)),
          PaletteStop(id + 1.5, const Color(0xFFEF4444), (id + 1.5).toStringAsFixed(1)),
        ];
      case StudioLayer.humidity:
        return const [
          PaletteStop(30.0, Color(0xFFF59E0B), '30%'),
          PaletteStop(60.0, Color(0xFF22C55E), '60%'),
          PaletteStop(85.0, Color(0xFF7C3AED), '85%'),
        ];
      case StudioLayer.deadZones:
        return const [
          PaletteStop(0.0, Color(0xFF166534), 'نشط'),
          PaletteStop(0.5, Color(0xFF7C3AED), 'ركود'),
          PaletteStop(1.0, Color(0xFFDC2626), 'ميتة'),
        ];
    }
  }

  static Color sampleColor(double value, List<PaletteStop> stops) {
    if (stops.isEmpty) return StudioColors.green;
    if (value <= stops.first.value) return stops.first.color;
    if (value >= stops.last.value) return stops.last.color;
    for (int i = 0; i < stops.length - 1; i++) {
      final a = stops[i];
      final b = stops[i + 1];
      if (value >= a.value && value <= b.value) {
        final t = ((value - a.value) / (b.value - a.value)).clamp(0.0, 1.0);
        return Color.lerp(a.color, b.color, t) ?? a.color;
      }
    }
    return stops.last.color;
  }

  static String unitFor(StudioLayer layer) => switch (layer) {
        StudioLayer.temp => '°C',
        StudioLayer.effective => '°C محسوسة',
        StudioLayer.speed => 'م/ث',
        StudioLayer.humidity => '%',
        StudioLayer.deadZones => 'مناطق ميتة',
      };
}

class PaletteLegend extends StatelessWidget {
  final StudioLayer layer;
  final double targetTemp;
  final double idealSpeed;

  const PaletteLegend({
    super.key,
    required this.layer,
    required this.targetTemp,
    required this.idealSpeed,
  });

  @override
  Widget build(BuildContext context) {
    final stops = HeatmapPalettes.stopsFor(
      layer,
      targetTemp: targetTemp,
      idealSpeed: idealSpeed,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: StudioColors.bg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: StudioColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            HeatmapPalettes.unitFor(layer),
            style: const TextStyle(color: StudioColors.dimText, fontSize: 10),
          ),
          const SizedBox(width: 8),
          Container(
            width: 110,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                colors: stops.map((s) => s.color).toList(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${stops.first.label} → ${stops.last.label}',
            style: const TextStyle(color: StudioColors.brightText, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
