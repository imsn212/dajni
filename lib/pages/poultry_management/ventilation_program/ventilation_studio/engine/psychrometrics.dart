// psychrometrics.dart
// حسابات السيكرومتري (ضغط البخار، الرطوبة النوعية، الرطوبة النسبية، البصلة الرطبة)

import 'dart:math' as math;
import 'materials.dart';

class Psychrometrics {
  Psychrometrics._();

  /// ضغط التشبع لبخار الماء (Pa) عند درجة الحرارة T (°C)
  static double saturationVaporPressure(double tempC) {
    return 610.94 * math.exp((17.625 * tempC) / (tempC + 243.04));
  }

  /// نسبة الخلط / الرطوبة النوعية w (kg ماء / kg هواء جاف)
  static double humidityRatio(double tempC, double rhPercent) {
    final rh = rhPercent.clamp(0.0, 100.0);
    final es = saturationVaporPressure(tempC);
    final pv = (rh / 100.0) * es;
    final p = PhysicsConstants.atmosphericPressurePa;
    if (pv >= p * 0.99) return 0.622 * (p * 0.99) / (p * 0.01);
    return 0.622 * pv / (p - pv);
  }

  /// الرطوبة النسبية (%) من نسبة الخلط w ودرجة الحرارة T (°C)
  static double relativeHumidity(double w, double tempC) {
    final es = saturationVaporPressure(tempC);
    if (es <= 0) return 0.0;
    final p = PhysicsConstants.atmosphericPressurePa;
    final pv = (w * p) / (0.622 + math.max(w, 0.0));
    return (100.0 * pv / es).clamp(0.0, 100.0);
  }

  /// درجة حرارة البصلة الرطبة (°C) — معادلة Stull (2011)
  static double wetBulbTemp(double tempC, double rhPercent) {
    final rh = rhPercent.clamp(1.0, 100.0);
    return tempC * math.atan(0.151977 * math.sqrt(rh + 8.313659)) +
        math.atan(tempC + rh) -
        math.atan(rh - 1.676331) +
        0.00391838 * math.pow(rh, 1.5) * math.atan(0.023101 * rh) -
        4.686035;
  }
}
