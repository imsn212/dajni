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
    );
  }
}
