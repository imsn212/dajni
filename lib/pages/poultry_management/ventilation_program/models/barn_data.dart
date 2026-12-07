// barn_data.dart
// ═══════════════════════════════════════════════════════════════════════
// نموذج بيانات العنبر — Isar Collection
// يحتوي على كل معلومات البنية التحتية اللازمة لنظام التهوية الذكي
// مُصمم ليكون جاهزاً للربط مع أنظمة التحكم (IoT / PLC)
// ═══════════════════════════════════════════════════════════════════════

import 'package:isar/isar.dart';

part 'barn_data.g.dart';

/// نوع العنبر (مغلق أو مفتوح)
enum BarnType {
  /// عنبر مغلق (Closed / Tunnel House)
  closed,
  /// عنبر مفتوح (Open / Curtain-Sided)
  open,
}

/// نوع التربية (أرضي أو بطاريات)
enum FarmingType {
  /// تربية أرضي (Floor / Litter)
  floor,
  /// تربية بطاريات (Battery / Cage)
  battery,
}

/// موقع خلايا التبريد
enum CoolingPadPlacement {
  /// كلا الجانبين (الوضع الافتراضي - موزعة يمين ويسار)
  bothSides,
  /// الواجهة الأمامية فقط (في وجه الشفاطات)
  front,
  /// الجانب الأيمن فقط
  rightSide,
  /// الجانب الأيسر فقط
  leftSide,
}

/// توزيع الشبابيك على جدران العنبر
enum WindowDistribution {
  /// متساوي على الجنبين
  equal,
  /// الجنب الأيمن فقط
  rightOnly,
  /// الجنب الشمال فقط
  leftOnly,
}

/// نسبة العزل للعنابر (Insulation Level)
enum InsulationLevel {
  /// ممتاز
  excellent,
  /// متوسط
  average,
  /// ضعيف
  weak,
}

/// مادة السقف (Roof Material) — القيمة الأولى legacy للتوافق مع السجلات القديمة
enum RoofMaterial {
  legacy,
  metalNoInsulation,
  metalWithFoil,
  asbestosCement,
  sandwich5cm,
  sandwich10cm,
  metalFiberglass10cm,
  puSpray5cm,
  concreteSlab,
  woodReedStraw,
}

/// مادة الجدران (Wall Material) — القيمة الأولى legacy للتوافق مع السجلات القديمة
enum WallMaterial {
  legacy,
  brick12,
  brick25,
  brickFoam5cm,
  concreteBlock20,
  sandwich5cm,
  sandwich10cm,
  metalSheet,
  plasticCurtain,
}

/// موقع الشفاطات (Fan Placement)
enum FanPlacement {
  endWall,
  sideWalls,
  endAndSide,
}

/// نوع الهيتر (Heater Type)
enum HeaterType {
  directGas,
  indirect,
  electric,
}


// ════════════════════════════════════════════════════════════════════
// نموذج بيانات العنبر الواحد — Isar Collection
// ════════════════════════════════════════════════════════════════════
@collection
class BarnData {
  /// المعرف الفريد (يتم إنشاؤه تلقائياً)
  Id id = Isar.autoIncrement;

  /// اسم العنبر (مثل: عنبر 1، عنبر أ، إلخ)
  late String name;

  /// نوع العنبر (مغلق/مفتوح) — يُخزن كـ index
  @enumerated
  late BarnType barnType;

  /// نوع التربية (أرضي/بطاريات) — يُخزن كـ index
  @enumerated
  FarmingType farmingType = FarmingType.floor;

  /// درجة عزل العنبر — ممتاز / متوسط / ضعيف
  @enumerated
  InsulationLevel insulationLevel = InsulationLevel.average;

  /// مادة السقف
  @enumerated
  RoofMaterial roofMaterial = RoofMaterial.legacy;

  /// مادة الجدران
  @enumerated
  WallMaterial wallMaterial = WallMaterial.legacy;

  /// موقع الشفاطات
  @enumerated
  FanPlacement fanPlacement = FanPlacement.endWall;

