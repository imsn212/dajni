/// حالة المؤشر (للمقارنة بين الفعلي والمثالي)
enum MetricStatus { excellent, good, warning, danger }

/// نتيجة مقارنة مؤشر يومي
class DayMetricComparison {
  final String metricName; // اسم المؤشر
  final double idealValue; // القيمة المثالية
  final double actualValue; // القيمة الفعلية
  final double tolerance; // نسبة/قيمة التسامح
  final MetricStatus status; // الحالة
  final String message; // رسالة للمستخدم

  DayMetricComparison({
    required this.metricName,
    required this.idealValue,
    required this.actualValue,
    required this.tolerance,
    required this.status,
    required this.message,
  });

  /// لون الحالة
  int get statusColor {
    switch (status) {
      case MetricStatus.excellent:
        return 0xFF27AE60; // أخضر غامق
      case MetricStatus.good:
        return 0xFF2ECC71; // أخضر
      case MetricStatus.warning:
        return 0xFFF39C12; // برتقالي/أصفر
      case MetricStatus.danger:
        return 0xFFE74C3C; // أحمر
    }
  }

  /// أيقونة الحالة
  String get statusIcon {
    switch (status) {
      case MetricStatus.excellent:
        return '✅';
      case MetricStatus.good:
        return '✓';
      case MetricStatus.warning:
        return '⚠️';
      case MetricStatus.danger:
        return '❌';
    }
  }
}

/// موديل يمثل معلومات التهوية المفصلة
class VentilationInfo {
  final String type; // نوع التهوية (دنيا، انتقالية، نفقية)
  final double airPerBirdM3Hr; // كمية الهواء لكل طائر (م³/ساعة)
  final String details; // تفاصيل التهوية
  final String tips; // نصائح

  VentilationInfo({
    required this.type,
    required this.airPerBirdM3Hr,
    required this.details,
    required this.tips,
  });

  /// تحويل من JSON إلى VentilationInfo
  factory VentilationInfo.fromJson(dynamic json) {
    // دعم الشكل القديم (نص فقط) والشكل الجديد (كائن)
    if (json is String) {
      return VentilationInfo(
        type: json,
        airPerBirdM3Hr: 0.0,
        details: '',
        tips: '',
      );
    }
    final map = json as Map<String, dynamic>;
    return VentilationInfo(
      type: map['type'] ?? '',
      airPerBirdM3Hr: (map['air_per_bird_m3_hr'] as num?)?.toDouble() ?? 0.0,
      details: map['details'] ?? '',
      tips: map['tips'] ?? '',
    );
  }
}

/// موديل يمثل دواء مقترح
class MedicationRecommendation {
  final String name; // اسم الدواء
  final String type; // نوع الدواء (فيتامين، مضاد حيوي، إلخ)
  final String purpose; // الغرض من الاستخدام

  MedicationRecommendation({
    required this.name,
    required this.type,
    required this.purpose,
  });

  /// تحويل من JSON إلى MedicationRecommendation
  factory MedicationRecommendation.fromJson(Map<String, dynamic> json) {
    return MedicationRecommendation(
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      purpose: json['purpose'] ?? '',
    );
  }
}

/// موديل يمثل بيانات الرعاية ليوم واحد
class DayCare {
  final int day; // رقم اليوم
  final double feedAmountPerBird; // كمية العلف لكل طائر (جم)
  final String feedType; // نوع العلف
  final double waterAmountPerBird; // كمية المياه لكل طائر (مل)
  final double temperatureCelsius; // درجة الحرارة (مئوية)
  final double humidityPercentage; // نسبة الرطوبة (%)
  final VentilationInfo ventilation; // معلومات التهوية المفصلة
  final double lightingHours; // عدد ساعات الإضاءة
  final double stockingDensityPerM2; // الكثافة (طيور/م2)
  final String vaccinations; // التحصينات
  final String expectedDiseases; // الأمراض المتوقعة
  final List<MedicationRecommendation>
  recommendedMedications; // الأدوية المقترحة
  final int idealBodyWeightGrams; // الوزن المثالي (جم)
  final String notes; // ملاحظات إضافية

