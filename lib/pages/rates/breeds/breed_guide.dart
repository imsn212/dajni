// lib/pages/rates/breeds/breed_guide.dart
// دليل أداء السلالات — بيانات قياسية من أدلة السلالات الرسمية
// الوزن بالجرام / التغذية اليومية بالجرام للطائر الواحد (خلط ذكور+إناث)

/// أنواع السلالات المتاحة
enum BreedType { ross308, cobb500, hubbardClassic, arborAcres, avian48 }

extension BreedTypeExt on BreedType {
  String get displayName {
    switch (this) {
      case BreedType.ross308:    return 'روص';
      case BreedType.cobb500:    return 'كب';
      case BreedType.hubbardClassic:    return 'هابرد';
      case BreedType.arborAcres: return 'أربو';
      case BreedType.avian48:    return 'إيفيان';
    }
  }

  String get imagePath {
    switch (this) {
      case BreedType.ross308:    return 'assets/poultry_management/images/ross.png';
      case BreedType.cobb500:    return 'assets/poultry_management/images/cobb.png';
      case BreedType.hubbardClassic:    return 'assets/poultry_management/images/hubbard.png';
      case BreedType.arborAcres: return 'assets/poultry_management/images/arboracres.png';
      case BreedType.avian48:    return 'assets/poultry_management/images/evian.png';
    }
  }

  String get emoji => switch (this) {
    BreedType.ross308        => '🔵',
    BreedType.cobb500        => '🟢',
    BreedType.hubbardClassic => '🟡',
    BreedType.arborAcres     => '🟠',
    BreedType.avian48        => '🔴',
  };
}

/// سجل أداء يوم واحد
class DayRecord {
  final int day;
  final double bodyWeightG;   // الوزن التراكمي (جرام)
  final double dailyFeedG;    // التغذية اليومية (جرام / طائر)
  const DayRecord(this.day, this.bodyWeightG, this.dailyFeedG);
}

/// دليل أداء سلالة كاملة
class BreedGuide {
  final BreedType type;
  final List<DayRecord> _days; // 35 سجل (يوم 1 → 35)
  final Map<int, double> _tempPoints;
  final Map<int, double> _humidPoints;

  const BreedGuide._(this.type, this._days, this._tempPoints, this._humidPoints);

