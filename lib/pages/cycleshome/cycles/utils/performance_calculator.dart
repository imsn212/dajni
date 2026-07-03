class PerformanceCalculator {
  /// Calculate Livability Percentage (نسبة الحياة)
  /// [initialBirds]: Total number of birds at start
  /// [mortality]: Total mortality count
  static double calculateLivability({
    required int initialBirds,
    required int mortality,
  }) {
    if (initialBirds <= 0) return 0.0;
    int remaining = initialBirds - mortality;
    return (remaining / initialBirds) * 100;
  }

  /// Calculate Average Weight (متوسط الوزن)
  /// If not provided explicitly, calculated as: Total Weight / Remaining Birds
  static double calculateAverageWeight({
    required double
    totalWeight, // in kg or grams, usually we need output in kg for EPEF
    required int remainingBirds,
  }) {
    if (remainingBirds <= 0) return 0.0;
    return totalWeight / remainingBirds;
  }

  /// Calculate Feed Conversion Ratio (معامل التحويل)
  /// [totalFeed]: Total feed consumed (in kg)
  /// [totalLiveWeight]: Total living weight (in kg)
  static double calculateFCR({
    required double totalFeed,
    required double totalLiveWeight,
  }) {
    if (totalLiveWeight <= 0) return 0.0;
    return totalFeed / totalLiveWeight;
  }

  /// Calculate European Production Efficiency Factor (EPEF)
  /// Formula: (Livability % * Body Weight (kg) * 100) / (Age * FCR)
  /// Note: The constant 100 is sometimes applied differently, but typically:
  /// EPEF = (Livability % * Body Weight (kg)) / (Age * FCR) * 100
  static double calculateEPEF({
    required double livabilityPercent, // e.g. 95.5
    required double avgWeightKg, // e.g. 2.0
    required double ageDays, // e.g. 35
    required double fcr, // e.g. 1.5
  }) {
    if (ageDays <= 0 || fcr <= 0) return 0.0;
    return ((livabilityPercent * avgWeightKg) / (ageDays * fcr)) * 100;
  }
}
