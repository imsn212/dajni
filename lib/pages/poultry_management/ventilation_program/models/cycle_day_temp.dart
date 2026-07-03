// cycle_day_temp.dart
// ═══════════════════════════════════════════════════════════════════════
// نموذج بيانات اليوم في دورة التهوية — V3
// يُسجل: الحرارة الخارجية (عظمى وصغرى) + الرطوبة +
//        قراءات الحساسات الفعلية + التهوية التي شغّلها المستخدم
// ═══════════════════════════════════════════════════════════════════════

import 'package:isar/isar.dart';

part 'cycle_day_temp.g.dart';

/// ═══════════════════════════════════════════════════════════════════════
/// بيانات يوم واحد كاملة في دورة التهوية
/// ═══════════════════════════════════════════════════════════════════════
@collection
class CycleDayTemp {
  /// المعرف الفريد
  Id id = Isar.autoIncrement;

  /// معرف الدورة المرتبطة (VentilationCycle.id)
  @Index()
  int cycleId = 0;

  /// رقم اليوم في الدورة (1-35+)
  int dayNumber = 0;

  // ════════════════════════════════════════════════════════════════════
  // بيانات الطقس الخارجي
  // ════════════════════════════════════════════════════════════════════

  /// درجة الحرارة الخارجية العظمى — نهاراً (°C)
  double maxOutsideTemp = 30;

  /// درجة الحرارة الخارجية الصغرى — ليلاً (°C)
  double minOutsideTemp = 20;

  /// رطوبة الهواء الخارجي (%)
  double humidity = 55;

  // ════════════════════════════════════════════════════════════════════
  // قراءات الحساسات الداخلية الفعلية
  // مخزنة كـ String مفصولة بـ '|' لتوافق Isar
  // ════════════════════════════════════════════════════════════════════

  /// قراءات حساسات الحرارة الداخلية — "28.5|27.2|29.1"
  /// كل قيمة تقابل حساساً بالترتيب من barn_data.tempSensorPositionList
  String actualTempReadings = '';

  /// قراءات حساسات الرطوبة الداخلية — "65|68"
  String actualHumidityReadings = '';

  // ════════════════════════════════════════════════════════════════════
  // التهوية الفعلية التي شغّلها المستخدم
  // ════════════════════════════════════════════════════════════════════

  /// عدد الشفاطات التي شغّلها المستخدم فعلاً (نهاراً)
  int actualExhaustsRunningDay = 0;

  /// نسبة تشغيل الشفاطات نهاراً (Timer %) — 0 إلى 100
  double actualDutyPercentDay = 100;

  /// عدد الشفاطات التي شغّلها المستخدم فعلاً (ليلاً)
  int actualExhaustsRunningNight = 0;

  /// نسبة تشغيل الشفاطات ليلاً (Timer %) — 0 إلى 100
  double actualDutyPercentNight = 100;

  /// ملاحظات المستخدم لهذا اليوم
  String? notes;

  /// متوسط وزن الطائر الفعلي (جرام) — يُدخله المستخدم يدوياً
  /// إذا كان null، يتم استخدام دليل السلالة تلقائياً
  double? averageWeightGrams;

  /// تاريخ ووقت الإدخال
  DateTime enteredAt = DateTime.now();

  // ════════════════════════════════════════════════════════════════════
  // Composite index للبحث السريع
  // ════════════════════════════════════════════════════════════════════

  @Index(composite: [CompositeIndex('dayNumber')])
  int get cycleDay => cycleId;

  // ════════════════════════════════════════════════════════════════════
  // Computed Getters
  // ════════════════════════════════════════════════════════════════════

  /// قائمة قراءات حساسات الحرارة الداخلية
  @ignore
  List<double> get actualTempReadingList {
    if (actualTempReadings.isEmpty) return [];
    return actualTempReadings
        .split('|')
        .where((s) => s.isNotEmpty)
        .map((s) => double.tryParse(s) ?? 0.0)
        .toList();
  }

  /// قائمة قراءات حساسات الرطوبة الداخلية
  @ignore
  List<double> get actualHumidityReadingList {
    if (actualHumidityReadings.isEmpty) return [];
    return actualHumidityReadings
        .split('|')
        .where((s) => s.isNotEmpty)
        .map((s) => double.tryParse(s) ?? 0.0)
        .toList();
  }

  /// متوسط قراءات حساسات الحرارة الداخلية
  @ignore
  double? get avgInsideTemp {
    final list = actualTempReadingList;
    if (list.isEmpty) return null;
    return list.reduce((a, b) => a + b) / list.length;
  }

  /// متوسط قراءات حساسات الرطوبة الداخلية
  @ignore
  double? get avgInsideHumidity {
    final list = actualHumidityReadingList;
    if (list.isEmpty) return null;
    return list.reduce((a, b) => a + b) / list.length;
  }

  /// هل هذا اليوم مكتمل البيانات؟ (تم إدخال الحرارة على الأقل)
  @ignore
  bool get hasWeatherData => maxOutsideTemp > 0 && enteredAt.year > 2000;

  /// هل تم إدخال قراءات الحساسات؟
  @ignore
  bool get hasSensorReadings => actualTempReadings.isNotEmpty;

  /// هل تم إدخال التهوية الفعلية؟
  @ignore
  bool get hasActualVentData => actualExhaustsRunningDay > 0;

  // ════════════════════════════════════════════════════════════════════
  // Helper Methods
  // ════════════════════════════════════════════════════════════════════

  /// تعيين قراءات حساسات الحرارة من قائمة
  void setTempReadings(List<double> readings) {
    actualTempReadings = readings.map((v) => v.toStringAsFixed(1)).join('|');
  }

  /// تعيين قراءات حساسات الرطوبة من قائمة
  void setHumidityReadings(List<double> readings) {
    actualHumidityReadings = readings.map((v) => v.toStringAsFixed(1)).join('|');
  }

  // ════════════════════════════════════════════════════════════════════
  // Constructors
  // ════════════════════════════════════════════════════════════════════

  CycleDayTemp();

  CycleDayTemp.create({
    required this.cycleId,
    required this.dayNumber,
    required this.maxOutsideTemp,
    this.minOutsideTemp = 20,
    this.humidity = 55,
    this.actualTempReadings = '',
    this.actualHumidityReadings = '',
    this.actualExhaustsRunningDay = 0,
    this.actualDutyPercentDay = 100,
    this.actualExhaustsRunningNight = 0,
    this.actualDutyPercentNight = 100,
    this.notes,
    this.averageWeightGrams,
  });
}