  double _interpolate(int day, Map<int, double> points) {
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

  /// درجة الحرارة المطلوبة بالدرجة المئوية
  double temperatureAt(int day) => _interpolate(day.clamp(1, 35), _tempPoints);

  /// الرطوبة النسبية المطلوبة
  double humidityAt(int day) => _interpolate(day.clamp(1, 35), _humidPoints);

  /// الوزن القياسي بالجرام في يوم معين (1–35)
  double bodyWeightAt(int day) => _days[(day - 1).clamp(0, 34)].bodyWeightG;

  /// التغذية اليومية القياسية (جرام/طائر) في يوم معين
  double dailyFeedAt(int day) => _days[(day - 1).clamp(0, 34)].dailyFeedG;

  /// التغذية التراكمية حتى يوم معين (جرام/طائر)
  double cumulativeFeedAt(int day) {
    double sum = 0;
    for (int d = 1; d <= day.clamp(1, 35); d++) {
      sum += dailyFeedAt(d);
    }
    return sum;
  }

  /// الحصول على الدليل حسب نوع السلالة
  static BreedGuide of(BreedType t) => switch (t) {
    BreedType.ross308        => _ross308,
    BreedType.cobb500        => _cobb500,
    BreedType.hubbardClassic => _hubbard,
    BreedType.arborAcres     => _arbor,
    BreedType.avian48        => _avian48,
  };

  static const List<BreedType> allBreeds = BreedType.values;

  // ══════════════════════════════════════════════════════════════════
  // بيانات Ross 308 — مصدر: Ross 308 Broiler Performance Objectives 2019
  // ══════════════════════════════════════════════════════════════════
  static final _ross308 = BreedGuide._(BreedType.ross308, const [
    DayRecord( 1,   42,  12), DayRecord( 2,   56,  14), DayRecord( 3,   74,  17),
    DayRecord( 4,   96,  20), DayRecord( 5,  123,  25), DayRecord( 6,  157,  29),
    DayRecord( 7,  204,  35), DayRecord( 8,  242,  39), DayRecord( 9,  284,  44),
    DayRecord(10,  330,  49), DayRecord(11,  379,  55), DayRecord(12,  432,  60),
    DayRecord(13,  488,  66), DayRecord(14,  535,  73), DayRecord(15,  610,  79),
    DayRecord(16,  676,  86), DayRecord(17,  746,  93), DayRecord(18,  818, 101),
    DayRecord(19,  893, 109), DayRecord(20,  970, 117), DayRecord(21, 1042, 126),
    DayRecord(22, 1133, 134), DayRecord(23, 1219, 142), DayRecord(24, 1308, 150),
    DayRecord(25, 1400, 158), DayRecord(26, 1494, 166), DayRecord(27, 1590, 172),
    DayRecord(28, 1709, 178), DayRecord(29, 1790, 185), DayRecord(30, 1891, 192),
    DayRecord(31, 1993, 199), DayRecord(32, 2097, 206), DayRecord(33, 2203, 211),
    DayRecord(34, 2309, 216), DayRecord(35, 2470, 221),
  ], {
    1: 33.0, 7: 30.0, 14: 27.0, 21: 24.0, 28: 21.0, 35: 19.0
  }, {
    1: 65.0, 7: 60.0, 14: 55.0, 21: 55.0, 35: 50.0
  });

  // ══════════════════════════════════════════════════════════════════
  // بيانات Cobb 500 — مصدر: Cobb 500 Commercial Performance 2019
  // ══════════════════════════════════════════════════════════════════
  static final _cobb500 = BreedGuide._(BreedType.cobb500, const [
    DayRecord( 1,   42,  12), DayRecord( 2,   56,  13), DayRecord( 3,   74,  16),
    DayRecord( 4,   96,  20), DayRecord( 5,  123,  24), DayRecord( 6,  157,  29),
    DayRecord( 7,  200,  34), DayRecord( 8,  238,  39), DayRecord( 9,  278,  44),
    DayRecord(10,  321,  48), DayRecord(11,  368,  53), DayRecord(12,  416,  59),
    DayRecord(13,  466,  64), DayRecord(14,  520,  70), DayRecord(15,  590,  77),
    DayRecord(16,  656,  84), DayRecord(17,  726,  91), DayRecord(18,  798,  98),
    DayRecord(19,  872, 105), DayRecord(20,  948, 112), DayRecord(21, 1005, 120),
    DayRecord(22, 1095, 128), DayRecord(23, 1180, 136), DayRecord(24, 1270, 144),
    DayRecord(25, 1365, 151), DayRecord(26, 1463, 158), DayRecord(27, 1565, 164),
    DayRecord(28, 1630, 170), DayRecord(29, 1720, 177), DayRecord(30, 1815, 183),
    DayRecord(31, 1913, 189), DayRecord(32, 2014, 195), DayRecord(33, 2117, 201),
    DayRecord(34, 2223, 207), DayRecord(35, 2370, 215),
  ], {
    1: 33.0, 7: 31.0, 14: 28.0, 21: 25.0, 28: 22.0, 35: 20.0
  }, {
    1: 65.0, 7: 65.0, 14: 60.0, 21: 55.0, 35: 55.0
  });

  // ══════════════════════════════════════════════════════════════════
  // بيانات Hubbard Classic — مصدر: Hubbard Classic Field Performance
  // ══════════════════════════════════════════════════════════════════
  static final _hubbard = BreedGuide._(BreedType.hubbardClassic, const [
    DayRecord( 1,   49,  12), DayRecord( 2,   70,  15), DayRecord( 3,   98,  19), DayRecord( 4,  128,  22), DayRecord( 5,  156,  26),
    DayRecord( 6,  177,  29), DayRecord( 7,  185,  30), DayRecord( 8,  201,  31), DayRecord( 9,  244,  36), DayRecord(10,  303,  43),
    DayRecord(11,  366,  51), DayRecord(12,  425,  58), DayRecord(13,  468,  63), DayRecord(14,  485,  65), DayRecord(15,  511,  67),
    DayRecord(16,  579,  74), DayRecord(17,  671,  84), DayRecord(18,  773,  95), DayRecord(19,  865, 105), DayRecord(20,  933, 112),
    DayRecord(21,  960, 115), DayRecord(22,  994, 117), DayRecord(23, 1082, 123), DayRecord(24, 1204, 132), DayRecord(25, 1335, 142),
    DayRecord(26, 1457, 151), DayRecord(27, 1545, 157), DayRecord(28, 1580, 160), DayRecord(29, 1622, 162), DayRecord(30, 1732, 168),
    DayRecord(31, 1883, 177), DayRecord(32, 2046, 187), DayRecord(33, 2197, 196), DayRecord(34, 2307, 202), DayRecord(35, 2350, 205),
  ], {
    1: 33.0, 7: 30.0, 14: 27.5, 21: 24.5, 28: 21.5, 35: 19.5
  }, {
    1: 60.0, 7: 60.0, 14: 55.0, 21: 55.0, 35: 50.0
  });

  // ══════════════════════════════════════════════════════════════════
  // بيانات Arbor Acres Plus — مصدر: Arbor Acres Field Performance
  // ══════════════════════════════════════════════════════════════════
  static final _arbor = BreedGuide._(BreedType.arborAcres, const [
    DayRecord( 1,   50,  13), DayRecord( 2,   72,  16), DayRecord( 3,  102,  20), DayRecord( 4,  134,  24), DayRecord( 5,  164,  28),
    DayRecord( 6,  186,  31), DayRecord( 7,  195,  33), DayRecord( 8,  211,  34), DayRecord( 9,  255,  39), DayRecord(10,  315,  46),
    DayRecord(11,  379,  54), DayRecord(12,  439,  61), DayRecord(13,  483,  66), DayRecord(14,  500,  68), DayRecord(15,  527,  70),
    DayRecord(16,  599,  78), DayRecord(17,  696,  88), DayRecord(18,  803,  99), DayRecord(19,  900, 109), DayRecord(20,  972, 117),
    DayRecord(21, 1000, 120), DayRecord(22, 1035, 122), DayRecord(23, 1126, 128), DayRecord(24, 1251, 137), DayRecord(25, 1388, 147),
    DayRecord(26, 1513, 156), DayRecord(27, 1604, 162), DayRecord(28, 1640, 165), DayRecord(29, 1683, 167), DayRecord(30, 1794, 173),
    DayRecord(31, 1946, 182), DayRecord(32, 2113, 192), DayRecord(33, 2265, 201), DayRecord(34, 2376, 207), DayRecord(35, 2420, 210),
  ], {
    1: 33.5, 7: 31.0, 14: 28.0, 21: 25.0, 28: 22.0, 35: 19.0
  }, {
    1: 65.0, 7: 60.0, 14: 60.0, 21: 55.0, 35: 50.0
  });

  // ══════════════════════════════════════════════════════════════════
  // بيانات Avian 48 — مصدر: Avian Farms Field Performance
  // ══════════════════════════════════════════════════════════════════
  static final _avian48 = BreedGuide._(BreedType.avian48, const [
    DayRecord( 1,   49,  12), DayRecord( 2,   69,  15), DayRecord( 3,   96,  18), DayRecord( 4,  125,  22), DayRecord( 5,  152,  25),
    DayRecord( 6,  172,  28), DayRecord( 7,  180,  29), DayRecord( 8,  196,  30), DayRecord( 9,  237,  35), DayRecord(10,  294,  41),
    DayRecord(11,  355,  49), DayRecord(12,  412,  55), DayRecord(13,  453,  60), DayRecord(14,  470,  62), DayRecord(15,  495,  64),
    DayRecord(16,  561,  71), DayRecord(17,  651,  81), DayRecord(18,  748,  92), DayRecord(19,  838, 102), DayRecord(20,  904, 109),
    DayRecord(21,  930, 112), DayRecord(22,  962, 114), DayRecord(23, 1046, 120), DayRecord(24, 1162, 128), DayRecord(25, 1287, 138),
    DayRecord(26, 1403, 146), DayRecord(27, 1487, 152), DayRecord(28, 1520, 155), DayRecord(29, 1562, 157), DayRecord(30, 1670, 162),
    DayRecord(31, 1819, 170), DayRecord(32, 1980, 179), DayRecord(33, 2129, 187), DayRecord(34, 2237, 192), DayRecord(35, 2280, 195),
  ], {
    1: 32.5, 7: 30.5, 14: 27.5, 21: 24.5, 28: 21.5, 35: 18.5
  }, {
    1: 60.0, 7: 60.0, 14: 55.0, 21: 50.0, 35: 50.0
  });
}
