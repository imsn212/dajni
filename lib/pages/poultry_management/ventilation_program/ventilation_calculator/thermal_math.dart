// thermal_math.dart
// ═══════════════════════════════════════════════════════════════════════
// حسابات الحرارة المحسوسة وإنتاج الطاقة الحرارية
// المصادر: CIGR Handbook Section II (Animal Housing), ASHRAE Ch.24,
//          Czarick & Fairchild (UGA Poultry Housing Tips)
// ═══════════════════════════════════════════════════════════════════════

import 'dart:math' as math;

/// حسابات ديناميكا الحرارة في العنبر
class ThermalMath {

  // ────────────────────────────────────────────────────────────────────
  // 1. الحرارة المحسوسة (Effective Temperature / Feels-Like)
  //    تجمع بين: حرارة الهواء + تأثير الرطوبة + تأثير Wind Chill
  //    هذه القيمة هي ما "يشعر به الطائر" وليس ما يقرأه الترمومتر
  // ────────────────────────────────────────────────────────────────────

  /// معاملات Wind Chill حسب العمر — الكتاكيت أكثر حساسية
  /// المصدر: Aviagen Environmental Management, Table 4.1
  static double _windChillFactor(int ageInDays) {
    if (ageInDays <= 3)  return 6.0;   // حساسية قصوى
    if (ageInDays <= 7)  return 5.0;
    if (ageInDays <= 14) return 4.0;
    if (ageInDays <= 21) return 3.0;
    if (ageInDays <= 28) return 2.5;
    return 2.0;                         // طيور بالغة
  }

  /// حساب الحرارة المحسوسة (Effective Temperature)
  /// [actualTemp] درجة الحرارة الفعلية داخل العنبر (°C)
  /// [humidity] الرطوبة النسبية (%)
  /// [airSpeedMs] سرعة الهواء (م/ثانية)
  /// [ageInDays] عمر الطائر (يوم)
  /// العائد: درجة الحرارة المحسوسة (°C)
  static double getEffectiveTemp(
    double actualTemp,
    double humidity,
    double airSpeedMs,
    int ageInDays,
  ) {
    // ── تأثير الرطوبة: يرفع المحسوسة فقط في الأجواء الدافئة (T > 24°C) ──
    double rhEffect = 0.0;
    if (actualTemp > 24.0) {
      final warmScale = ((actualTemp - 24.0) / 8.0).clamp(0.0, 1.0);
      rhEffect = ((humidity - 50.0) / 10.0) * warmScale * 1.2;
    } else if (humidity < 45.0 && ageInDays <= 7) {
      // الجفاف الشديد في التحضين يبرد الكتكوت قليلاً عبر التبخر
      rhEffect = -((45.0 - humidity) / 15.0) * 0.8;
    }

    // ── تأثير Wind Chill المعتمد على العمر والحرارة (يفقد أثره فوق 38°C) ──
    final vThreshold = ageInDays <= 7 ? 0.15 : (ageInDays <= 14 ? 0.20 : 0.30);
    double windChill = 0.0;
    if (actualTemp < 38.0 && airSpeedMs > vThreshold) {
      final factor = _windChillFactor(ageInDays);
      final tempScale = ((38.0 - actualTemp) / 12.0).clamp(0.25, 1.25);
      windChill = (airSpeedMs - vThreshold) * factor * tempScale;
    }

    return actualTemp + rhEffect - windChill;
  }

  // ────────────────────────────────────────────────────────────────────
  // 2. إنتاج الحرارة (Heat Production)
  //    المصدر: CIGR Handbook — Total Heat Production for Broilers
  //    القانون: THP = 10.62 × W^0.75 (Watts per bird)
  //    W = وزن الطائر بالكيلوجرام
  // ────────────────────────────────────────────────────────────────────

