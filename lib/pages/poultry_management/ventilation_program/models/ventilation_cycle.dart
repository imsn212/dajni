// ventilation_cycle.dart
// ═══════════════════════════════════════════════════════════════════════
// نموذج دورة التهوية — Isar Collection
// يدعم عنابر متعددة في نفس الدورة + أيام مرنة قابلة للتمديد
// ═══════════════════════════════════════════════════════════════════════

import 'package:isar/isar.dart';

part 'ventilation_cycle.g.dart';

/// ═══════════════════════════════════════════════════════════════════════
/// دورة التهوية — تمثل دورة تسمين واحدة مرتبطة بعنبر أو أكثر
/// ═══════════════════════════════════════════════════════════════════════
@collection
class VentilationCycle {
  /// المعرف الفريد
  Id id = Isar.autoIncrement;

  /// معرفات العنابر المرتبطة — مفصولة بـ ','
  /// مثال: "1,2,3" لثلاثة عنابر
  /// للعنبر الواحد: "1"
  String barnIds = '';

  /// أعداد الطيور لكل عنبر — مفصولة بـ ','
  /// مثال: "5000,4800,5200" (بنفس ترتيب barnIds)
  String birdCounts = '';

  /// نوع السلالة — يُخزن كـ index من BreedType
  /// 0 = ross308, 1 = cobb500, 2 = hubbardClassic, 3 = arborAcres, 4 = avian48
  int breedIndex = 0;

  /// وزن الطائر عند الاستلام (جرام)
  double initialWeightGrams = 42;

  /// تاريخ بداية الدورة (يوم التسكين)
  DateTime startDate = DateTime.now();

  /// عدد أيام الدورة (افتراضي 35، قابل للتمديد)
  int totalDays = 35;

  /// هل الدورة نشطة حالياً؟
  bool isActive = true;

  // ════════════════════════════════════════════════════════════════════
  // منطقة التحضين (Brooding Zone)
  // ════════════════════════════════════════════════════════════════════

  /// طول منطقة التحضين (متر) — 0 يعني العنبر كله
  double broodingZoneLength = 0;

  /// أرقام حساسات الحرارة في منطقة التحضين — "1,2"
  String broodingSensorIds = '';

  /// أرقام الهيترات في منطقة التحضين — "1,3"
  String broodingHeaterIds = '';

  /// المسافة من الباب الأمامي لبداية منطقة التحضين (متر)
  /// 0 = التحضين من بداية العنبر
  /// مثال: 60 = التحضين يبدأ على بُعد 60م من الباب الأمامي
  double broodingZoneDistanceFromDoor = 0;

  /// تاريخ إنشاء السجل
  DateTime createdAt = DateTime.now();

  // ════════════════════════════════════════════════════════════════════
  // حسابات مشتقة
  // ════════════════════════════════════════════════════════════════════

  /// قائمة معرفات العنابر
  @ignore
  List<int> get barnIdList {
    if (barnIds.isEmpty) return [];
    return barnIds.split(',')
        .where((s) => s.isNotEmpty)
        .map((s) => int.tryParse(s.trim()) ?? 0)
        .where((id) => id > 0)
        .toList();
  }

  /// قائمة أعداد الطيور
  @ignore
  List<int> get birdCountList {
    if (birdCounts.isEmpty) return [];
    return birdCounts.split(',')
        .where((s) => s.isNotEmpty)
        .map((s) => int.tryParse(s.trim()) ?? 0)
        .toList();
  }

  /// إجمالي عدد الطيور في كل العنابر
  @ignore
  int get totalBirdCount {
    final list = birdCountList;
    if (list.isEmpty) return 0;
    return list.reduce((a, b) => a + b);
  }

  /// عدد الطيور في عنبر محدد (بالـ index)
  int birdCountForBarn(int barnIndex) {
    final list = birdCountList;
    if (barnIndex < 0 || barnIndex >= list.length) return 0;
    return list[barnIndex];
  }

