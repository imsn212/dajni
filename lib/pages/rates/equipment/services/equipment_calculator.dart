// equipment_calculator.dart
// معادلات المعدات — المصدر: Merck Vet Manual / Aviagen / MWPS-32

import 'dart:math';

class EquipmentCalculator {
  // ─── كثافة التسكين الموصى بها (كجم/م²) حسب الوزن المستهدف ──────
  // المصدر: EU Directive 2007/43/EC + Aviagen Ross Management Guide
  static double getIdealDensityKgPerM2({
    double targetWeightKg = 2.5,
    bool isWellVentilated = true,
  }) {
    // الحد القانوني الأوروبي: 33 كجم/م² (يمكن رفعه لـ 39 أو 42 بشروط)
    if (targetWeightKg <= 1.5) return 30.0;
    if (targetWeightKg <= 2.0) return 33.0;
    if (targetWeightKg <= 2.5) return 36.0;
    if (targetWeightKg <= 3.0) return isWellVentilated ? 39.0 : 36.0;
    return isWellVentilated ? 42.0 : 38.0;
  }

  /// الكثافة الحالية بعدد الطيور (طائر/م²)
  static double calcDensityByBirds(int birdCount, double areaM2) {
    if (areaM2 <= 0) return 0;
    return birdCount / areaM2;
  }

  /// الكثافة الحالية بالوزن الحي (كجم/م²)
  static double calcDensityByWeight(
      int birdCount, double avgWeightKg, double areaM2) {
    if (areaM2 <= 0) return 0;
    return (birdCount * avgWeightKg) / areaM2;
  }

  /// المساحة المطلوبة لكثافة مثالية (م²)
  static double calcRequiredAreaByWeight(
      int birdCount, double targetWeightKg, double targetDensityKgPerM2) {
    if (targetDensityKgPerM2 <= 0) return 0;
    return (birdCount * targetWeightKg) / targetDensityKgPerM2;
  }

  // ─── العلافات ──────────────────────────────────────────────────────
  // المصدر: Merck Veterinary Manual + Aviagen Equipment Guide
  static int getBirdsPerPanFeeder(int ageInDays) {
    // Pan feeders (12 بوصة)
    if (ageInDays <= 7)  return 80;  // كتاكيت صغيرة
    if (ageInDays <= 14) return 70;
    if (ageInDays <= 21) return 60;
    if (ageInDays <= 28) return 55;
    return 50;  // 29+ يوم
  }

  static int calcPanFeedersCount(int birdCount, int ageInDays) {
    return (birdCount / getBirdsPerPanFeeder(ageInDays)).ceil();
  }

  // ─── المساقي ───────────────────────────────────────────────────────
  /// نبل (Nipple Drinkers)
  /// المصدر: 8-12 طائر/نبل للتسمين، 10-15 للبياض
  static int calcNippleDrinkers(int birdCount, {int birdsPerNipple = 10}) {
    return (birdCount / birdsPerNipple).ceil();
  }

  /// مساقي جرس (Bell Drinkers) — 80-100 طائر/مسقى
  static int calcBellDrinkers(int birdCount, {int birdsPerDrinker = 90}) {
    return (birdCount / birdsPerDrinker).ceil();
  }

  // ─── الإضاءة ───────────────────────────────────────────────────────
  // المصدر: Aviagen Lighting Recommendations 2023 + Cobb Lighting Guide

  /// اللوكس الموصى به حسب المرحلة
  static double getRecommendedLux(int ageInDays, {bool isLayer = false}) {
    if (isLayer) return 15.0;  // 10-20 لوكس للبياض
    if (ageInDays <= 7)  return 40.0;  // 30-50 لوكس أول أسبوع — تشجيع الكتاكيت
    if (ageInDays <= 14) return 20.0;  // تقليل تدريجي
    return 7.5;                         // 5-10 لوكس للنمو
  }

