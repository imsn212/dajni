// economics_calculator.dart
// معادلات الاقتصاديات والربحية في الدواجن

class EconomicsCalculator {
  /// تكلفة الكيلو لحم حي
  /// المعادلة: (تكلفة الكتاكيت + تكلفة العلف + باقي المصاريف) ÷ إجمالي الوزن الحي
  static double calcCostPerKgLiveWeight({
    required double chickCostTotal,
    required double feedCostTotal,
    required double otherCosts,
    required double totalLiveWeightKg,
  }) {
    if (totalLiveWeightKg <= 0) return 0;
    return (chickCostTotal + feedCostTotal + otherCosts) / totalLiveWeightKg;
  }

  /// تكلفة العلف الإجمالية
  static double calcFeedCost(double totalFeedKg, double feedPricePerKg) {
    return totalFeedKg * feedPricePerKg;
  }

  /// إجمالي الإيرادات
  static double calcTotalRevenue({
    required int birdsSold,
    required double avgWeightKg,
    required double pricePerKg,
    double otherRevenue = 0,
  }) {
    return (birdsSold * avgWeightKg * pricePerKg) + otherRevenue;
  }

  /// صافي الربح
  static double calcNetProfit(double totalRevenue, double totalCosts) {
    return totalRevenue - totalCosts;
  }

  /// هامش الربح الصافي (%)
  static double calcProfitMargin(double netProfit, double totalRevenue) {
    if (totalRevenue <= 0) return 0;
    return (netProfit / totalRevenue) * 100;
  }

  /// صافي الربح لكل طائر
  static double calcProfitPerBird(double netProfit, int birdsSold) {
    if (birdsSold <= 0) return 0;
    return netProfit / birdsSold;
  }

  /// العائد على الاستثمار ROI (%)
  static double calcROI(double netProfit, double totalCosts) {
    if (totalCosts <= 0) return 0;
    return (netProfit / totalCosts) * 100;
  }

  /// نقطة التعادل — الوزن المطلوب للتعادل (كجم/طائر)
  static double calcBreakevenWeight({
    required double totalCosts,
    required int birdCount,
    required double pricePerKg,
  }) {
    if (birdCount <= 0 || pricePerKg <= 0) return 0;
    final costPerBird = totalCosts / birdCount;
    return costPerBird / pricePerKg;
  }

  /// نقطة التعادل — سعر البيع المطلوب (جنيه/كجم)
  static double calcBreakevenPrice({
    required double totalCosts,
    required int birdCount,
    required double avgWeightKg,
  }) {
    if (birdCount <= 0 || avgWeightKg <= 0) return 0;
    return totalCosts / (birdCount * avgWeightKg);
  }

  /// تقييم هامش الربح
  static String getProfitMarginRating(double marginPercent) {
    if (marginPercent >= 20) return 'ممتاز 🌟';
    if (marginPercent >= 12) return 'جيد ✅';
    if (marginPercent >= 5)  return 'مقبول ⚠️';
    if (marginPercent >= 0)  return 'ضعيف — راجع تكاليفك ⚠️';
    return 'خسارة ❌';
  }

  /// تقييم ROI
  static String getROIRating(double roi) {
    if (roi >= 25) return 'ممتاز 🌟';
    if (roi >= 15) return 'جيد ✅';
    if (roi >= 8)  return 'مقبول ⚠️';
    if (roi >= 0)  return 'منخفض — راجع الكفاءة ⚠️';
    return 'خسارة ❌';
  }
}
