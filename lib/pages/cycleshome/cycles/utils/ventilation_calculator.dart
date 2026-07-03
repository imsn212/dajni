class VentilationCalculator {
  // Constants
  static const double defaultFanCapacity = 35000; // m³/hour

  /// Calculate House Volume (m³)
  static double calculateVolume({
    required double length,
    required double width,
    required double height,
  }) {
    return length * width * height;
  }

  /// Calculate Floor Area (m²)
  static double calculateArea({required double length, required double width}) {
    return length * width;
  }

  /// Calculate Total Airflow (m³/hour)
  static double calculateTotalAirflow({
    required int fanCount,
    double fanCapacity = defaultFanCapacity,
  }) {
    return fanCount * fanCapacity;
  }

  /// Calculate Air Speed (m/s)
  static double calculateAirSpeed({
    required double totalAirflowHour, // m³/hour
    required double width,
    required double height,
  }) {
    // Airflow per second
    final airflowSec = totalAirflowHour / 3600;
    // Cross-sectional area
    final crossSection = width * height;

    if (crossSection == 0) return 0;
    return airflowSec / crossSection;
  }

  /// Calculate Air Changes Per Hour (ACH)
  static double calculateACH({
    required double totalAirflowHour,
    required double volume,
  }) {
    if (volume == 0) return 0;
    return totalAirflowHour / volume;
  }

  /// Calculate time to replace air once (minutes)
  static double calculateMinutesToReplaceAir({required double ach}) {
    if (ach == 0) return 0;
    return 60 / ach;
  }

  /// Calculate Effective Temperature based on wind chill
  static double calculateEffectiveTemp({
    required double internalTemp,
    required double airSpeed,
  }) {
    // Basic Rule of Thumb: Each 0.5 m/s reduces felt temp by ~2°C (approx 4°C per 1 m/s)
    // This is a simplified agricultural estimation
    return internalTemp - (airSpeed * 4);
  }

  /// Get Target Temperature and Humidity by Age (Ross 308 standards approx)
  static Map<String, double> getTargetsByAge(int ageInDays) {
    double targetTemp;
    double targetHumidity = 60.0; // Default humidity

    if (ageInDays <= 3) {
      targetTemp = 32.0;
      targetHumidity = 65.0;
    } else if (ageInDays <= 7) {
      targetTemp = 30.0;
      targetHumidity = 60.0;
    } else if (ageInDays <= 14) {
      targetTemp = 28.0;
      targetHumidity = 60.0;
    } else if (ageInDays <= 21) {
      targetTemp = 26.0;
      targetHumidity = 55.0;
    } else if (ageInDays <= 28) {
      targetTemp = 23.0;
      targetHumidity = 55.0;
    } else if (ageInDays <= 35) {
      targetTemp = 21.0;
      targetHumidity = 55.0;
    } else {
      targetTemp = 20.0;
      targetHumidity = 50.0;
    }

    return {'temp': targetTemp, 'humidity': targetHumidity};
  }

  /// حساب الوزن الإجمالي (Biomass) بالكجم
  /// [birdsCount] عدد الطيور
  /// [avgWeight] متوسط وزن الطائر (جرام)
  static double calculateBiomass({
    required int birdsCount,
    required double avgWeight,
  }) {
    return birdsCount * (avgWeight / 1000.0);
  }

  /// حساب كمية الهواء المطلوبة (Min Ventilation) بناءً على الوزن الإجمالي
  /// [biomass] الوزن الإجمالي بالكجم
  /// [factor] معامل التهوية (م3/س لكل كجم لحم). الافتراضي 0.7 (تقريبي للحد الأدنى)
  static double calculateRequiredAirflow({
    required double biomass,
    double factor = 0.7,
  }) {
    return biomass * factor;
  }

  /// حساب تدفق الهواء الفعلي مع التايمر
  /// [fixedFans] عدد المراوح الثابتة
  /// [timerFans] عدد مراوح التايمر
  /// [fanCapacity] قدرة المروحة (م3/س)
  /// [timerOnSeconds] زمن التشغيل
  /// [timerCycleSeconds] زمن الدورة
  static double calculateEffectiveAirflow({
    required int fixedFans,
    required int timerFans,
    required double fanCapacity,
    required int timerOnSeconds,
    required int timerCycleSeconds,
  }) {
    double fixedFlow = fixedFans * fanCapacity;

    double timerFlow = 0.0;
    if (timerCycleSeconds > 0 && timerFans > 0) {
      double ratio = timerOnSeconds / timerCycleSeconds;
      if (ratio > 1.0) ratio = 1.0;
      timerFlow = timerFans * fanCapacity * ratio;
    }

    return fixedFlow + timerFlow;
  }
}
