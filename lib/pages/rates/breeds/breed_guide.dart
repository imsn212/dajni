// lib/pages/rates/breeds/breed_guide.dart
// دليل أداء السلالات — بيانات قياسية من أدلة السلالات الرسمية (يوم 0 حتى يوم 42)
// الوزن بالجرام / التغذية اليومية بالجرام للطائر الواحد (خلط ذكور+إناث As-Hatched)

import 'dart:math' as math;

/// أنواع السلالات المتاحة (إضافة indianRiver في النهاية للحفاظ على توافق فهارس Isar)
enum BreedType { ross308, cobb500, hubbardClassic, arborAcres, avian48, indianRiver }

extension BreedTypeExt on BreedType {
  String get displayName {
    switch (this) {
      case BreedType.ross308:
        return 'روص 308';
      case BreedType.cobb500:
        return 'كب 500';
      case BreedType.hubbardClassic:
        return 'هابرد';
      case BreedType.arborAcres:
        return 'أربو إيكرز';
      case BreedType.avian48:
        return 'إيفيان 48';
      case BreedType.indianRiver:
        return 'إنديان ريفر (IR)';
    }
  }

  String get imagePath {
    switch (this) {
      case BreedType.ross308:
        return 'assets/poultry_management/images/ross.png';
      case BreedType.cobb500:
        return 'assets/poultry_management/images/cobb.png';
      case BreedType.hubbardClassic:
        return 'assets/poultry_management/images/hubbard.png';
      case BreedType.arborAcres:
        return 'assets/poultry_management/images/arboracres.png';
      case BreedType.avian48:
        return 'assets/poultry_management/images/evian.png';
      case BreedType.indianRiver:
        return 'assets/poultry_management/images/ir.png';
    }
  }

  String get emoji => switch (this) {
        BreedType.ross308 => '🔵',
        BreedType.cobb500 => '🟢',
        BreedType.hubbardClassic => '🟡',
        BreedType.arborAcres => '🟠',
        BreedType.avian48 => '🔴',
        BreedType.indianRiver => '🟣',
      };
}

/// سجل أداء يوم واحد
class DayRecord {
  final int day;
  final double bodyWeightG; // الوزن التراكمي (جرام)
  final double dailyFeedG; // التغذية اليومية (جرام / طائر)
  final double? cumulativeFeedG;
  final double? fcrTarget;

  const DayRecord(
    this.day,
    this.bodyWeightG,
    this.dailyFeedG, {
    this.cumulativeFeedG,
    this.fcrTarget,
  });
}

/// دليل أداء سلالة كاملة (يوم 0 حتى يوم 42)
class BreedGuide {
  final BreedType type;
  final List<DayRecord> _days; // 43 سجل (يوم 0 → 42)
  final Map<int, double> _tempPoints;
  final Map<int, double> _humidPoints;

  const BreedGuide._(
    this.type,
    this._days,
    this._tempPoints,
    this._humidPoints,
  );

  static double _interpolate(int day, Map<int, double> points) {
    if (points.isEmpty) return 0.0;
    final keys = points.keys.toList()..sort();
    if (day <= keys.first) return points[keys.first]!;
    if (day >= keys.last) return points[keys.last]!;

    final lowerDay = keys.lastWhere((k) => k <= day);
    final upperDay = keys.firstWhere((k) => k >= day);

    if (lowerDay == upperDay) return points[lowerDay]!;

    final lowerVal = points[lowerDay]!;
    final upperVal = points[upperDay]!;

    return lowerVal + ((day - lowerDay) / (upperDay - lowerDay)) * (upperVal - lowerVal);
  }

  static List<DayRecord> _buildDaysFromAnchors({
    required Map<int, double> weightAnchors,
    required Map<int, double> dailyFeedAnchors,
    required Map<int, double> cumFeedAnchors,
  }) {
    return List<DayRecord>.generate(43, (day) {
      final w = _interpolate(day, weightAnchors);
      final df = day == 0 ? 0.0 : _interpolate(day, dailyFeedAnchors);
      final cf = day == 0 ? 0.0 : _interpolate(day, cumFeedAnchors);
      final fcr = (day > 0 && w > 0) ? cf / w : 0.0;
      return DayRecord(day, w, df, cumulativeFeedG: cf, fcrTarget: fcr);
    });
  }

  /// درجة الحرارة المطلوبة (°C) عند عمر معين (0–42)
  double temperatureAt(int day) => _interpolate(day.clamp(0, 42), _tempPoints);

