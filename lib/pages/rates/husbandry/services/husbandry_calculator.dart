// husbandry_calculator.dart
// معادلات الرعاية والتغذية — مصدر: Aviagen Ross 308 / Cobb 500 / معايير صناعة الدواجن

import 'package:dajn/pages/rates/breeds/breed_guide.dart';

class HusbandryCalculator {
  // ─── نسب الماء/العلف حسب درجة الحرارة ────────────────────────────
  // المصدر: Poultry Hub Australia / MSU Extension
  // القاعدة: تزيد نسبة الماء 6-7% لكل درجة فوق 21°C
  static const Map<String, double> waterToFeedRatios = {
    'cold':     1.6,  // < 10°C
    'cool':     1.8,  // 10–20°C
    'moderate': 2.0,  // 21°C (المرجع)
    'warm':     2.5,  // 25–30°C
    'hot':      3.0,  // 30–35°C
    'very_hot': 4.5,  // > 35°C
  };

  // ─── استهلاك المياه اليومي حسب العمر (لتر / 1000 طائر) ───────────
  // المصدر: Aviagen Broiler Management Guide 2023
  static const Map<int, double> waterPerThousandByWeek = {
    1: 30,   // أسبوع 1: 20-40 لتر / ألف طائر
    2: 60,   // أسبوع 2: 45-75 لتر
    3: 90,   // أسبوع 3: 70-110 لتر
    4: 120,  // أسبوع 4: 100-140 لتر
    5: 150,  // أسبوع 5: 130-175 لتر
    6: 180,  // أسبوع 6+: 160-200+ لتر
  };

  // ─── جدول درجات الحرارة المثالية (°C) حسب العمر ─────────────────
  // المصدر: Cobb 500 Broiler Management Guide
  static const Map<String, List<double>> temperatureByAge = {
    '0-3':   [33.0, 35.0],
    '4-7':   [32.0, 33.0],
    '8-14':  [29.0, 31.0],
    '15-21': [26.0, 28.0],
    '22-28': [22.0, 24.0],
    '29-35': [19.0, 21.0],
    '36+':   [18.0, 20.0],
  };

  // ─── جدول الرطوبة المثالية (%) حسب العمر ─────────────────────────
  static const Map<String, List<double>> humidityByAge = {
    '0-7':  [60.0, 70.0],
    '8-21': [55.0, 65.0],
    '22+':  [50.0, 60.0],
  };

  // ─── جدول الإضاءة الموصى بها — تسمين (Broiler) ───────────────────
  // المصدر: Aviagen Ross Management Supplement 2023
  static const List<Map<String, dynamic>> broilerLightingSchedule = [
    {'period': 'يوم 1-7',   'hours': 23, 'lux': '30-50', 'note': 'تشجيع الأكل والشرب'},
    {'period': 'يوم 8-14',  'hours': 18, 'lux': '5-10',  'note': 'تقليل تدريجي'},
    {'period': 'يوم 15-21', 'hours': 18, 'lux': '5-10',  'note': 'استقرار'},
    {'period': 'يوم 22-28', 'hours': 17, 'lux': '5-10',  'note': 'مرحلة نمو'},
    {'period': 'يوم 29+',   'hours': 17, 'lux': '5-10',  'note': 'التشطيب'},
  ];



  // ══════════════════════════════════════════════
  // دوال الحساب
  // ══════════════════════════════════════════════

  /// استهلاك العلف اليومي للتسمين (جرام/طائر)
  static double calcBroilerFeedByAge(int ageInDays, {BreedType breed = BreedType.ross308}) {
    final guide = BreedGuide.of(breed);
    if (ageInDays <= 0) return guide.dailyFeedAt(1);
    if (ageInDays > 35) return guide.dailyFeedAt(35) + ((ageInDays - 35) * 6);
    return guide.dailyFeedAt(ageInDays);
  }

