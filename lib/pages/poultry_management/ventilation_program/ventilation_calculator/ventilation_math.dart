// ventilation_math.dart
// ═══════════════════════════════════════════════════════════════════════
// المعادلات الأساسية للتهوية — V3
// المصادر: Aviagen Ross Broiler Management Manual 2019, MWPS-32,
//          ASHRAE Handbook (HVAC Applications Ch.24), CIGR Handbook
// ═══════════════════════════════════════════════════════════════════════
//
// ⚠️ إصلاح V3: إضافة clamp ذكي للأعمار الصغيرة
//   المشكلة السابقة: maxVent = 0.15 م/ث × 6م² × 3600 = 3240 م³/س في يوم 1
//   → يعني تشغيل 9 شفاطات لعنبر 120م حتى في يوم تسكين!
//   الحل: التهوية القصوى في الأعمار الصغيرة = مضاعف × الدنيا فقط
// ═══════════════════════════════════════════════════════════════════════

import 'dart:math' as math;

/// المحرك الرياضي الأساسي لحسابات التهوية
class VentilationMath {

  // ────────────────────────────────────────────────────────────────────
  // 1. التهوية الدنيا (Minimum Ventilation)
  //    م³/ساعة لكل طائر — جدول Aviagen (2018) الرسمي مع Interpolation خطي
  // ────────────────────────────────────────────────────────────────────

  static const List<MapEntry<double, double>> _minVentPerBirdTable = [
    MapEntry(0.05, 0.080),
    MapEntry(0.10, 0.141),
    MapEntry(0.15, 0.208),
    MapEntry(0.20, 0.258),
    MapEntry(0.25, 0.305),
    MapEntry(0.30, 0.350),
    MapEntry(0.40, 0.435),
    MapEntry(0.50, 0.514),
    MapEntry(0.60, 0.589),
    MapEntry(0.70, 0.661),
    MapEntry(0.80, 0.731),
    MapEntry(0.90, 0.798),
    MapEntry(1.00, 0.864),
    MapEntry(1.20, 0.991),
    MapEntry(1.40, 1.112),
    MapEntry(1.60, 1.229),
    MapEntry(1.80, 1.343),
    MapEntry(1.90, 1.398),
    MapEntry(2.00, 1.453),
    MapEntry(2.20, 1.561),
    MapEntry(2.40, 1.666),
    MapEntry(2.60, 1.769),
    MapEntry(2.80, 1.870),
    MapEntry(3.00, 1.969),
    MapEntry(3.50, 2.211),
    MapEntry(4.00, 2.444),
    MapEntry(4.40, 2.625),
  ];

  /// التهوية الدنيا للطائر الواحد (م³/ساعة/طائر) حسب جدول Aviagen 2018
  static double getMinVentPerBird(double avgWeightKg) {
    if (avgWeightKg <= _minVentPerBirdTable.first.key) {
      return _minVentPerBirdTable.first.value;
    }
    if (avgWeightKg >= _minVentPerBirdTable.last.key) {
      return _minVentPerBirdTable.last.value;
    }
    for (int i = 0; i < _minVentPerBirdTable.length - 1; i++) {
      final p1 = _minVentPerBirdTable[i];
      final p2 = _minVentPerBirdTable[i + 1];
      if (avgWeightKg >= p1.key && avgWeightKg <= p2.key) {
        final ratio = (avgWeightKg - p1.key) / (p2.key - p1.key);
        return p1.value + ratio * (p2.value - p1.value);
      }
    }
    return _minVentPerBirdTable.last.value;
  }

  /// التهوية الدنيا لكل كجم وزن حي (م³/ساعة/كجم) مشتقة من جدول Aviagen 2018
  static double getMinVentPerKg(double avgWeightKg) {
    final w = math.max(0.04, avgWeightKg);
    return getMinVentPerBird(w) / w;
  }

  // ────────────────────────────────────────────────────────────────────
  // 2. التهوية المطلوبة (Required Ventilation) — مُصلحة V3
  //    ⚠️ يتطلب ageInDays لتطبيق الـ clamp الصحيح
  // ────────────────────────────────────────────────────────────────────

