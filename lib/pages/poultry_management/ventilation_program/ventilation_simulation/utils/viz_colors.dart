// viz_colors.dart — نظام ألوان المحاكاة الهندسية (V2)
// V2: تدرج مستمر بـ Color.lerp + ألوان Dead Zone + Brooding Zone
import 'package:flutter/material.dart';

class VizColors {
  // ── خلفية ──
  static const bg = Color(0xFF0A0E17);
  static const card = Color(0xFF131D2E);
  static const grid = Color(0xFF1A2A3A);

  // ── حدود وتوهج ──
  static const wallGlow = Color(0xFF00BCD4);
  static const wallDim = Color(0xFF1B3A4A);

  // ── حرارة (بارد ← ساخن) ──
  static const coldDeep = Color(0xFF1565C0);
  static const cold = Color(0xFF42A5F5);
  static const coolLight = Color(0xFF4FC3F7);
  static const comfort = Color(0xFF4CAF50);
  static const warm = Color(0xFFCDDC39);
  static const hot = Color(0xFFFF9800);
  static const hotDeep = Color(0xFFE53935);

  // ── معدات ──
  static const fanOn = Color(0xFF00BCD4);
  static const fanOff = Color(0xFF455A64);
  static const window = Color(0xFF66BB6A);
  static const coolPad = Color(0xFF0288D1);
  static const heaterOn = Color(0xFFFF6D00);
  static const heaterOff = Color(0xFF5D4037);

  // ── مناطق خاصة ──
  static const deadZone = Color(0xFFE53935);      // منطقة ركود الهواء
  static const broodingZone = Color(0xFFFFB300);  // منطقة التحضين

  // ── نصوص ──
  static const labelBright = Colors.white;
  static const labelDim = Color(0xFF8899AA);
  static const teal = Color(0xFF00BCD4);

  /// ✅ V2: لون حسب درجة الحرارة — تدرج مستمر بـ Color.lerp
  static Color tempColor(double temp, double ideal) {
    // نطاق: [-6°, +8°] من المثالي → [0.0, 1.0]
    final d = (temp - ideal).clamp(-6.0, 8.0);
    final t = (d + 6.0) / 14.0;

    if (t < 0.20) return Color.lerp(coldDeep, cold, t / 0.20)!;
    if (t < 0.36) return Color.lerp(cold, coolLight, (t - 0.20) / 0.16)!;
    if (t < 0.50) return Color.lerp(coolLight, comfort, (t - 0.36) / 0.14)!;
    if (t < 0.64) return Color.lerp(comfort, warm, (t - 0.50) / 0.14)!;
    if (t < 0.78) return Color.lerp(warm, hot, (t - 0.64) / 0.14)!;
    return Color.lerp(hot, hotDeep, (t - 0.78) / 0.22)!;
  }

  /// لون الرطوبة — تدرج مستمر
  static Color humidityColor(double humidity) {
    final t = ((humidity - 30) / 60).clamp(0.0, 1.0);
    if (t < 0.25) return Color.lerp(hot, warm, t / 0.25)!;          // جاف → دافئ
    if (t < 0.50) return Color.lerp(warm, comfort, (t - 0.25) / 0.25)!; // مقبول
    if (t < 0.75) return Color.lerp(comfort, coolLight, (t - 0.50) / 0.25)!;
    return Color.lerp(coolLight, coldDeep, (t - 0.75) / 0.25)!;     // رطب جداً
  }

  /// لون سرعة الهواء — تدرج مستمر
  static Color airSpeedColor(double speed) {
    final t = (speed / 3.5).clamp(0.0, 1.0);
    if (t < 0.15) return Color.lerp(deadZone, hot, t / 0.15)!;      // ركود → بطيء
    if (t < 0.35) return Color.lerp(hot, warm, (t - 0.15) / 0.20)!;
    if (t < 0.55) return Color.lerp(warm, comfort, (t - 0.35) / 0.20)!; // مثالي
    if (t < 0.75) return Color.lerp(comfort, coolLight, (t - 0.55) / 0.20)!;
    return Color.lerp(coolLight, coldDeep, (t - 0.75) / 0.25)!;     // سريع جداً
  }

  /// لون الضغط — تدرج مستمر
  static Color pressureColor(double pressure) {
    final t = (pressure.abs() / 30).clamp(0.0, 1.0);
    if (t < 0.25) return comfort;
    if (t < 0.50) return Color.lerp(comfort, coolLight, (t - 0.25) / 0.25)!;
    if (t < 0.75) return Color.lerp(coolLight, cold, (t - 0.50) / 0.25)!;
    return Color.lerp(cold, coldDeep, (t - 0.75) / 0.25)!;
  }

  /// لون الهواء الداخل من الشبابيك
  static Color airEntryColor(double outsideTemp, double insideTemp) {
    final d = outsideTemp - insideTemp;
    if (d > 8) return hotDeep;
    if (d > 3) return hot;
    if (d > 0) return warm;
    if (d > -3) return coolLight;
    return cold;
  }
}
