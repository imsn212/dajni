import 'package:isar/isar.dart';
import 'cycle_day.dart';
import 'cycle.dart';

part 'daily_record.g.dart';

/// يمثل السجل اليومي الإجمالي للدورة (ممكن أن يحتوي على ملاحظات عامة أو ملخصات)
@collection
class DailyRecord {
  Id id = Isar.autoIncrement;

  /// نوع السجل (مثلاً: "ملاحظة عامة"، "تنبيه"، إلخ)
  String? type;

  /// محتوى السجل أو الملاحظة
  String? content;

  /// العلاقة مع يوم الدورة
  final cycleDay = IsarLink<CycleDay>();

  // ❌ تم حذف العلاقة المباشرة مع الدورة لتجنب Stack Overflow
  // ✅ للوصول للدورة استخدم: cycleDay.value?.cycle.value
}