  /// حساب التهوية المطلوبة (م³/ساعة) بناءً على الظروف الحالية
  static double getRequiredVent({
    required double totalLiveWeightKg,
    required double avgWeightKg,
    required double outsideTemp,
    required double idealTemp,
    required double idealAirSpeed,
    required double crossSectionArea,
    required int ageInDays,
  }) {
    // الحد الأدنى — دائماً مطلوب
    final minVent = totalLiveWeightKg * getMinVentPerKg(avgWeightKg);

    // الحد الأقصى الخام — من سرعة الهواء المثالية × مساحة المقطع
    double rawMaxVent;
    if (crossSectionArea > 0) {
      rawMaxVent = idealAirSpeed * crossSectionArea * 3600.0;
    } else {
      final maxRate = avgWeightKg < 1.0 ? 5.0 : 10.0;
      rawMaxVent = totalLiveWeightKg * maxRate;
    }

    // ── ✅ الإصلاح الجوهري: clamp للأعمار الصغيرة ──
    // في الأعمار الصغيرة الكتاكيت لا تحتاج سرعة هواء عالية
    // التهوية القصوى = مضاعف × الدنيا لتجنب إعداد شفاطات غير منطقي
    double maxMultiplier;
    if (ageInDays <= 1) { maxMultiplier = 1.0; }
    else if (ageInDays <= 3) { maxMultiplier = 1.1; }
    else if (ageInDays <= 5) { maxMultiplier = 1.3; }
    else if (ageInDays <= 7) { maxMultiplier = 1.5; }
    else if (ageInDays <= 10) { maxMultiplier = 2.0; }
    else if (ageInDays <= 14) { maxMultiplier = 4.5; }
    else if (ageInDays <= 21) { maxMultiplier = 7.0; }
    else { maxMultiplier = double.infinity; }

    final clampedMaxVent = maxMultiplier.isInfinite
        ? rawMaxVent
        : math.min(rawMaxVent, minVent * maxMultiplier);

    final maxVent = math.max(clampedMaxVent, minVent);

    // ── تحديد النمط حسب الحرارة الخارجية ──
    final coldThreshold = idealTemp - 5.0;
    final hotThreshold  = idealTemp + 2.0;

    if (outsideTemp <= coldThreshold) {
      return minVent;
    } else if (outsideTemp >= hotThreshold) {
      return maxVent;
    } else {
      final range = hotThreshold - coldThreshold;
      final ratio = (outsideTemp - coldThreshold) / range;
      return minVent + ratio * (maxVent - minVent);
    }
  }

  // ────────────────────────────────────────────────────────────────────
  // 3. سرعة الهواء المثالية حسب العمر (م/ثانية)
  // ────────────────────────────────────────────────────────────────────

  static const List<MapEntry<int, double>> _airSpeedTable = [
    MapEntry(0,  0.10),   // كتاكيت — أدنى سرعة ممكنة
    MapEntry(7,  0.15),
    MapEntry(14, 0.35),
    MapEntry(21, 1.00),
    MapEntry(28, 2.00),
    MapEntry(35, 2.54),
    MapEntry(42, 3.00),
  ];

  static double getIdealAirSpeed(int ageInDays) {
    if (ageInDays <= _airSpeedTable.first.key) return _airSpeedTable.first.value;
    if (ageInDays >= _airSpeedTable.last.key)  return _airSpeedTable.last.value;
    for (int i = 0; i < _airSpeedTable.length - 1; i++) {
      final p1 = _airSpeedTable[i];
      final p2 = _airSpeedTable[i + 1];
      if (ageInDays >= p1.key && ageInDays <= p2.key) {
        final ratio = (ageInDays - p1.key) / (p2.key - p1.key);
        return p1.value + ratio * (p2.value - p1.value);
      }
    }
    return _airSpeedTable.last.value;
  }

  // ────────────────────────────────────────────────────────────────────
  // 4. حسابات مشتقة أساسية
  // ────────────────────────────────────────────────────────────────────

