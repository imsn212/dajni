import 'package:isar/isar.dart';
import 'cycle_day.dart';
import 'cycle.dart';

part 'disease.g.dart';

/// يمثل مرض أو حالة صحية تم تسجيلها
@collection
class Disease {
  Id id = Isar.autoIncrement;

  Disease({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.houseNumber,
    this.category,
    this.description,
    this.infectionAge,
    this.treatment,
    this.treatmentDays,
    this.response,
    this.imagePath,
    this.notes,
  });

  /// اسم المرض
  late String name;

  /// تصنيف المرض
  String? category;

  /// وصف الأعراض أو الملاحظات
  String? description;

  /// رقم العنبر المصاب
  late int houseNumber;

  /// عمر الإصابة (بالأيام)
  int? infectionAge;

  /// العلاج المستخدم
  String? treatment;

  /// مدة العلاج (بالأيام)
  int? treatmentDays;

  /// الاستجابة للعلاج
  String? response;

  /// مسار الصورة (اختياري)
  String? imagePath;

  /// ملاحظات إضافية
  String? notes;

  /// العلاقة مع يوم الدورة الذي ظهر فيه المرض
  final cycleDay = IsarLink<CycleDay>();

  // ❌ تم حذف العلاقة المباشرة مع الدورة لتجنب Stack Overflow
  // ✅ للوصول للدورة استخدم: cycleDay.value?.cycle.value
}
