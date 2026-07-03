// disinfection_calculator.dart
// معادلات التطهير والتعقيم

class DisinfectionCalculator {
  static const List<Map<String, String>> commonDisinfectants = [
    {'name': 'فورمالين 37-40%', 'dilution': '1:100 للغسيل', 'note': 'للتبخير: 40مل/م³ + 20جم برمنجنات', 'contact': '30 دقيقة'},
    {'name': 'هيبوكلوريت (كلور 5-10%)', 'dilution': '1:50 (2% نهائي)', 'note': 'فعّال ضد الفيروسات والبكتيريا', 'contact': '20-30 دقيقة'},
    {'name': 'رباعي الأمونيوم QAC', 'dilution': '1:200', 'note': 'مناسب للأسطح المنظفة', 'contact': '15-20 دقيقة'},
    {'name': 'حامض البيروأسيتيك', 'dilution': '0.1-0.2% نهائي', 'note': 'آمن نسبياً — فعّال', 'contact': '10-15 دقيقة'},
    {'name': 'الجلوتارالديهيد', 'dilution': '2% نهائي', 'note': 'فعّال جداً — احذر التعامل', 'contact': '20-30 دقيقة'},
  ];

  /// كمية مياه الغسيل (لتر)
  /// 15-25 لتر/م² — المصدر: FAO Biosecurity Guidelines
  static double calcWashingWater(double areaM2, {double washingRate = 20.0}) {
    return areaM2 * washingRate;
  }

  /// كمية محلول التطهير (لتر)
  /// 0.3-0.5 لتر/م² للرش
  static double calcDisinfectionSolution(double areaM2, {double sprayRate = 0.4}) {
    return areaM2 * sprayRate;
  }

  /// كمية المطهر النقي (لتر)
  static double calcPureDisinfectant(double totalSolutionLiters, double concentrationPercent) {
    return (totalSolutionLiters * concentrationPercent) / 100;
  }

  /// كمية الماء لتحضير المحلول
  static double calcWaterForDisinfection(double totalSolution, double pureDisinfectant) {
    return totalSolution - pureDisinfectant;
  }

  /// كمية الكلور لخطوط المياه — معادلة C1×V1 = C2×V2
  /// [targetPpm] التركيز المطلوب: 50-100 ppm للتطهير، 3-5 للشرب اليومي
  /// [stockConcentrationPercent] تركيز المحلول المتاح (مثل 5%)
  static double calcChlorineForWaterLine({
    required double waterLineCapacityLiters,
    required double targetPpm,
    required double stockConcentrationPercent,
  }) {
    final stockPpm = stockConcentrationPercent * 10000;
    if (stockPpm <= 0) return 0;
    return (targetPpm * waterLineCapacityLiters * 1000) / stockPpm;
  }

  /// فترة الراحة الصحية الموصى بها (أيام)
  /// الحد الأدنى: 14 يوم — الموصى به: 21 يوم
  static int getRecommendedDowntime(bool hasEndemicDiseases) {
    return hasEndemicDiseases ? 28 : 21;
  }

  /// تفاصيل توزيع فترة الراحة
  static Map<String, int> getDowntimeBreakdown(bool hasEndemicDiseases) {
    if (hasEndemicDiseases) {
      return {'catch_removal': 1, 'cleaning': 4, 'drying': 3, 'disinfection': 3, 'sanitary_rest': 17};
    }
    return {'catch_removal': 1, 'cleaning': 3, 'drying': 2, 'disinfection': 2, 'sanitary_rest': 13};
  }

  /// فورمالين للغسيل العام (1:100)
  static double calcFormalinForWashing(double totalSolutionLiters) {
    return totalSolutionLiters / 100;
  }

  /// فورمالين وبرمنجنات للتبخير
  static Map<String, double> calcFumigationAmounts(double houseVolumeM3) {
    return {
      'formalinMl': houseVolumeM3 * 40,
      'permanganateGm': houseVolumeM3 * 20,
    };
  }

  /// هيبوكلوريت الصوديوم
  static double calcHypochloriteAmount(double totalSolutionLiters, {double concentrationPercent = 2.5}) {
    return (totalSolutionLiters * concentrationPercent) / 100;
  }

  /// رباعي الأمونيوم (1:200)
  static double calcQuaternaryAmmoniumAmount(double totalSolutionLiters) {
    return totalSolutionLiters / 200;
  }

  /// تقييم فترة الراحة
  static String getDowntimeRating(int downtimeDays) {
    if (downtimeDays >= 28) return 'ممتاز ✅';
    if (downtimeDays >= 21) return 'جيد 👍';
    if (downtimeDays >= 14) return 'مقبول ⚠️ (الحد الأدنى)';
    return 'غير كافٍ ❌';
  }
}