  /// نوع الهيتر
  @enumerated
  HeaterType heaterType = HeaterType.directGas;

  /// ارتفاع جلسة الشباك عن الأرض (متر) — قابل لأن يكون null للتوافق مع السجلات القديمة
  double? windowSillHeight;


  // ════════════════════════════════════════════════════════════════════
  // 1. أبعاد العنبر
  // ════════════════════════════════════════════════════════════════════

  /// طول العنبر (متر)
  double barnLength = 0;

  /// عرض العنبر (متر)
  double barnWidth = 0;

  /// ارتفاع العنبر (متر)
  double barnHeight = 0;

  // ════════════════════════════════════════════════════════════════════
  // 2. الشفاطات (Exhaust Fans) — المحرك الأساسي للتهوية
  // ════════════════════════════════════════════════════════════════════

  /// عدد الشفاطات
  int exhaustFanCount = 0;

  /// قدرة الشفاط الواحد (م³/ساعة) — تُستخدم فقط إذا كانت كل الشفاطات متشابهة
  double exhaustFanCapacity = 0;

  /// كفاءة الشفاط (نسبة مئوية — 0-100)
  double exhaustFanEfficiency = 100;

  /// هل الشفاطات بقدرات مختلفة؟
  bool hasVariableExhaustCapacity = false;

  /// قدرات الشفاطات المختلفة — مفصولة بـ '|'
  /// مثال: "35000|35000|42000|42000" (كل شفاط وقدرته بالم³/ساعة)
  String exhaustCapacities = '';

  // ════════════════════════════════════════════════════════════════════
  // 3. مراوح التقليب (Circulation Fans)
  // ════════════════════════════════════════════════════════════════════

  /// عدد مراوح التقليب
  int circulationFanCount = 0;

  /// قدرة مروحة التقليب الواحدة (م³/ساعة)
  double circulationFanCapacity = 0;

  /// مواقع مراوح التقليب — مفصولة بـ '|'
  /// مثال: "15م|45م|75م"
  String circulationFanPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 4. الهيترات (Heaters) — مع مواقعها التفصيلية
  // ════════════════════════════════════════════════════════════════════

  /// عدد الهيترات في العنبر
  int heaterCount = 0;

  /// قدرة الهيتر الواحد (BTU/ساعة)
  double heaterCapacityBTU = 0;

  /// مواقع الهيترات — مفصولة بـ '|'
  /// مثال: "10م من الباب|60م من الباب|110م من الباب"
  /// كل عنصر يمثل موقع هيتر واحد بالترتيب
  String heaterPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 5. الشبابيك / الفتحات (Windows / Inlets)
  // ════════════════════════════════════════════════════════════════════

  /// عدد الشبابيك/الفتحات
  int windowCount = 0;

  /// عرض الشباك/الفتحة الواحدة (متر)
  double windowWidth = 0;

  /// ارتفاع الشباك/الفتحة الواحدة (متر)
  double windowHeight = 0;

  /// توزيع الشبابيك على الجدران
  @enumerated
  WindowDistribution windowDistribution = WindowDistribution.equal;

  // ════════════════════════════════════════════════════════════════════
  // 6. خلايا التبريد (Cooling Pads)
  // ════════════════════════════════════════════════════════════════════

  /// هل يوجد خلايا تبريد؟
  bool hasCoolingPad = false;

  /// طول خلايا التبريد الإجمالي (متر)
  double coolingPadLength = 0;

  /// ارتفاع خلايا التبريد (متر)
  double coolingPadHeight = 0;

  /// سُمك خلايا التبريد (سم) — 10 أو 15 عادةً
  double coolingPadThickness = 15;

  /// توزيع وموقع خلايا التبريد
  @enumerated
  CoolingPadPlacement coolingPadPlacement = CoolingPadPlacement.bothSides;

  // ════════════════════════════════════════════════════════════════════
  // 7. حساسات الحرارة (Temperature Sensors)
  //    كل حساس له: مُفعّل؟ + العدد + قائمة مواقع (نص حر)
  //    المواقع تُخزن مفصولة بـ '|' لتوافق Isar
  // ════════════════════════════════════════════════════════════════════

