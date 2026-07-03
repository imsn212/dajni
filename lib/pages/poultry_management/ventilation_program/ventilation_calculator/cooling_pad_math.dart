// cooling_pad_math.dart
// ═══════════════════════════════════════════════════════════════════════
// حسابات خلايا التبريد التبخيري (Evaporative Cooling Pads)
// المصادر: Munters Technical Data, Aviagen Ch.6
// ═══════════════════════════════════════════════════════════════════════

import 'dart:math' as math;

/// حسابات خلايا التبريد التبخيري
class CoolingPadMath {

  // ────────────────────────────────────────────────────────────────────
  // 1. المساحة المطلوبة لخلايا التبريد
  //    القاعدة: سرعة مرور الهواء = 1.5-2.0 م/ث لسمك 15 سم
  //    أو 6000 م³/ساعة لكل م² من خلايا 15 سم
  //    لسمك 10 سم: 4500 م³/ساعة لكل م²
  // ────────────────────────────────────────────────────────────────────

  /// المعدل القياسي حسب سمك الخلية (م³/ساعة لكل م²)
  static double flowRatePerM2(double thicknessCm) {
    if (thicknessCm >= 15) return 6000.0;   // خلية 15 سم
    if (thicknessCm >= 10) return 4500.0;   // خلية 10 سم
    return 3500.0;                           // أقل من 10 سم
  }

  /// المساحة المطلوبة لخلايا التبريد (م²)
  /// [maxVentM3h] أقصى تهوية نفقية مطلوبة (م³/ساعة)
  /// [padThicknessCm] سمك الخلية (سم)
  static double requiredPadArea(double maxVentM3h, {double padThicknessCm = 15}) {
    final rate = flowRatePerM2(padThicknessCm);
    if (rate <= 0) return 0.0;
    return maxVentM3h / rate;
  }

  /// تقييم مساحة خلايا التبريد الحالية
  /// [actualArea] المساحة الفعلية (م²)
  /// [maxVentM3h] أقصى تهوية (م³/ساعة)
  /// [padThicknessCm] سمك الخلية (سم)
  static String evaluatePadArea(
    double actualArea,
    double maxVentM3h, {
    double padThicknessCm = 15,
  }) {
    final required = requiredPadArea(maxVentM3h, padThicknessCm: padThicknessCm);
    if (required <= 0) return '—';
    final ratio = actualArea / required;
    if (ratio >= 1.0) return 'ممتازة ✅';
    if (ratio >= 0.85) return 'كافية ✅';
    if (ratio >= 0.7) return 'أقل من المطلوب ⚠️ (${(ratio * 100).toStringAsFixed(0)}%)';
    return 'غير كافية ❌ (${(ratio * 100).toStringAsFixed(0)}%)';
  }

  // ────────────────────────────────────────────────────────────────────
  // 2. كفاءة التبريد
  //    المصدر: ASHRAE — Evaporative Cooling Efficiency
  //    القانون: η = (T_in - T_out) / (T_in - T_wb) × 100
  //    T_wb (Wet Bulb) ≈ actualTemp - ((100 - humidity) / 5)
  // ────────────────────────────────────────────────────────────────────

  /// تقدير حرارة الترمومتر المبلل (Wet Bulb Temperature)
  /// Stull (2011) approximation — دقة ±0.3°C
  /// المصدر: Roland Stull, "Wet-Bulb Temperature from Relative Humidity and Air Temperature"
  /// Journal of Applied Meteorology and Climatology, 2011
  static double estimateWetBulb(double tempC, double humidityPercent) {
    final rh = humidityPercent.clamp(5.0, 99.0);
    final t = tempC;
    return t * math.atan(0.151977 * math.sqrt(rh + 8.313659)) +
        math.atan(t + rh) -
        math.atan(rh - 1.676331) +
        0.00391838 * math.pow(rh, 1.5) * math.atan(0.023101 * rh) -
        4.686035;
  }

  /// تقريب بسيط لحرارة Wet Bulb (متروك كمرجع فقط)
  /// المصدر: FAO simplified formula
  static double simpleWetBulb(double tempC, double humidityPercent) {
    return tempC - ((100.0 - humidityPercent) / 5.0);
  }

  /// كفاءة التبريد الفعلية (%)
  /// [inletTemp] حرارة الهواء قبل الخلية
  /// [outletTemp] حرارة الهواء بعد الخلية
  /// [humidity] الرطوبة النسبية (%)
  static double coolingEfficiency(
    double inletTemp,
    double outletTemp,
    double humidity,
  ) {
    final wetBulb = estimateWetBulb(inletTemp, humidity);
    final denominator = inletTemp - wetBulb;
    if (denominator <= 0) return 0.0;
    return ((inletTemp - outletTemp) / denominator * 100.0).clamp(0.0, 100.0);
  }

  /// درجة الحرارة المتوقعة بعد خلايا التبريد
  /// [padEfficiency] كفاءة الخلية (%)  — 85% لـ 15 سم، 75% لـ 10 سم
  static double expectedTempAfterPad(
    double outsideTemp,
    double humidity, {
    double padEfficiency = 85.0,
  }) {
    final wetBulb = estimateWetBulb(outsideTemp, humidity);
    final drop = (outsideTemp - wetBulb) * (padEfficiency / 100.0);
    return outsideTemp - drop;
  }

  // ────────────────────────────────────────────────────────────────────
  // 3. توصيات التشغيل
  // ────────────────────────────────────────────────────────────────────

  /// توصية تشغيل خلايا التبريد
  /// تعتمد على الرطوبة الحالية — الرطوبة العالية تمنع التبريد التبخيري
  static String operatingRecommendation(double humidity, double outsideTemp, double idealTemp) {
    if (outsideTemp <= idealTemp) {
      return '⛔ لا تُشغّل — الحرارة مناسبة أو باردة';
    }
    if (humidity < 40) {
      return '✅ شغّل باستمرار — الرطوبة منخفضة والتبريد سيكون فعّالاً جداً';
    }
    if (humidity <= 60) {
      return '✅ شغّل بشكل مستمر — كفاءة جيدة';
    }
    if (humidity <= 75) {
      return '⚠️ تشغيل متقطع (30 ثانية ON / 5 دقائق OFF) — الرطوبة معتدلة';
    }
    return '❌ أوقف المضخات — الرطوبة عالية جداً! اعتمد على Wind Chill فقط';
  }
}