  // === الحقول الجديدة (التسامح والتحذيرات) ===
  final double feedTolerancePercentage; // نسبة التسامح في العلف (%)
  final double waterTolerancePercentage; // نسبة التسامح في المياه (%)
  final double weightTolerancePercentage; // نسبة التسامح في الوزن (%)
  final double temperatureToleranceCelsius; // فرق الحرارة المسموح (°C)
  final double humidityTolerancePercentage; // نسبة التسامح في الرطوبة (%)
  final String criticalWarnings; // تحذيرات حرجة لليوم

  DayCare({
    required this.day,
    required this.feedAmountPerBird,
    required this.feedType,
    required this.waterAmountPerBird,
    required this.temperatureCelsius,
    required this.humidityPercentage,
    required this.ventilation,
    required this.lightingHours,
    required this.stockingDensityPerM2,
    required this.vaccinations,
    required this.expectedDiseases,
    required this.recommendedMedications,
    required this.idealBodyWeightGrams,
    required this.notes,
    this.feedTolerancePercentage = 10.0,
    this.waterTolerancePercentage = 15.0,
    this.weightTolerancePercentage = 10.0,
    this.temperatureToleranceCelsius = 1.5,
    this.humidityTolerancePercentage = 10.0,
    this.criticalWarnings = '',
  });

  /// تحويل من JSON إلى DayCare Object
  factory DayCare.fromJson(Map<String, dynamic> json) {
    // تحويل الأدوية: دعم الشكل القديم (نص) والجديد (قائمة)
    List<MedicationRecommendation> medications = [];
    final medsRaw = json['recommended_medications'];
    if (medsRaw is String) {
      // الشكل القديم: نص واحد
      if (medsRaw.isNotEmpty) {
        medications = [
          MedicationRecommendation(name: medsRaw, type: '', purpose: ''),
        ];
      }
    } else if (medsRaw is List) {
      // الشكل الجديد: قائمة كائنات
      medications = medsRaw
          .map(
            (m) => MedicationRecommendation.fromJson(m as Map<String, dynamic>),
          )
          .toList();
    }

    return DayCare(
      day: json['day'] as int,
      feedAmountPerBird: (json['feed_amount_per_bird'] as num).toDouble(),
      feedType: json['feed_type'] as String,
      waterAmountPerBird: (json['water_amount_per_bird'] as num).toDouble(),
      temperatureCelsius: (json['temperature_celsius'] as num).toDouble(),
      humidityPercentage: (json['humidity_percentage'] as num).toDouble(),
      ventilation: VentilationInfo.fromJson(json['ventilation']),
      lightingHours: (json['lighting_hours'] as num).toDouble(),
      stockingDensityPerM2: (json['stocking_density_per_m2'] as num).toDouble(),
      vaccinations: json['vaccinations'] as String,
      expectedDiseases: json['expected_diseases'] as String,
      recommendedMedications: medications,
      idealBodyWeightGrams: json['ideal_body_weight_grams'] as int,
      notes: json['notes'] as String,
      // الحقول الجديدة مع قيم افتراضية للملفات القديمة
      feedTolerancePercentage:
          (json['feed_tolerance_percentage'] as num?)?.toDouble() ?? 10.0,
      waterTolerancePercentage:
          (json['water_tolerance_percentage'] as num?)?.toDouble() ?? 15.0,
      weightTolerancePercentage:
          (json['weight_tolerance_percentage'] as num?)?.toDouble() ?? 10.0,
      temperatureToleranceCelsius:
          (json['temperature_tolerance_celsius'] as num?)?.toDouble() ?? 1.5,
      humidityTolerancePercentage:
          (json['humidity_tolerance_percentage'] as num?)?.toDouble() ?? 10.0,
      criticalWarnings: json['critical_warnings'] as String? ?? '',
    );
  }

  // =================== تقييم المؤشرات ===================