  bool hasTempSensor = false;
  int tempSensorCount = 0;
  /// "20م من الباب|80م من الباب" — موقع كل حساس حرارة بالترتيب
  String tempSensorPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 8. حساسات الرطوبة (Humidity Sensors)
  // ════════════════════════════════════════════════════════════════════

  bool hasHumiditySensor = false;
  int humiditySensorCount = 0;
  /// "50م من الباب" — موقع كل حساس رطوبة
  String humiditySensorPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 9. حساسات CO₂ والأمونيا (اختياري)
  // ════════════════════════════════════════════════════════════════════

  bool hasCO2Sensor = false;
  int co2SensorCount = 0;
  String co2SensorPositions = '';

  bool hasAmmoniaSensor = false;
  int ammoniaSensorCount = 0;
  String ammoniaSensorPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 9b. حساسات ضغط الهواء (Static Pressure Sensors)
  //     يقيس فرق الضغط بين داخل وخارج العنبر — مهم لتحكم الفتحات
  // ════════════════════════════════════════════════════════════════════

  bool hasPressureSensor = false;
  int pressureSensorCount = 0;
  String pressureSensorPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 9c. حساسات سرعة الهواء (Air Speed / Anemometer Sensors)
  //     يقيس سرعة تدفق الهواء الفعلية داخل العنبر (م/ث)
  // ════════════════════════════════════════════════════════════════════

  bool hasAirSpeedSensor = false;
  int airSpeedSensorCount = 0;
  String airSpeedSensorPositions = '';

  // ════════════════════════════════════════════════════════════════════
  // 10. بيانات إضافية
  // ════════════════════════════════════════════════════════════════════

  /// ملاحظات إضافية على العنبر
  String? notes;

  /// تاريخ إنشاء السجل
  DateTime createdAt = DateTime.now();

  /// تاريخ آخر تحديث
  DateTime updatedAt = DateTime.now();

  // ════════════════════════════════════════════════════════════════════
  // حسابات مشتقة (Computed Properties) — @ignore لا تُحفظ في قاعدة البيانات
  // ════════════════════════════════════════════════════════════════════

  /// مساحة أرضية العنبر (م²)
  @ignore
  double get floorArea => barnLength * barnWidth;

  /// ارتفاع جلسة الشباك الفعلي (افتراضي 1.2 م)
  @ignore
  double get sillHeight => windowSillHeight ?? 1.2;

  /// حجم العنبر (م³)
  @ignore
  double get volume => barnLength * barnWidth * barnHeight;

  /// مساحة المقطع العرضي (م²) — عرض × ارتفاع
  @ignore
  double get crossSectionArea => barnWidth * barnHeight;

  /// إجمالي مساحة الفتحات (م²)
  @ignore
  double get totalWindowArea => windowCount * windowWidth * windowHeight;

  /// إجمالي قدرة الشفاطات الفعلية (م³/ساعة) مع الكفاءة
  /// يدعم القدرات المختلفة لكل شفاط
  @ignore
  double get totalExhaustCapacity {
    if (hasVariableExhaustCapacity && exhaustCapacities.isNotEmpty) {
      final caps = exhaustCapacitiesList;
      return caps.fold(0.0, (sum, c) => sum + c) * (exhaustFanEfficiency / 100.0);
    }
    return exhaustFanCount * exhaustFanCapacity * (exhaustFanEfficiency / 100.0);
  }

  /// متوسط قدرة الشفاط الواحد (م³/ساعة) — مفيد للحسابات الموحدة
  @ignore
  double get avgExhaustCapacity {
    if (hasVariableExhaustCapacity && exhaustCapacities.isNotEmpty) {
      final caps = exhaustCapacitiesList;
      if (caps.isEmpty) return exhaustFanCapacity;
      return caps.fold(0.0, (sum, c) => sum + c) / caps.length;
    }
    return exhaustFanCapacity;
  }

  /// إجمالي قدرة التهوية الكلية (م³/ساعة) = الشفاطات فقط
  @ignore
  double get totalVentilationCapacity => totalExhaustCapacity;