  /// ساعات الإضاءة الموصى بها حسب العمر
  static int getRecommendedLightHours(int ageInDays, {bool isLayer = false}) {
    if (isLayer) return 16;  // البياض المنتج: 14-16 ساعة
    if (ageInDays <= 7) return 23;
    return 17;  // 16-18 ساعة للتسمين
  }

  /// عدد اللمبات المطلوبة حسب اللومن
  /// المعادلة: عدد اللمبات = (مساحة × لوكس مطلوب) ÷ لومن اللمبة
  static int calcBulbsByLux(
      double areaM2, double requiredLux, double bulbLumens) {
    if (bulbLumens <= 0) return 0;
    final totalLumens = areaM2 * requiredLux;
    return (totalLumens / bulbLumens).ceil();
  }

  /// عدد اللمبات حسب الواط
  /// المعادلة: للتسمين: 3-5 واط/م²، للبياض: 2.7 واط/م²
  static int calcBulbsByWatts(
      double areaM2, double wattsPerM2, double bulbWatts) {
    if (bulbWatts <= 0) return 0;
    return ((areaM2 * wattsPerM2) / bulbWatts).ceil();
  }

  /// المسافة بين اللمبات (م)
  /// المعادلة: المسافة = 1.5 × ارتفاع اللمبة عن الطيور
  static double calcBulbSpacing(double lightHeightM) => 1.5 * lightHeightM;

  // ─── خلايا التبريد (Cooling Pad / Evaporative Cooling) ───────────
  // المصدر: MWPS-32 + ASHRAE
  /// مساحة الباد المطلوبة (قدم²)
  /// - باد 6 بوصة: السرعة المثالية 250 قدم/دقيقة → 1 قدم²/250 CFM
  /// - باد 4 بوصة: السرعة المثالية 150 قدم/دقيقة → 1 قدم²/150 CFM
  static double calcCoolingPadArea(double totalCFM, int padThicknessInches) {
    if (padThicknessInches == 6) {
      return totalCFM / 250.0;  // 250 FPM عبر الباد 6 بوصة
    } else {
      return totalCFM / 150.0;  // 150 FPM عبر الباد 4 بوصة
    }
  }

  // ─── السخانات ──────────────────────────────────────────────────────
  /// عدد السخانات المطلوبة
  /// المعادلة: BTU المطلوبة ÷ قدرة السخان الواحد
  static int calcHeatersCount(double requiredBTU, double heaterBTU) {
    if (heaterBTU <= 0) return 0;
    return (requiredBTU / heaterBTU).ceil();
  }

  // ─── الفرشة ────────────────────────────────────────────────────────
  /// كمية الفرشة المطلوبة (طن)
  /// عمق الفرشة: 7-10 سم، كثافة نشارة الخشب: 200-350 كجم/م³
  static double calcLitterAmount(
    double areaM2, {
    double depthCm = 8.0,       // العمق المثالي
    double densityKgPerM3 = 250, // كثافة الفرشة
  }) {
    final volumeM3 = areaM2 * (depthCm / 100);
    return (volumeM3 * densityKgPerM3) / 1000;  // بالطن
  }

  // ─── التقييمات ─────────────────────────────────────────────────────
  /// تقييم الكثافة بالوزن
  static String getDensityRating(double densityKgPerM2) {
    if (densityKgPerM2 <= 33) return 'مثالية ✅ (≤33 كجم/م²)';
    if (densityKgPerM2 <= 39) return 'مقبولة ⚠️ (يحتاج تهوية جيدة)';
    if (densityKgPerM2 <= 42) return 'مرتفعة ⚠️ (يحتاج إدارة محكمة)';
    return 'مرتفعة جداً ❌ (خطر على صحة الطيور)';
  }

  /// تقييم الكثافة بعدد الطيور
  static String getBirdDensityRating(double birdsPerM2) {
    if (birdsPerM2 <= 12) return 'مثالية ✅';
    if (birdsPerM2 <= 15) return 'مقبولة ⚠️';
    if (birdsPerM2 <= 18) return 'مرتفعة ⚠️';
    return 'مرتفعة جداً ❌';
  }
}
