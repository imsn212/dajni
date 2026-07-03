import 'package:isar/isar.dart';
import 'cycle_day.dart';
import 'cycle.dart';

part 'daily_house_stats.g.dart';

/// إحصائيات يومية لكل عنبر (استهلاك علف، وفيات، وزن، حرارة، إلخ)
@collection
class DailyHouseStats {
  Id id = Isar.autoIncrement;

  DailyHouseStats({
    this.id = Isar.autoIncrement,
    required this.houseNumber,
    required this.date,
    this.mortality = 0,
    this.mortalityType,
    this.feedIntake = 0.0,
    this.averageWeight,
    this.temp, // درجة الحرارة (بديل للحرارة الصغرى والعظمى حسب طلب المستخدم)
    this.minTemp,
    this.maxTemp,
    this.waterConsumption,
    this.humidity,
    this.fansCount,
    this.timerFansCount,
    this.fanCapacity,
    this.timerOnSeconds,
    this.timerCycleSeconds,
    this.pressure,
    this.notes,
    this.weightDetails,
    this.medications,
    this.morningMortality,
    this.eveningMortality,
    this.feedStarter,
    this.feedGrower,
    this.feedFinisher,
    this.feedSource,
  });

  /// رقم العنبر
  late int houseNumber;

  /// تاريخ التسجيل (للتسهيل)
  late DateTime date;

  /// عدد الوفيات في هذا اليوم لهذا العنبر
  int mortality = 0;

  /// نوع النافق: "morning" (صباحي) أو "evening" (مسائي)
  String? mortalityType;

  /// كمية العلف المستهلكة (كجم)
  double feedIntake = 0.0;

  /// الأدوية المضافة لهذا العنبر
  String? medications;

  /// متوسط الوزن (جرام)
  double? averageWeight;

  /// درجة الحرارة (درجة مئوية)
  double? temp;

  /// درجة الحرارة الصغرى
  double? minTemp;

  /// درجة الحرارة العظمى
  double? maxTemp;

  /// استهلاك المياه (لتر)
  double? waterConsumption;

  /// تفاصيل الأوزان (عدد الوزنات، الفراخ في كل وزنة، الأوزان الفردية) - مخزن كـ JSON
  String? weightDetails;

  /// ملاحظات على العنبر في هذا اليوم
  String? notes;

  /// الرطوبة (%)
  double? humidity;

  /// عدد المراوح الشغالة
  int? fansCount;

  /// عدد مراوح التايمر
  int? timerFansCount;

  /// قدرة المروحة (م3/ساعة)
  double? fanCapacity;

  /// زمن التشغيل (ثانية)
  int? timerOnSeconds;

  /// زمن الدورة (ثانية)
  int? timerCycleSeconds;

  /// الضغط (Pascal)
  double? pressure;

  /// العلاقة مع يوم الدورة
  final cycleDay = IsarLink<CycleDay>();

  // ❌ تم حذف العلاقة المباشرة مع الدورة لتجنب Stack Overflow
  // ✅ للوصول للدورة استخدم: cycleDay.value?.cycle.value

  // Removed duplicate DailyHouseStats() constructor

  /// نافق صباحي
  int? morningMortality;

  /// نافق مسائي
  int? eveningMortality;

  /// علف بادي (كجم)
  double? feedStarter;

  /// علف نامي (كجم)
  double? feedGrower;

  /// علف ناهي (كجم)
  double? feedFinisher;

  /// مصدر العلف (الشركة/المورد)
  String? feedSource;

  /// إنشاء نسخة مع تحديث الحقول
  DailyHouseStats copyWith({
    Id? id,
    int? houseNumber,
    int? mortality,
    String? mortalityType,
    int? morningMortality,
    int? eveningMortality,
    double? feedIntake,
    double? feedStarter,
    double? feedGrower,
    double? feedFinisher,
    String? feedSource,
    double? averageWeight,
    double? minTemp,
    double? maxTemp,
    double? waterConsumption,
    double? humidity,
    int? fansCount,
    int? timerFansCount,
    double? fanCapacity,
    int? timerOnSeconds,
    int? timerCycleSeconds,
    double? pressure,
    String? notes,
    String? medications,
    String? weightDetails,
  }) {
    return DailyHouseStats(
      id: id ?? this.id,
      houseNumber: houseNumber ?? this.houseNumber,
      date: date,
      mortality: mortality ?? this.mortality,
      mortalityType: mortalityType ?? this.mortalityType,
      morningMortality: morningMortality ?? this.morningMortality,
      eveningMortality: eveningMortality ?? this.eveningMortality,
      feedIntake: feedIntake ?? this.feedIntake,
      feedStarter: feedStarter ?? this.feedStarter,
      feedGrower: feedGrower ?? this.feedGrower,
      feedFinisher: feedFinisher ?? this.feedFinisher,
      feedSource: feedSource ?? this.feedSource,
      averageWeight: averageWeight ?? this.averageWeight,
      minTemp: minTemp ?? this.minTemp,
      maxTemp: maxTemp ?? this.maxTemp,
      waterConsumption: waterConsumption ?? this.waterConsumption,
      humidity: humidity ?? this.humidity,
      fansCount: fansCount ?? this.fansCount,
      timerFansCount: timerFansCount ?? this.timerFansCount,
      fanCapacity: fanCapacity ?? this.fanCapacity,
      timerOnSeconds: timerOnSeconds ?? this.timerOnSeconds,
      timerCycleSeconds: timerCycleSeconds ?? this.timerCycleSeconds,
      pressure: pressure ?? this.pressure,
      medications: medications ?? this.medications,
      notes: notes ?? this.notes,
      weightDetails: weightDetails ?? this.weightDetails,
    );
  }
}