  /// نسبة تعديل التهوية حسب نوع التربية
  /// الأرضي: 1.0 (الأساس)
  /// البطاريات: 1.15 (زيادة 15% لتعويض كثافة التربية ومقاومة الهواء للبطاريات)
  @ignore
  double get farmingTypeVentAdjustment =>
      farmingType == FarmingType.battery ? 1.15 : 1.0;

  /// إجمالي قدرة التدفئة (BTU/ساعة)
  @ignore
  double get totalHeatingCapacityBTU => heaterCount * heaterCapacityBTU;

  /// مساحة خلايا التبريد (م²)
  @ignore
  double get coolingPadArea =>
      hasCoolingPad ? coolingPadLength * coolingPadHeight : 0;

  // ── Parsed lists for sensors/heaters ──

  /// قائمة مواقع حساسات الحرارة
  @ignore
  List<String> get tempSensorPositionList {
    if (tempSensorPositions.isEmpty) return [];
    return tempSensorPositions.split('|').where((s) => s.isNotEmpty).toList();
  }

  /// قائمة مواقع حساسات الرطوبة
  @ignore
  List<String> get humiditySensorPositionList {
    if (humiditySensorPositions.isEmpty) return [];
    return humiditySensorPositions.split('|').where((s) => s.isNotEmpty).toList();
  }

  /// قائمة مواقع الهيترات
  @ignore
  List<String> get heaterPositionList {
    if (heaterPositions.isEmpty) return [];
    return heaterPositions.split('|').where((s) => s.isNotEmpty).toList();
  }

  /// قائمة مواقع مراوح التقليب
  @ignore
  List<String> get circulationFanPositionList {
    if (circulationFanPositions.isEmpty) return [];
    return circulationFanPositions.split('|').where((s) => s.isNotEmpty).toList();
  }

  /// قائمة قدرات الشفاطات المختلفة
  @ignore
  List<double> get exhaustCapacitiesList {
    if (exhaustCapacities.isEmpty) return [];
    return exhaustCapacities.split('|')
        .map((s) => double.tryParse(s.trim()) ?? 0)
        .where((v) => v > 0)
        .toList();
  }

  /// قائمة مواقع حساسات الضغط
  @ignore
  List<String> get pressureSensorPositionList {
    if (pressureSensorPositions.isEmpty) return [];
    return pressureSensorPositions.split('|').where((s) => s.isNotEmpty).toList();
  }

  /// قائمة مواقع حساسات سرعة الهواء
  @ignore
  List<String> get airSpeedSensorPositionList {
    if (airSpeedSensorPositions.isEmpty) return [];
    return airSpeedSensorPositions.split('|').where((s) => s.isNotEmpty).toList();
  }

  /// إجمالي عدد الحساسات
  @ignore
  int get totalSensorCount =>
      (hasTempSensor ? tempSensorCount : 0) +
      (hasHumiditySensor ? humiditySensorCount : 0) +
      (hasCO2Sensor ? co2SensorCount : 0) +
      (hasAmmoniaSensor ? ammoniaSensorCount : 0) +
      (hasPressureSensor ? pressureSensorCount : 0) +
      (hasAirSpeedSensor ? airSpeedSensorCount : 0);

  /// هل العنبر مجهز بنظام مراقبة؟
  @ignore
  bool get hasMonitoringSystem => totalSensorCount >= 2;

  /// موقع منطقة التحضير (Brooding Zone) — أول ثلث من العنبر
  @ignore
  double get broodingZoneLength => barnLength / 3.0;

  /// هل حساس الحرارة الأول داخل منطقة التحضير؟
  @ignore
  bool get firstSensorInBroodingZone {
    if (tempSensorPositionList.isEmpty) return false;
    final pos = tempSensorPositionList.first;
    // نحاول نستخرج الرقم من النص مثل "20م من الباب"
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(pos);
    if (match == null) return false;
    final meters = double.tryParse(match.group(1)!) ?? 0;
    return meters <= broodingZoneLength;
  }