  /// معدل تغيير الهواء (ACH)
  static double calcACH(double ventM3h, double volumeM3) {
    if (volumeM3 <= 0) return 0.0;
    return ventM3h / volumeM3;
  }

  /// سرعة الهواء الفعلية (م/ثانية)
  static double calcAirSpeed(double ventM3h, double crossSectionArea) {
    if (crossSectionArea <= 0) return 0.0;
    return ventM3h / 3600.0 / crossSectionArea;
  }


  /// كثافة التسكين (كجم/م²)
  static double calcStockingDensity(double totalLiveWeightKg, double floorAreaM2) {
    if (floorAreaM2 <= 0) return 0.0;
    return totalLiveWeightKg / floorAreaM2;
  }

  /// عدد الشفاطات المطلوبة
  static double calcRequiredExhausts(
    double requiredVent,
    double exhaustCapacity,
    double efficiency,
  ) {
    final effective = exhaustCapacity * (efficiency / 100.0);
    if (effective <= 0) return 0.0;
    return requiredVent / effective;
  }

  /// التهوية الفعلية من عدد الشفاطات ونسبة التشغيل (م³/ساعة)
  static double calcActualVentilation({
    required int count,
    required double capacityM3h,
    required double efficiency,
    double dutyPercent = 100.0,
  }) {
    return count *
        capacityM3h *
        (efficiency / 100.0) *
        (dutyPercent / 100.0);
  }

  // ────────────────────────────────────────────────────────────────────
  // 5. تقييمات الجودة
  // ────────────────────────────────────────────────────────────────────

  static String evaluateStockingDensity(double densityKgM2) {
    if (densityKgM2 <= 28) return 'ممتازة ✅';
    if (densityKgM2 <= 33) return 'معتدلة ✅';
    if (densityKgM2 <= 39) return 'مرتفعة ⚠️';
    return 'خطيرة ❌';
  }

  static String evaluateACH(double ach, double outsideTemp, double idealTemp) {
    if (outsideTemp > idealTemp + 2) {
      if (ach >= 60) return 'ممتاز للتبريد النفقي ✅';
      if (ach >= 45) return 'جيد للتبريد ✅';
      return 'بطيء للطقس الحار ❌';
    } else if (outsideTemp <= idealTemp - 5) {
      if (ach < 3)  return 'خطر تراكم غازات ❌';
      if (ach <= 10) return 'مناسب للتهوية الدنيا ✅';
      return 'سريع للطقس البارد ⚠️';
    } else {
      if (ach >= 10 && ach <= 40) return 'مناسب ✅';
      if (ach < 10) return 'بطيء ⚠️';
      return 'مرتفع ⚠️';
    }
  }

  // ────────────────────────────────────────────────────────────────────
  // 6. التوصية الذكية لعدد الشفاطات (نهار/ليل)
  // ────────────────────────────────────────────────────────────────────

  /// حساب عدد الشفاطات الموصى بها + نسبة تشغيل مثالية
  /// يعيد [recommendedCount, dutyPercent]
  static (int count, double duty) calcRecommendedExhausts({
    required double requiredVent,
    required double exhaustCapacity,
    required double efficiency,
    required int maxExhausts,
  }) {
    if (exhaustCapacity <= 0 || efficiency <= 0) return (0, 0);
    final effectivePerFan = exhaustCapacity * (efficiency / 100.0);
    if (effectivePerFan <= 0) return (0, 0);

    final rawFans = requiredVent / effectivePerFan;
    final fullFans = rawFans.floor().clamp(0, maxExhausts);
    final remainder = rawFans - fullFans;

    if (remainder < 0.1) {
      // يكفي عدد كامل من الشفاطات بـ 100%
      return (fullFans, 100.0);
    } else if (fullFans < maxExhausts) {
      // شفاطات كاملة + شفاط إضافي على Timer
      final duty = (remainder * 100).clamp(10.0, 100.0);
      return (fullFans + 1, duty);
    } else {
      // كل الشفاطات تعمل بـ 100%
      return (maxExhausts, 100.0);
    }
  }
}