  /// تقييم حالة العلف الفعلي مقابل المثالي
  /// [actualFeedKg]: كمية العلف الفعلية بالكيلو
  /// [birdsCount]: عدد الطيور الحالي
  DayMetricComparison evaluateFeed(double actualFeedKg, int birdsCount) {
    final idealTotalKg = (feedAmountPerBird * birdsCount) / 1000.0;
    final deviation = actualFeedKg - idealTotalKg;
    final deviationPercent =
        idealTotalKg > 0 ? (deviation / idealTotalKg) * 100 : 0;
    final absPercent = deviationPercent.abs();

    MetricStatus status;
    String message;

    if (absPercent <= 5) {
      status = MetricStatus.excellent;
      message = 'ممتاز! كمية العلف ضمن المعدل المثالي ✅';
    } else if (absPercent <= feedTolerancePercentage) {
      status = MetricStatus.good;
      message = 'جيد، كمية العلف مقبولة ضمن نطاق التسامح ✓';
    } else if (absPercent <= feedTolerancePercentage + 5) {
      status = MetricStatus.warning;
      message =
          'تحذير: العلف ${deviation > 0 ? 'أكثر' : 'أقل'} من المطلوب بنسبة ${absPercent.toStringAsFixed(1)}% ⚠️';
    } else {
      status = MetricStatus.danger;
      message =
          'خطأ: انحراف كبير في كمية العلف! راجع التغذية فوراً ❌';
    }

    return DayMetricComparison(
      metricName: 'العلف',
      idealValue: idealTotalKg,
      actualValue: actualFeedKg,
      tolerance: feedTolerancePercentage,
      status: status,
      message: message,
    );
  }

  /// تقييم حالة المياه الفعلية مقابل المثالية
  /// [actualWaterLiters]: كمية المياه الفعلية باللتر
  /// [birdsCount]: عدد الطيور الحالي
  DayMetricComparison evaluateWater(double actualWaterLiters, int birdsCount) {
    final idealTotalLiters =
        (waterAmountPerBird * birdsCount) / 1000.0;
    final deviation = actualWaterLiters - idealTotalLiters;
    final deviationPercent =
        idealTotalLiters > 0 ? (deviation / idealTotalLiters) * 100 : 0;
    final absPercent = deviationPercent.abs();

    MetricStatus status;
    String message;

    if (absPercent <= 7) {
      status = MetricStatus.excellent;
      message = 'ممتاز! استهلاك المياه طبيعي ✅';
    } else if (absPercent <= waterTolerancePercentage) {
      status = MetricStatus.good;
      message = 'جيد، استهلاك المياه مقبول ✓';
    } else if (absPercent <= waterTolerancePercentage + 5) {
      status = MetricStatus.warning;
      message =
          'تحذير: استهلاك المياه ${deviation > 0 ? 'مرتفع' : 'منخفض'} بنسبة ${absPercent.toStringAsFixed(1)}% ⚠️';
    } else {
      status = MetricStatus.danger;
      message =
          'خطأ: مشكلة في استهلاك المياه! تحقق من نظافة الماء والسقايات ❌';
    }

    return DayMetricComparison(
      metricName: 'المياه',
      idealValue: idealTotalLiters,
      actualValue: actualWaterLiters,
      tolerance: waterTolerancePercentage,
      status: status,
      message: message,
    );
  }

  /// تقييم الوزن الفعلي مقابل المثالي
  /// [actualWeightGrams]: الوزن الفعلي للطائر الواحد بالجرام
  DayMetricComparison evaluateWeight(double actualWeightGrams) {
    final idealWeight = idealBodyWeightGrams.toDouble();
    final deviation = actualWeightGrams - idealWeight;
    final deviationPercent =
        idealWeight > 0 ? (deviation / idealWeight) * 100 : 0;
    final absPercent = deviationPercent.abs();

    MetricStatus status;
    String message;

    if (absPercent <= 5) {
      status = MetricStatus.excellent;
      message = 'ممتاز! الوزن ضمن المعدل المثالي ✅';
    } else if (absPercent <= weightTolerancePercentage) {
      status = MetricStatus.good;
      message = 'جيد، الوزن مقبول ضمن نطاق التسامح ✓';
    } else if (absPercent <= weightTolerancePercentage + 5) {
      status = MetricStatus.warning;
      message =
          'تحذير: الوزن ${deviation > 0 ? 'أعلى' : 'أقل'} من المثالي بنسبة ${absPercent.toStringAsFixed(1)}% ⚠️';
    } else {
      status = MetricStatus.danger;
      message = deviation > 0
          ? 'خطأ: زيادة كبيرة في الوزن! قد يؤثر على جودة اللحم ❌'
          : 'خطأ: نقص حاد في الوزن! راجع التغذية والصحة ❌';
    }

    return DayMetricComparison(
      metricName: 'الوزن',
      idealValue: idealWeight,
      actualValue: actualWeightGrams,
      tolerance: weightTolerancePercentage,
      status: status,
      message: message,
    );
  }