  /// الحرارة الكلية التي ينتجها طائر واحد (وات)
  /// [weightKg] وزن الطائر (كجم)
  static double birdHeatProductionWatts(double weightKg) {
    if (weightKg <= 0) return 0.0;
    return 10.62 * math.pow(weightKg, 0.75);
  }

  /// إجمالي الحرارة في العنبر (وات)
  static double totalHeatProductionWatts(int birdCount, double weightKg) {
    return birdCount * birdHeatProductionWatts(weightKg);
  }

  /// إجمالي الحرارة (كيلو كالوري/ساعة)
  /// 1 Watt = 0.859845 Kcal/h
  static double totalHeatProductionKcalH(int birdCount, double weightKg) {
    return totalHeatProductionWatts(birdCount, weightKg) * 0.859845;
  }

  // ────────────────────────────────────────────────────────────────────
  // 3. عجز التدفئة (Heating Deficit)
  //    لو الحرارة أقل من المطلوب، كم طاقة تدفئة نحتاج؟
  //    القانون: Q = V × ΔT × ρ × Cp / 3600
  //    V = حجم العنبر (م³), ΔT = الفرق (°C)
  //    ρ × Cp ≈ 0.34 Wh/(م³.°C) للهواء عند مستوى البحر
  // ────────────────────────────────────────────────────────────────────

  /// حساب عجز التدفئة (كيلوواط)
  /// يعود بقيمة موجبة إذا كان هناك عجز، أو 0 إذا لم يكن هناك حاجة
  /// [actualTemp] الحرارة الحالية
  /// [idealTemp] الحرارة المطلوبة
  /// [volumeM3] حجم العنبر
  static double calcHeatingDeficitKW(
    double actualTemp,
    double idealTemp,
    double volumeM3, {
    double totalHeatProductionW = 0.0,
  }) {
    final deficit = idealTemp - actualTemp;
    if (deficit <= 0) return 0.0;
    // Q = V × ΔT × 0.34 / 1000 (تحويل من وات لكيلوواط)
    final requiredHeatingKW = volumeM3 * deficit * 0.34 / 1000.0;
    final actualDeficitKW = requiredHeatingKW - (totalHeatProductionW / 1000.0);
    return math.max(0.0, actualDeficitKW);
  }

  /// حساب عجز التدفئة (BTU/h)
  /// 1 kW = 3412.14 BTU/h
  static double calcHeatingDeficitBTU(
    double actualTemp,
    double idealTemp,
    double volumeM3, {
    double totalHeatProductionW = 0.0,
  }) {
    return calcHeatingDeficitKW(actualTemp, idealTemp, volumeM3, totalHeatProductionW: totalHeatProductionW) * 3412.14;
  }

  // ────────────────────────────────────────────────────────────────────
  // 4. تقييم الحالة الحرارية
  // ────────────────────────────────────────────────────────────────────

  /// هل يوجد إجهاد حراري؟ (فرق أكثر من +2.5°C)
  static bool isHeatStress(double actualTemp, double idealTemp) =>
      (actualTemp - idealTemp) > 2.5;

  /// هل يوجد إجهاد برد؟ (فرق أقل من -2.5°C)
  static bool isColdStress(double actualTemp, double idealTemp) =>
      (actualTemp - idealTemp) < -2.5;

  /// تقييم الحرارة المحسوسة مقارنة بالمثالية
  static String evaluateEffectiveTemp(double effectiveTemp, double idealTemp) {
    final diff = effectiveTemp - idealTemp;
    if (diff > 4.0) return 'إجهاد حراري شديد 🔴';
    if (diff > 2.5) return 'إجهاد حراري ⚠️';
    if (diff < -4.0) return 'برودة شديدة 🔵';
    if (diff < -2.5) return 'تيارات باردة ⚠️';
    return 'حرارة محسوسة ممتازة ✅';
  }