  /// حساب معامل الحرارة (Factor) للمياه
  static double getTemperatureFactor(double temperature) {
    if (temperature < 20) return 1.6;
    if (temperature <= 25) return 1.7; // 20-25
    if (temperature <= 30) return 1.9; // 25-30 (متوسط 1.8-2.0)
    return 2.25; // >30 (متوسط 2.0-2.5)
  }

  /// الحساب الديناميكي لاستهلاك المياه (لتر)
  /// Water = (Number of Birds × Feed per bird(age in kg)) × Factor
  static double calcDynamicWater(int birdCount, int ageInDays, double temperature, {BreedType breed = BreedType.ross308}) {
    final feedPerBirdKg = calcBroilerFeedByAge(ageInDays, breed: breed) / 1000.0;
    final totalFeedKg = birdCount * feedPerBirdKg;
    final factor = getTemperatureFactor(temperature);
    return totalFeedKg * factor;
  }

  /// استهلاك المياه اليومي حسب العمر (طريقة قديمة - للاحتياط)
  /// يعتمد على وزن الطائر ومستوى الإنتاج
  /// المصدر: Hy-Line Layer Management Guide
  static double calcLayerFeedDaily({
    double bodyWeightKg = 1.8,
    double productionPercent = 85,
  }) {
    // المعادلة: (0.06 × وزن^0.75) + (2 × إنتاج%)
    // تبسيط: 100-125 جرام يومياً حسب الوزن والإنتاج
    final maintenance = 60 * (bodyWeightKg * 0.75);  // احتياجات الصيانة
    final production = 2.0 * productionPercent;       // احتياجات الإنتاج
    return (maintenance + production).clamp(100.0, 130.0);
  }

  /// ماء التحصين بالشرب
  /// المصدر: Merial/Boehringer Ingelheim Vaccination Guide
  static double calcVaccinationWater(int birdCount, int ageInDays) {
    // أقل من 7 أيام: 5 مل/طائر
    // 7-21 يوم: 10 مل/طائر
    // أكبر من 21 يوم: 15 مل/طائر
    double mlPerBird;
    if (ageInDays < 7) {
      mlPerBird = 5.0;
    } else if (ageInDays <= 21) {
      mlPerBird = 10.0;
    } else {
      mlPerBird = 15.0;
    }
    return (birdCount * mlPerBird) / 1000;
  }

  /// ماء التحصين بالرش (Spray)
  /// المصدر: معايير تحصين الدواجن
  static double calcSprayVaccination(int birdCount, {bool isInitial = true}) {
    // التحصين الأولي (كتاكيت): 250 مل / ألف طائر
    // إعادة التحصين: 500-1000 مل / ألف طائر
    final mlPer1000 = isInitial ? 250.0 : 750.0;
    return (birdCount / 1000) * mlPer1000;
  }

  /// ماء التحصين بالتقطير (Eye Drop)
  /// المصدر: 30 مل / 1000 جرعة (قطرة واحدة = جرعة)
  static double calcEyeDropVaccination(int birdCount) {
    return (birdCount / 1000) * 30;
  }

  /// درجة الحرارة المثالية (°C) — متوسط النطاق
  static double getIdealTemperature(BreedType breed, int ageInDays) {
    return BreedGuide.of(breed).temperatureAt(ageInDays);
  }

  /// نطاق درجة الحرارة المثالية [دنيا، عليا]
  static List<double> getTemperatureRange(BreedType breed, int ageInDays) {
    final temp = getIdealTemperature(breed, ageInDays);
    return [temp - 1.0, temp + 1.0];
  }

  /// الرطوبة المثالية (%) — متوسط النطاق
  static double getIdealHumidity(BreedType breed, int ageInDays) {
    return BreedGuide.of(breed).humidityAt(ageInDays);
  }

  /// نطاق الرطوبة المثالية [دنيا، عليا]
  static List<double> getHumidityRange(BreedType breed, int ageInDays) {
    final hum = getIdealHumidity(breed, ageInDays);
    return [hum - 5.0, hum + 5.0];
  }
}