  /// الرطوبة النسبية المطلوبة (%) عند عمر معين (0–42)
  double humidityAt(int day) => _interpolate(day.clamp(0, 42), _humidPoints);

  /// الوزن القياسي بالجرام في يوم معين (0–42)
  double bodyWeightAt(int day) => _days[day.clamp(0, 42)].bodyWeightG;

  /// التغذية اليومية القياسية (جرام/طائر) في يوم معين (0–42)
  double dailyFeedAt(int day) => _days[day.clamp(0, 42)].dailyFeedG;

  /// التغذية التراكمية حتى يوم معين (جرام/طائر)
  double cumulativeFeedAt(int day) {
    final d = day.clamp(0, 42);
    return _days[d].cumulativeFeedG ?? 0.0;
  }

  /// معامل التحويل الغذائي المستهدف (FCR)
  double fcrTarget(int day) {
    final d = day.clamp(0, 42);
    if (d == 0) return 0.0;
    final w = bodyWeightAt(d);
    if (w <= 0) return 0.0;
    return cumulativeFeedAt(d) / w;
  }

  double targetTempC(int day) => temperatureAt(day);
  double targetRhPct(int day) => humidityAt(day);

  /// التهوية الدنيا شتاءً (م³/ساعة/طائر) حسب جدول العمر (§5.2)
  double winterMinVentCmhPerBird(int day) {
    const anchors = <int, double>{
      0: 0.08,
      3: 0.14,
      7: 0.26,
      14: 0.55,
      21: 0.88,
      28: 1.30,
      35: 1.65,
      42: 2.05,
    };
    return _interpolate(day.clamp(0, 42), anchors);
  }

  /// التهوية القصوى صيفاً (م³/ساعة/طائر) حسب جدول العمر (§5.2)
  double summerMaxVentCmhPerBird(int day) {
    const anchors = <int, double>{
      0: 0.25,
      3: 0.45,
      7: 1.00,
      14: 2.60,
      21: 5.20,
      28: 8.20,
      35: 11.00,
      42: 13.50,
    };
    return _interpolate(day.clamp(0, 42), anchors);
  }

  /// سرعة الهواء المثالية (م/ث) عند مستوى الطائر (§5.2)
  double idealAirSpeedMs(int day) {
    const anchors = <int, double>{
      0: 0.10,
      7: 0.15,
      14: 0.35,
      21: 1.00,
      28: 2.00,
      35: 2.54,
      42: 3.00,
    };
    return _interpolate(day.clamp(0, 42), anchors);
  }

  /// استهلاك الماء القياسي (مل/طائر/يوم) مع زيادة 6% لكل +1°C فوق 21°C
  double waterMlPerBird(int day, {double ambientTempC = 21.0}) {
    const anchors = <int, double>{
      0: 25.0,
      3: 40.0,
      7: 75.0,
      14: 145.0,
      21: 230.0,
      28: 320.0,
      35: 410.0,
      42: 490.0,
    };
    final base = _interpolate(day.clamp(0, 42), anchors);
    final heatFactor = 1.0 + 0.06 * math.max(0.0, ambientTempC - 21.0);
    return base * heatFactor;
  }

  /// مرحلة العلف المقترحة حسب العمر
  String feedPhaseAt(int day) {
    if (day <= 10) return 'بادي 23% بروتين';
    if (day <= 24) return 'نامي 21% بروتين';
    return 'ناهي 19% بروتين';
  }

  /// الحصول على الدليل حسب نوع السلالة
  static BreedGuide of(BreedType t) => switch (t) {
        BreedType.ross308 => _ross308,
        BreedType.cobb500 => _cobb500,
        BreedType.hubbardClassic => _hubbard,
        BreedType.arborAcres => _arbor,
        BreedType.avian48 => _avian48,
        BreedType.indianRiver => _indianRiver,
      };

  static const List<BreedType> allBreeds = BreedType.values;

  static const Map<int, double> _baseHumidPoints = {
    0: 65.0,
    7: 62.0,
    14: 60.0,
    21: 57.0,
    28: 55.0,
    35: 55.0,
    42: 52.0,
  };

  // Ross 308 AP (Aviagen 2022)
  static final _ross308 = BreedGuide._(
    BreedType.ross308,
    _buildDaysFromAnchors(
      weightAnchors: const {0: 44, 7: 214, 14: 540, 21: 1033, 28: 1657, 35: 2360, 42: 3086},
      dailyFeedAnchors: const {0: 0, 1: 12, 7: 35, 14: 68, 21: 107, 28: 148, 35: 184, 42: 212},
      cumFeedAnchors: const {0: 0, 7: 165, 14: 537, 21: 1167, 28: 2083, 35: 3268, 42: 4674},
    ),
    const {0: 33.0, 3: 32.0, 7: 30.0, 14: 27.0, 21: 24.0, 28: 20.5, 35: 19.5, 42: 18.5},
    _baseHumidPoints,
  );