  /// تقييم الرطوبة النسبية
  static String evaluateHumidity(double humidity) {
    if (humidity > 80) return 'خطيرة — تراكم أمونيا ❌';
    if (humidity > 70) return 'مرتفعة ⚠️';
    if (humidity < 30) return 'منخفضة جداً ❌';
    if (humidity < 40) return 'منخفضة ⚠️';
    return 'مناسبة ✅';
  }

  // ────────────────────────────────────────────────────────────────────
  // 5. Temperature-Humidity Index (THI) — مؤشر الحرارة والرطوبة
  //    مقياس أكثر دقة من Effective Temperature لقياس الإجهاد الحراري
  //    المصدر: Kelly & Bond (1971) — يستخدم في أبحاث الدواجن
  // ────────────────────────────────────────────────────────────────────

  /// حساب مؤشر THI
  /// THI = 0.8 × T + (RH/100) × (T - 14.4) + 46.4
  static double calcTHI(double tempC, double humidityPercent) {
    return 0.8 * tempC + (humidityPercent / 100.0) * (tempC - 14.4) + 46.4;
  }

  /// تقييم مستوى الإجهاد بناءً على THI
  static String evaluateTHI(double thi) {
    if (thi > 90) return 'إجهاد حراري خطر جداً 🔴';
    if (thi > 84) return 'إجهاد حراري شديد ⚠️';
    if (thi > 79) return 'تحت الإجهاد — راقب القطيع';
    if (thi > 74) return 'مريح مع احتياط';
    return 'مريح ✅';
  }

  // ────────────────────────────────────────────────────────────────────
  // 6. الحرارة المحسوسة مقسمة (Sensible / Latent Heat Split)
  //    المصدر: CIGR — النسبة تتغير مع ارتفاع حرارة البيئة
  // ────────────────────────────────────────────────────────────────────

  /// الحرارة المحسوسة فقط لطائر واحد (وات) — تسخّن الهواء
  static double sensibleHeatWatts(double weightKg, double ambientTempC) {
    final total = birdHeatProductionWatts(weightKg);
    // نسبة Sensible تتراجع كلما ارتفعت الحرارة (يزداد التبخر والحرارة الكامنة)
    // من 70% عند 24°C إلى 46% عند 32°C = انخفاض 24% خلال 8°C = 0.03/°C
    final ratio = ambientTempC < 18
        ? 0.78
        : ambientTempC < 24
            ? (0.78 - (ambientTempC - 18) * 0.013)
            : (ambientTempC < 32
                ? (0.70 - (ambientTempC - 24) * 0.03)
                : 0.46);
    return total * ratio.clamp(0.35, 0.80);
  }

  /// الحرارة الكامنة (Latent Heat) — تبخر ← ترطيب الهواء
  static double latentHeatWatts(double weightKg, double ambientTempC) {
    return birdHeatProductionWatts(weightKg) - sensibleHeatWatts(weightKg, ambientTempC);
  }

  // ────────────────────────────────────────────────────────────────────
  // 7. مؤشر الراحة الحرارية الشامل (Thermal Comfort Score)
  //    يجمع بين: الحرارة المحسوسة + THI + الرطوبة
  //    العائد: 0 (أسوأ) → 100 (مثالي)
  // ────────────────────────────────────────────────────────────────────

  /// حساب نقاط الراحة الحرارية الشاملة (0-100)
  static double calcThermalComfortScore({
    required double effectiveTemp,
    required double idealTemp,
    required double humidity,
    required double thi,
  }) {
    double score = 100;

    // خصم بناءً على الفرق عن المثالي
    final tempDiff = (effectiveTemp - idealTemp).abs();
    score -= tempDiff * 8;

    // خصم بناءً على الرطوبة
    if (humidity > 75) score -= (humidity - 75) * 1.5;
    if (humidity < 40) score -= (40 - humidity) * 1.0;

    // خصم بناءً على THI
    if (thi > 79) score -= (thi - 79) * 2;

    return score.clamp(0, 100);
  }
}

