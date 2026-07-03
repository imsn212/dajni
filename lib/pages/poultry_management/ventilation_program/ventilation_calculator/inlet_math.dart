// inlet_math.dart
// ═══════════════════════════════════════════════════════════════════════
// حسابات الفتحات والشبابيك (Inlets / Windows)
// المصادر: Aviagen Environmental Management Ch.5
// ═══════════════════════════════════════════════════════════════════════

/// حسابات الفتحات وتوزيع الهواء
class InletMath {

  // ────────────────────────────────────────────────────────────────────
  // 1. مساحة الفتحات
  // ────────────────────────────────────────────────────────────────────

  /// إجمالي مساحة الفتحات (م²)
  static double totalInletArea(int count, double widthM, double heightM) {
    return count * widthM * heightM;
  }

  // ────────────────────────────────────────────────────────────────────
  // 2. سرعة الهواء من الفتحات
  //    المدى المثالي: 3.0 - 5.0 م/ثانية
  //    < 2.0 → الهواء البارد يسقط على الفرشة والطيور
  //    > 5.5 → ضوضاء + توزيع غير متجانس
  //    المصدر: Aviagen Ch.5 — Static Pressure & Inlet Speed
  // ────────────────────────────────────────────────────────────────────

  /// سرعة الهواء من الفتحات (م/ثانية)
  /// [ventM3h] التهوية الفعلية (م³/ساعة)
  /// [totalInletAreaM2] إجمالي مساحة الفتحات (م²)
  static double inletAirSpeed(double ventM3h, double totalInletAreaM2) {
    if (totalInletAreaM2 <= 0) return 0.0;
    return ventM3h / 3600.0 / totalInletAreaM2;
  }

  /// تقييم سرعة الهواء من الفتحات
  static String evaluateInletSpeed(double speedMs) {
    if (speedMs <= 0) return '—';
    if (speedMs < 2.0) return 'بطيئة — الهواء يسقط على الفرشة ❌';
    if (speedMs < 3.0) return 'أقل من المثالي ⚠️';
    if (speedMs <= 5.0) return 'مثالية ✅';
    if (speedMs <= 6.0) return 'مرتفعة ⚠️';
    return 'عالية جداً — ضوضاء وتوزيع غير متجانس ❌';
  }

  // ────────────────────────────────────────────────────────────────────
  // 3. مساحة الفتحات المثالية
  //    القاعدة: للحفاظ على سرعة 4 م/ث عند التهوية الدنيا
  //    Area = VentMin / 3600 / 4.0
  // ────────────────────────────────────────────────────────────────────

  /// المساحة المثالية للفتحات (م²) للحفاظ على سرعة 4 م/ث
  /// [minVentM3h] التهوية الدنيا (م³/ساعة)
  /// [targetSpeedMs] سرعة مستهدفة (افتراضي 4 م/ث)
  static double idealInletArea(double minVentM3h, {double targetSpeedMs = 4.0}) {
    if (targetSpeedMs <= 0) return 0.0;
    return minVentM3h / 3600.0 / targetSpeedMs;
  }

  // ────────────────────────────────────────────────────────────────────
  // 4. الضغط الساكن (Static Pressure)
  //    العلاقة بين سرعة الهواء والضغط الساكن
  //    المصدر: ASHRAE — SP = 0.5 × ρ × v²
  //    ρ (air density) ≈ 1.2 كجم/م³ عند مستوى البحر
  // ────────────────────────────────────────────────────────────────────

  /// الضغط الساكن المقدر (باسكال)
  /// [airSpeedMs] سرعة الهواء (م/ثانية)
  static double estimateStaticPressure(double airSpeedMs) {
    const airDensity = 1.2; // كجم/م³
    return 0.5 * airDensity * airSpeedMs * airSpeedMs;
  }

  /// تحويل الضغط الساكن من باسكال إلى إنش ماء
  /// 1 Pa = 0.00401865 inH2O
  static double pascalToInchWater(double pascal) {
    return pascal * 0.00401865;
  }

  /// تقييم الضغط الساكن
  /// المدى المثالي: 12-37 Pa (0.05-0.15 inH2O)
  static String evaluateStaticPressure(double pressurePa) {
    final inH2O = pascalToInchWater(pressurePa);
    if (inH2O < 0.03) return 'ضغط منخفض جداً — فتحات كبيرة ⚠️';
    if (inH2O < 0.05) return 'ضغط منخفض ⚠️';
    if (inH2O <= 0.15) return 'مثالي ✅';
    if (inH2O <= 0.25) return 'مرتفع ⚠️';
    return 'مرتفع جداً — فتحات صغيرة ❌';
  }
}