  /// تقييم درجة الحرارة الفعلية
  /// [actualTemp]: درجة الحرارة الفعلية
  DayMetricComparison evaluateTemperature(double actualTemp) {
    final deviation = actualTemp - temperatureCelsius;
    final absDeviation = deviation.abs();

    MetricStatus status;
    String message;

    if (absDeviation <= 0.5) {
      status = MetricStatus.excellent;
      message = 'ممتاز! درجة الحرارة مثالية ✅';
    } else if (absDeviation <= temperatureToleranceCelsius) {
      status = MetricStatus.good;
      message = 'جيد، درجة الحرارة مقبولة ✓';
    } else if (absDeviation <= temperatureToleranceCelsius + 1.0) {
      status = MetricStatus.warning;
      message =
          'تحذير: الحرارة ${deviation > 0 ? 'أعلى' : 'أقل'} من المثالية بـ ${absDeviation.toStringAsFixed(1)}°C ⚠️';
    } else {
      status = MetricStatus.danger;
      message = deviation > 0
          ? 'خطأ: حرارة مرتفعة جداً! زد التهوية فوراً ❌'
          : 'خطأ: حرارة منخفضة جداً! قد يسبب تجمع الكتاكيت ❌';
    }

    return DayMetricComparison(
      metricName: 'الحرارة',
      idealValue: temperatureCelsius,
      actualValue: actualTemp,
      tolerance: temperatureToleranceCelsius,
      status: status,
      message: message,
    );
  }

  /// تقييم نسبة الرطوبة الفعلية
  /// [actualHumidity]: نسبة الرطوبة الفعلية
  DayMetricComparison evaluateHumidity(double actualHumidity) {
    final deviation = actualHumidity - humidityPercentage;
    final deviationPercent =
        humidityPercentage > 0 ? (deviation / humidityPercentage) * 100 : 0;
    final absPercent = deviationPercent.abs();

    MetricStatus status;
    String message;

    if (absPercent <= 5) {
      status = MetricStatus.excellent;
      message = 'ممتاز! نسبة الرطوبة مثالية ✅';
    } else if (absPercent <= humidityTolerancePercentage) {
      status = MetricStatus.good;
      message = 'جيد، نسبة الرطوبة مقبولة ✓';
    } else if (absPercent <= humidityTolerancePercentage + 5) {
      status = MetricStatus.warning;
      message =
          'تحذير: الرطوبة ${deviation > 0 ? 'أعلى' : 'أقل'} من المثالية ⚠️';
    } else {
      status = MetricStatus.danger;
      message = deviation > 0
          ? 'خطأ: رطوبة مرتفعة! قد تسبب أمراض تنفسية ❌'
          : 'خطأ: رطوبة منخفضة! قد يسبب جفاف ❌';
    }

    return DayMetricComparison(
      metricName: 'الرطوبة',
      idealValue: humidityPercentage,
      actualValue: actualHumidity,
      tolerance: humidityTolerancePercentage,
      status: status,
      message: message,
    );
  }

  /// تقييم نسبة النفوق
  /// [mortalityCount]: عدد النافق
  /// [birdsCount]: عدد الطيور الأصلي
  DayMetricComparison evaluateMortality(int mortalityCount, int birdsCount) {
    final mortalityPercent = birdsCount > 0
        ? (mortalityCount / birdsCount) * 100
        : 0.0;

    MetricStatus status;
    String message;

    if (mortalityPercent <= 0.1) {
      status = MetricStatus.excellent;
      message = 'ممتاز! نسبة النفوق ضمن الحد الطبيعي ✅';
    } else if (mortalityPercent <= 0.3) {
      status = MetricStatus.good;
      message = 'جيد، نسبة النفوق مقبولة ✓';
    } else if (mortalityPercent <= 0.5) {
      status = MetricStatus.warning;
      message =
          'تحذير: نسبة النفوق مرتفعة (${mortalityPercent.toStringAsFixed(2)}%) ⚠️';
    } else {
      status = MetricStatus.danger;
      message =
          'خطأ: نسبة نفوق خطيرة (${mortalityPercent.toStringAsFixed(2)}%)! استشر الطبيب البيطري فوراً ❌';
    }

    return DayMetricComparison(
      metricName: 'النفوق',
      idealValue: 0.0,
      actualValue: mortalityPercent,
      tolerance: 0.3,
      status: status,
      message: message,
    );
  }
}