  /// عدد العنابر في الدورة
  @ignore
  int get barnCount => barnIdList.length;

  /// اليوم الحالي في الدورة (0 = يوم الاستلام → totalDays)
  @ignore
  int get currentDay {
    final diff = DateTime.now().difference(startDate).inDays;
    return diff.clamp(0, totalDays);
  }

  /// هل الدورة انتهت؟
  @ignore
  bool get isFinished => currentDay >= totalDays;

  /// نسبة التقدم (0.0 - 1.0)
  @ignore
  double get progress => (currentDay / totalDays).clamp(0.0, 1.0);

  /// تاريخ يوم معين في الدورة (يوم 0 = startDate)
  DateTime dateOfDay(int day) => startDate.add(Duration(days: day));

  /// هل اليوم المحدد مستقبلي؟
  bool isDayFuture(int day) => day > currentDay;

  /// هل في فترة التحضين؟ (أول 14 يوم)
  @ignore
  bool get isInBroodingPeriod => currentDay <= 14;

  /// هل تم تحديد منطقة تحضين؟
  @ignore
  bool get hasBroodingZone => broodingZoneLength > 0;

  /// موقع منطقة التحضين بالنسبة للعنبر (للعرض)
  @ignore
  String get broodingZonePosition {
    if (!hasBroodingZone) return 'غير محددة';
    if (broodingZoneDistanceFromDoor == 0) return 'بداية العنبر';
    return '${broodingZoneDistanceFromDoor.toStringAsFixed(0)}م من الباب';
  }

  /// قائمة أرقام حساسات التحضين
  @ignore
  List<int> get broodingSensorIdList {
    if (broodingSensorIds.isEmpty) return [];
    return broodingSensorIds.split(',').map((s) => int.tryParse(s.trim()) ?? 0).where((v) => v > 0).toList();
  }

  /// قائمة أرقام هيترات التحضين
  @ignore
  List<int> get broodingHeaterIdList {
    if (broodingHeaterIds.isEmpty) return [];
    return broodingHeaterIds.split(',').map((s) => int.tryParse(s.trim()) ?? 0).where((v) => v > 0).toList();
  }

  /// هل الدورة تحتاج تمديداً (وصلت لنهاية الـ 35 يوم)?
  @ignore
  bool get needsExtension => currentDay >= totalDays && isActive;

  // ════════════════════════════════════════════════════════════════════
  // Helper Methods
  // ════════════════════════════════════════════════════════════════════

  /// تعيين قوائم العنابر والأعداد
  void setBarnData(List<int> ids, List<int> counts) {
    barnIds = ids.join(',');
    birdCounts = counts.join(',');
  }

  /// تمديد الدورة بأيام إضافية
  void extendBy(int days) {
    totalDays += days;
  }

  // ════════════════════════════════════════════════════════════════════
  // Constructors
  // ════════════════════════════════════════════════════════════════════

  VentilationCycle();

  VentilationCycle.create({
    required List<int> barnIdList,
    required List<int> birdCountList,
    required this.breedIndex,
    required this.initialWeightGrams,
    required this.startDate,
    this.totalDays = 35,
    this.isActive = true,
    this.broodingZoneLength = 0,
    this.broodingSensorIds = '',
    this.broodingHeaterIds = '',
    this.broodingZoneDistanceFromDoor = 0,
  }) {
    barnIds = barnIdList.join(',');
    birdCounts = birdCountList.join(',');
  }

  /// Constructor للعنبر الواحد (للتوافق)
  VentilationCycle.createSingle({
    required int barnId,
    required int birdCount,
    required this.breedIndex,
    required this.initialWeightGrams,
    required this.startDate,
    this.totalDays = 35,
    this.isActive = true,
  }) {
    barnIds = barnId.toString();
    birdCounts = birdCount.toString();
  }
}