  /// ملخص تجهيز العنبر (للعرض)
  @ignore
  String get equipmentSummary {
    final parts = <String>[];
    if (exhaustFanCount > 0) parts.add('$exhaustFanCount شفاط');
    if (circulationFanCount > 0) parts.add('$circulationFanCount مروحة');
    if (heaterCount > 0) parts.add('$heaterCount هيتر');
    if (hasCoolingPad) parts.add('خلايا تبريد');
    if (totalSensorCount > 0) parts.add('$totalSensorCount حساس');
    return parts.isEmpty ? 'غير مجهز' : parts.join(' • ');
  }

  // ════════════════════════════════════════════════════════════════════
  // Helper Methods
  // ════════════════════════════════════════════════════════════════════

  /// تعيين مواقع حساسات الحرارة من قائمة
  void setTempSensorPositions(List<String> positions) {
    tempSensorPositions = positions.join('|');
  }

  /// تعيين مواقع حساسات الرطوبة من قائمة
  void setHumiditySensorPositions(List<String> positions) {
    humiditySensorPositions = positions.join('|');
  }

  /// تعيين مواقع الهيترات من قائمة
  void setHeaterPositions(List<String> positions) {
    heaterPositions = positions.join('|');
  }

  /// تعيين مواقع مراوح التقليب من قائمة
  void setCirculationFanPositions(List<String> positions) {
    circulationFanPositions = positions.join('|');
  }

  /// تعيين قدرات الشفاطات المختلفة من قائمة
  void setExhaustCapacities(List<double> capacities) {
    exhaustCapacities = capacities.map((c) => c.toStringAsFixed(0)).join('|');
  }

  /// تعيين مواقع حساسات الضغط من قائمة
  void setPressureSensorPositions(List<String> positions) {
    pressureSensorPositions = positions.join('|');
  }

  /// تعيين مواقع حساسات سرعة الهواء من قائمة
  void setAirSpeedSensorPositions(List<String> positions) {
    airSpeedSensorPositions = positions.join('|');
  }

  // ════════════════════════════════════════════════════════════════════
  // Constructors
  // ════════════════════════════════════════════════════════════════════

  BarnData();

  BarnData.create({
    required this.name,
    required this.barnType,
    this.farmingType = FarmingType.floor,
    this.insulationLevel = InsulationLevel.average,
    this.roofMaterial = RoofMaterial.legacy,
    this.wallMaterial = WallMaterial.legacy,
    this.fanPlacement = FanPlacement.endWall,
    this.heaterType = HeaterType.directGas,
    this.windowSillHeight,
    this.barnLength = 0,
    this.barnWidth = 0,
    this.barnHeight = 0,
    this.exhaustFanCount = 0,
    this.exhaustFanCapacity = 0,
    this.exhaustFanEfficiency = 100,
    this.hasVariableExhaustCapacity = false,
    this.exhaustCapacities = '',
    this.circulationFanCount = 0,
    this.circulationFanCapacity = 0,
    this.heaterCount = 0,
    this.heaterCapacityBTU = 0,
    this.heaterPositions = '',
    this.windowCount = 0,
    this.windowWidth = 0,
    this.windowHeight = 0,
    this.hasCoolingPad = false,
    this.coolingPadLength = 0,
    this.coolingPadHeight = 0,
    this.coolingPadThickness = 15,
    this.hasTempSensor = false,
    this.tempSensorCount = 0,
    this.tempSensorPositions = '',
    this.hasHumiditySensor = false,
    this.humiditySensorCount = 0,
    this.humiditySensorPositions = '',
    this.hasCO2Sensor = false,
    this.co2SensorCount = 0,
    this.co2SensorPositions = '',
    this.hasAmmoniaSensor = false,
    this.ammoniaSensorCount = 0,
    this.ammoniaSensorPositions = '',
    this.hasPressureSensor = false,
    this.pressureSensorCount = 0,
    this.pressureSensorPositions = '',
    this.hasAirSpeedSensor = false,
    this.airSpeedSensorCount = 0,
    this.airSpeedSensorPositions = '',
    this.notes,
  });
}
