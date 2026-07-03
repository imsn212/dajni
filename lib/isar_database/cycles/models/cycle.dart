import 'package:isar/isar.dart';
import 'cycle_day.dart';
import 'daily_house_stats.dart';
import 'disease.dart';
import 'daily_record.dart';

part 'cycle.g.dart';

/// يمثل دورة تربية واحدة
@collection
class Cycle {
  /// المعرف الفريد للدورة (يتم إنشاؤه تلقائيًا)
  Id id = Isar.autoIncrement;

  /// اسم الدورة
  late String name;

  /// تاريخ بداية الدورة
  late DateTime startDate;

  /// الشهر (لأغراض الفلترة)
  int? month;

  /// السنة (لأغراض الفلترة)
  int? year;

  /// الاستهلاك اليومي للعلف (جرام/طائر)
  double? dailyFeedIntake;

  /// وزن الطائر (جرام)
  double? birdWeight;

  /// عدد الطيور الكلي عند بداية الدورة
  int? numberOfBirds;

  /// الوزن عند البيع (جرام)
  double? weightAtSale;

  /// كمية العلف المسحوبة (كجم)
  double? feedWithdrawn;

  /// الأدوية المستخدمة
  List<String>? medications;

  /// التحصينات
  List<String>? vaccinations;

  /// عدد العنابر في هذه الدورة
  int? numberOfHouses;

  /// وزن الكتكوت عند الاستلام
  double? initialChickWeight;

  /// عدد الكتاكيت في كل عنبر (JSON List)
  String? initialBirdsPerHouse;

  /// أبعاد العنابر (JSON List of Maps {length, width, height})
  String? houseDimensions;

  /// عمر بداية البيع بالأيام
  int? saleStartAge;

  /// مدة البيع بالأيام
  int? saleDuration;

  /// عدد أيام الدورة (افتراضي 35 يوم)
  int cycleDays = 35;

  /// نوع الطيور (اختياري)
  String? birdType;

  /// الملاحظات العامة على الدورة
  String? notes;

  /// حالة الدورة (مفتوحة/مغلقة)
  /// true: مفتوحة، false: مغلقة
  bool isActive = true;

  /// العلاقة مع أيام الدورة (العلاقة الأساسية الوحيدة)
  /// للوصول لباقي البيانات استخدم الأيام ثم العلاقات المرتبطة بها
  @Backlink(to: 'cycle')
  final days = IsarLinks<CycleDay>();

  // ❌ تم حذف الـ Backlinks التالية لتجنب Stack Overflow:
  // - stats (DailyHouseStats) → الوصول عبر: days → houseStats
  // - diseases → الوصول عبر: days → الاستعلام من DiseaseRepository
  // - dailyRecords → الوصول عبر: days → records

  Cycle();

  /// إنشاء كائن Cycle جديد
  Cycle.create({
    required this.name,
    required this.startDate,
    this.month,
    this.year,
    this.dailyFeedIntake,
    this.birdWeight,
    this.numberOfBirds,
    this.weightAtSale,
    this.feedWithdrawn,
    this.medications,
    this.vaccinations,
    this.numberOfHouses,
    this.initialChickWeight,
    this.initialBirdsPerHouse,
    this.houseDimensions,
    this.saleStartAge,
    this.saleDuration,
    this.cycleDays = 35,
    this.birdType,
    this.notes,
    this.isActive = true,
  });

  /// تحويل الكائن إلى خريطة
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'month': month,
      'year': year,
      'dailyFeedIntake': dailyFeedIntake,
      'birdWeight': birdWeight,
      'numberOfBirds': numberOfBirds,
      'weightAtSale': weightAtSale,
      'feedWithdrawn': feedWithdrawn,
      'medications': medications,
      'vaccinations': vaccinations,
      'numberOfHouses': numberOfHouses,
      'initialChickWeight': initialChickWeight,
      'initialBirdsPerHouse': initialBirdsPerHouse,
      'houseDimensions': houseDimensions,
      'saleStartAge': saleStartAge,
      'saleDuration': saleDuration,
      'cycleDays': cycleDays,
      'birdType': birdType,
      'notes': notes,
      'isActive': isActive,
    };
  }

  /// إنشاء نسخة من الكائن مع تحديث بعض الحقول
  Cycle copyWith({
    Id? id,
    String? name,
    DateTime? startDate,
    int? month,
    int? year,
    double? dailyFeedIntake,
    double? birdWeight,
    int? numberOfBirds,
    double? weightAtSale,
    double? feedWithdrawn,
    List<String>? medications,
    List<String>? vaccinations,
    int? numberOfHouses,
    double? initialChickWeight,
    String? initialBirdsPerHouse,
    String? houseDimensions,
    int? saleStartAge,
    int? saleDuration,
    int? cycleDays,
    String? birdType,
    String? notes,
    bool? isActive,
  }) {
    final cycle = Cycle()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..startDate = startDate ?? this.startDate
      ..month = month ?? this.month
      ..year = year ?? this.year
      ..dailyFeedIntake = dailyFeedIntake ?? this.dailyFeedIntake
      ..birdWeight = birdWeight ?? this.birdWeight
      ..numberOfBirds = numberOfBirds ?? this.numberOfBirds
      ..weightAtSale = weightAtSale ?? this.weightAtSale
      ..feedWithdrawn = feedWithdrawn ?? this.feedWithdrawn
      ..medications = medications ?? this.medications
      ..vaccinations = vaccinations ?? this.vaccinations
      ..numberOfHouses = numberOfHouses ?? this.numberOfHouses
      ..initialChickWeight = initialChickWeight ?? this.initialChickWeight
      ..initialBirdsPerHouse = initialBirdsPerHouse ?? this.initialBirdsPerHouse
      ..houseDimensions = houseDimensions ?? this.houseDimensions
      ..saleStartAge = saleStartAge ?? this.saleStartAge
      ..saleDuration = saleDuration ?? this.saleDuration
      ..cycleDays = cycleDays ?? this.cycleDays
      ..birdType = birdType ?? this.birdType
      ..notes = notes ?? this.notes
      ..isActive = isActive ?? this.isActive;
    return cycle;
  }
}
