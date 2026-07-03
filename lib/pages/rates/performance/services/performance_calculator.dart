// performance_calculator.dart
// معادلات الأداء والإنتاجية — المصدر: Aviagen / WPSA / معايير الصناعة 2023

class PerformanceCalculator {
  // ══════════════════════════════════════════════
  // معدل التحويل الغذائي FCR
  // ══════════════════════════════════════════════

  /// FCR = إجمالي العلف ÷ إجمالي الوزن المكتسب
  static double calcFCR(double totalFeedKg, double totalWeightGainKg) {
    if (totalWeightGainKg <= 0) return 0;
    return totalFeedKg / totalWeightGainKg;
  }

  /// تقييم FCR — معايير محدّثة 2023 (Ross 308 / Cobb 500)
  /// المصدر: Aviagen Ross 308 Performance Objectives 2023
  static String getFCRRating(double fcr) {
    if (fcr <= 0) return 'لم يحسب';
    if (fcr < 1.55) return 'ممتاز 🌟';
    if (fcr < 1.65) return 'جيد جداً ✅';
    if (fcr < 1.80) return 'جيد 👍';
    if (fcr < 2.00) return 'متوسط ⚠️';
    return 'ضعيف ❌';
  }

  /// FCR المصحح لوزن مختلف عن الوزن المرجعي (Corrected FCR)
  /// يُستخدم لمقارنة دورات بأوزان مختلفة
  static double calcCorrectedFCR(double fcr, double actualWeightKg, double referenceWeightKg) {
    if (referenceWeightKg <= 0 || actualWeightKg <= 0) return fcr;
    return fcr + ((actualWeightKg - referenceWeightKg) * 0.05);
  }

  // ══════════════════════════════════════════════
  // معامل الكفاءة الأوروبي EPEF
  // ══════════════════════════════════════════════

  /// EPEF = (متوسط الوزن كجم × نسبة البقاء%) ÷ (FCR × العمر) × 100
  /// المصدر: WPSA — European Production Efficiency Factor
  static double calcEPEF(
    double avgWeightKg,
    double survivalRatePercent,
    int ageInDays,
    double fcr,
  ) {
    if (ageInDays <= 0 || fcr <= 0) return 0;
    return (avgWeightKg * survivalRatePercent) / (ageInDays * fcr) * 100;
  }

  /// تقييم EPEF
  static String getEPEFRating(double epef) {
    if (epef >= 450) return 'ممتاز جداً 🌟';
    if (epef >= 400) return 'ممتاز ✅';
    if (epef >= 350) return 'جيد جداً 👍';
    if (epef >= 300) return 'جيد 📈';
    if (epef >= 250) return 'متوسط ⚠️';
    return 'ضعيف ❌';
  }

  // ══════════════════════════════════════════════
  // معدل النمو اليومي ADG
  // ══════════════════════════════════════════════

  /// ADG (جرام/يوم) = (الوزن النهائي − وزن الكتكوت) ÷ عدد الأيام
  static double calcADG(double finalWeightGrams, double chickWeightGrams, int ageInDays) {
    if (ageInDays <= 0) return 0;
    return (finalWeightGrams - chickWeightGrams) / ageInDays;
  }

  /// تقييم ADG لتسمين اللحم (Ross 308 مرجع)
  static String getADGRating(double adgGrams, int ageInDays) {
    // ADG المرجعي لـ Ross 308: ~55-60 جرام/يوم في نهاية الدورة
    if (ageInDays <= 0) return 'لم يحسب';
    if (adgGrams >= 60) return 'ممتاز 🌟';
    if (adgGrams >= 55) return 'جيد جداً ✅';
    if (adgGrams >= 48) return 'جيد 👍';
    if (adgGrams >= 40) return 'متوسط ⚠️';
    return 'ضعيف ❌';
  }

  // ══════════════════════════════════════════════
  // نسبة النفوق
  // ══════════════════════════════════════════════

  /// نسبة النفوق % = (عدد النافق ÷ العدد الكلي) × 100
  static double calcMortalityRate(int mortalityCount, int initialCount) {
    if (initialCount <= 0) return 0;
    return (mortalityCount / initialCount) * 100;
  }

  /// نسبة البقاء %
  static double calcSurvivalRate(double mortalityRate) => 100 - mortalityRate;

  /// تقييم نسبة النفوق (الدورة الكاملة)
  static String getMortalityRating(double mortalityPercent) {
    if (mortalityPercent <= 2.0) return 'ممتاز 🌟';
    if (mortalityPercent <= 3.5) return 'جيد ✅';
    if (mortalityPercent <= 5.0) return 'مقبول ⚠️';
    if (mortalityPercent <= 7.0) return 'مرتفع ⚠️';
    return 'مرتفع جداً ❌ (تحقق من المرض)';
  }

  // ══════════════════════════════════════════════
  // الوزن المكتسب
  // ══════════════════════════════════════════════

  /// إجمالي الوزن المكتسب (كجم)
  static double calcTotalWeightGain(int remainingBirds, double weightGainPerBirdGrams) {
    return (remainingBirds * weightGainPerBirdGrams) / 1000;
  }

  // ══════════════════════════════════════════════
  // مؤشر الأداء الشامل (PEF — Production Efficiency Factor)
  // ══════════════════════════════════════════════
  // بديل EPEF شائع الاستخدام في بعض الأسواق

  /// PEF = (نسبة البقاء% × متوسط الوزن كجم) ÷ (FCR × العمر) × 100
  /// مطابق لـ EPEF في الحساب
  static double calcPEF(
    double avgWeightKg,
    double survivalRatePercent,
    int ageInDays,
    double fcr,
  ) => calcEPEF(avgWeightKg, survivalRatePercent, ageInDays, fcr);
}
