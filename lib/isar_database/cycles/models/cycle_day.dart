import 'package:isar/isar.dart';
import 'cycle.dart';
import 'daily_record.dart';
import 'daily_house_stats.dart';

part 'cycle_day.g.dart';

/// يمثل يوم واحد داخل الدورة
@collection
class CycleDay {
  /// المعرف الفريد لليوم
  Id id = Isar.autoIncrement;

  /// رقم اليوم في الدورة (1، 2، 3، ...)
  late int dayNumber;

  /// تاريخ اليوم
  late DateTime date;

  /// العلاقة مع الدورة
  final cycle = IsarLink<Cycle>();

  /// السجلات اليومية (مثل استهلاك العلف، الوفيات، إلخ) لكل الدورة في هذا اليوم
  @Backlink(to: 'cycleDay')
  final records = IsarLinks<DailyRecord>();

  /// إحصائيات كل عنبر في هذا اليوم
  @Backlink(to: 'cycleDay')
  final houseStats = IsarLinks<DailyHouseStats>();
}
