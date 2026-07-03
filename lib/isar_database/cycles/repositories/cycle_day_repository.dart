import 'package:isar/isar.dart';
import '../../isar_service.dart';
import '../models/cycle_day.dart';
import '../models/daily_record.dart';
import '../models/daily_house_stats.dart';
import '../models/cycle.dart';

/// مخزن بيانات أيام الدورة
class CycleDayRepository {
  // ✅ استخدام getter لتجنب Stack Overflow عند تهيئة IsarService
  Isar get isar => IsarService().isar;

  CycleDayRepository();

  /// إضافة يوم جديد
  Future<Id> addCycleDay(CycleDay cycleDay) async {
    return await isar.writeTxn(() async {
      final id = await isar.cycleDays.put(cycleDay);
      await cycleDay.cycle.save();
      return id;
    });
  }

  /// الحصول على يوم بواسطة المعرف
  Future<CycleDay?> getCycleDayById(Id id) async {
    return await isar.cycleDays.get(id);
  }

  /// تحديث بيانات يوم
  Future<Id> updateCycleDay(CycleDay cycleDay) async {
    return await isar.writeTxn(() async {
      final id = await isar.cycleDays.put(cycleDay);
      await cycleDay.cycle.save();
      return id;
    });
  }

  /// حذف يوم معين
  Future<bool> deleteCycleDay(Id id) async {
    return await isar.writeTxn(() async {
      final day = await isar.cycleDays.get(id);
      if (day != null) {
        // حذف السجلات المرتبطة إذا لزم الأمر
        await day.records.load();
        await day.houseStats.load();

        // حذف السجلات DailyRecords
        for (final record in day.records) {
          await isar.dailyRecords.delete(record.id);
        }

        // حذف إحصائيات العنابر DailyHouseStats
        for (final stat in day.houseStats) {
          await isar.dailyHouseStats.delete(stat.id);
        }

        return await isar.cycleDays.delete(id);
      }
      return false;
    });
  }

  /// الحصول على جميع الأيام لدورة معينة مرتبة حسب رقم اليوم
  Future<List<CycleDay>> getDaysForCycle(Id cycleId) async {
    return await isar.cycleDays
        .filter()
        .cycle((q) => q.idEqualTo(cycleId))
        .sortByDayNumber()
        .findAll();
  }

  /// الحصول على يوم محدد في دورة بواسطة التاريخ
  Future<CycleDay?> getDayForDate(Id cycleId, DateTime date) async {
    // يجب التأكد من مقارنة التاريخ فقط بدون الوقت إذا لزم الأمر
    // هنا نفترض أن التاريخ مخزن بداية اليوم
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await isar.cycleDays
        .filter()
        .cycle((q) => q.idEqualTo(cycleId))
        .dateGreaterThan(startOfDay, include: true)
        .dateLessThan(endOfDay, include: false)
        .findFirst();
  }
}
