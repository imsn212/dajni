// egg_production_calculator.dart
// معادلات إنتاج البيض — المصدر: Hy-Line / ISA / TNAU Poultry Science

class EggProductionCalculator {
  /// نسبة الإنتاج اليومية (Hen-Day Egg Production %)
  /// HDEP = (عدد البيض / عدد الدجاج الحي) × 100
  static double calcHenDayProduction(int eggsProduced, int liveHens) {
    if (liveHens <= 0) return 0;
    return (eggsProduced / liveHens) * 100;
  }

  /// نسبة الإنتاج التراكمية لفترة معينة
  /// HDEP = (إجمالي البيض) ÷ (إجمالي أيام × عدد الدجاج الأولي) × 100
  static double calcCumulativeHenDayProduction({
    required int totalEggs,
    required int initialHens,
    required int days,
  }) {
    final henDays = initialHens * days;
    if (henDays <= 0) return 0;
    return (totalEggs / henDays) * 100;
  }

  /// معدل إنتاج الدجاجة الواحدة (بيضة/دجاجة/سنة)
  static double calcEggsPerHenPerYear(double dailyHDEP) {
    return dailyHDEP / 100 * 365;
  }

  /// كتلة البيض اليومية (Egg Mass — جرام/دجاجة/يوم)
  /// Egg Mass = HDEP% × متوسط وزن البيضة (جرام) ÷ 100
  static double calcEggMass(double hdepPercent, double avgEggWeightGrams) {
    return (hdepPercent / 100) * avgEggWeightGrams;
  }

  /// معامل تحويل علف البيض (Feed Conversion for Eggs)
  /// FCR (بيض) = كجم علف ÷ كجم بيض منتج
  static double calcEggFCR(double feedKg, double eggsKg) {
    if (eggsKg <= 0) return 0;
    return feedKg / eggsKg;
  }

  /// وزن البيضة المتوسط (جرام)
  static double calcAvgEggWeight(double totalEggWeightGrams, int eggCount) {
    if (eggCount <= 0) return 0;
    return totalEggWeightGrams / eggCount;
  }

  /// تصنيف البيض حسب الوزن (معايير الاتحاد الأوروبي)
  static String classifyEggByWeight(double weightGrams) {
    if (weightGrams >= 73)     return 'XL — كبير جداً (73جم+)';
    if (weightGrams >= 63)     return 'L — كبير (63-73جم)';
    if (weightGrams >= 53)     return 'M — متوسط (53-63جم)';
    if (weightGrams >= 45)     return 'S — صغير (45-53جم)';
    return 'غير مصنف (أقل من 45جم)';
  }

  /// تقييم نسبة الإنتاج HDEP
  static String getHDEPRating(double hdepPercent) {
    if (hdepPercent >= 90) return 'ممتاز 🌟 (ذروة الإنتاج)';
    if (hdepPercent >= 85) return 'جيد جداً ✅';
    if (hdepPercent >= 75) return 'جيد 👍';
    if (hdepPercent >= 65) return 'متوسط ⚠️';
    return 'ضعيف ❌ (راجع التغذية والإضاءة)';
  }

  /// تقييم FCR البيض
  static String getEggFCRRating(double fcr) {
    if (fcr <= 0) return 'لم يحسب';
    if (fcr < 2.0) return 'ممتاز 🌟';
    if (fcr < 2.2) return 'جيد ✅';
    if (fcr < 2.5) return 'مقبول ⚠️';
    return 'ضعيف ❌';
  }

  /// برنامج الإضاءة للبياض
  static const List<Map<String, dynamic>> layerLightingSchedule = [
    {'phase': 'نمو: 0-6 أسابيع',    'hours': 18, 'lux': '10-20', 'note': 'نشاط مع راحة'},
    {'phase': 'نمو: 7-17 أسبوع',    'hours': 10, 'lux': '5-10',  'note': 'منع النضج المبكر'},
    {'phase': 'تحفيز: أسبوع 17-18', 'hours': 12, 'lux': '15-20', 'note': 'بداية التحفيز'},
    {'phase': 'إنتاج: أسبوع 18+',   'hours': 16, 'lux': '20-30', 'note': 'ثبّت ولا تنقص أبداً'},
  ];
}