  // Cobb 500 (Cobb 2022)
  static final _cobb500 = BreedGuide._(
    BreedType.cobb500,
    _buildDaysFromAnchors(
      weightAnchors: const {0: 42, 7: 202, 14: 570, 21: 1116, 28: 1783, 35: 2521, 42: 3278},
      dailyFeedAnchors: const {0: 0, 1: 12, 7: 34, 14: 80, 21: 125, 28: 165, 35: 194, 42: 220},
      cumFeedAnchors: const {0: 0, 7: 180, 14: 588, 21: 1320, 28: 2359, 35: 3635, 42: 5100},
    ),
    const {0: 33.5, 3: 32.5, 7: 30.5, 14: 27.5, 21: 24.5, 28: 21.5, 35: 19.5, 42: 18.5},
    _baseHumidPoints,
  );

  // Arbor Acres Plus (Aviagen 2022)
  static final _arbor = BreedGuide._(
    BreedType.arborAcres,
    _buildDaysFromAnchors(
      weightAnchors: const {0: 44, 7: 209, 14: 527, 21: 1006, 28: 1611, 35: 2287, 42: 2981},
      dailyFeedAnchors: const {0: 0, 1: 13, 7: 35, 14: 67, 21: 106, 28: 146, 35: 181, 42: 206},
      cumFeedAnchors: const {0: 0, 7: 168, 14: 538, 21: 1163, 28: 2069, 35: 3237, 42: 4612},
    ),
    const {0: 33.5, 3: 32.5, 7: 30.5, 14: 27.0, 21: 24.0, 28: 21.0, 35: 19.5, 42: 18.5},
    _baseHumidPoints,
  );

  // Indian River / IR (Aviagen 2022)
  static final _indianRiver = BreedGuide._(
    BreedType.indianRiver,
    _buildDaysFromAnchors(
      weightAnchors: const {0: 44, 7: 211, 14: 531, 21: 1010, 28: 1616, 35: 2295, 42: 2995},
      dailyFeedAnchors: const {0: 0, 1: 12, 7: 35, 14: 67, 21: 106, 28: 147, 35: 183, 42: 211},
      cumFeedAnchors: const {0: 0, 7: 167, 14: 532, 21: 1153, 28: 2060, 35: 3238, 42: 4636},
    ),
    const {0: 33.0, 3: 32.0, 7: 30.0, 14: 27.0, 21: 24.0, 28: 20.5, 35: 19.5, 42: 18.5},
    _baseHumidPoints,
  );

  // Hubbard Classic / Efficiency Plus
  static final _hubbard = BreedGuide._(
    BreedType.hubbardClassic,
    _buildDaysFromAnchors(
      weightAnchors: const {0: 43, 7: 195, 14: 505, 21: 980, 28: 1595, 35: 2320, 42: 3010},
      dailyFeedAnchors: const {0: 0, 1: 12, 7: 32, 14: 66, 21: 112, 28: 155, 35: 192, 42: 214},
      cumFeedAnchors: const {0: 0, 7: 160, 14: 515, 21: 1140, 28: 2050, 35: 3280, 42: 4690},
    ),
    const {0: 33.0, 3: 32.0, 7: 30.0, 14: 27.0, 21: 24.0, 28: 21.0, 35: 19.5, 42: 18.5},
    _baseHumidPoints,
  );

  // Avian 48
  static final _avian48 = BreedGuide._(
    BreedType.avian48,
    _buildDaysFromAnchors(
      weightAnchors: const {0: 42, 7: 185, 14: 480, 21: 945, 28: 1535, 35: 2245, 42: 2920},
      dailyFeedAnchors: const {0: 0, 1: 12, 7: 30, 14: 63, 21: 109, 28: 150, 35: 186, 42: 208},
      cumFeedAnchors: const {0: 0, 7: 152, 14: 490, 21: 1105, 28: 1980, 35: 3180, 42: 4560},
    ),
    const {0: 33.0, 3: 32.0, 7: 30.0, 14: 27.0, 21: 24.0, 28: 21.0, 35: 19.5, 42: 18.5},
    _baseHumidPoints,
  );
}
