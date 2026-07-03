import 'package:isar/isar.dart';
import '../../isar_service.dart';
import '../models/daily_house_stats.dart';
import '../models/cycle_day.dart';

/// مخزن إحصائيات العنابر اليومية
class DailyHouseStatsRepository {
  // ✅ استخدام getter لتجنب Stack Overflow عند تهيئة IsarService
  Isar get isar => IsarService().isar;

  DailyHouseStatsRepository();

  /// إضافة إحصائيات لعنبر في يوم
  Future<Id> addHouseStats(DailyHouseStats stats) async {
    return await isar.writeTxn(() async {
      final id = await isar.dailyHouseStats.put(stats);
      await stats.cycleDay.save();
      return id;
    });
  }

  /// تحديث الإحصائيات
  Future<Id> updateHouseStats(DailyHouseStats stats) async {
    return await isar.writeTxn(() async {
      final id = await isar.dailyHouseStats.put(stats);
      await stats.cycleDay.save();
      return id;
    });
  }

  /// حذف الإحصائيات
  Future<bool> deleteHouseStats(Id id) async {
    return await isar.writeTxn(() async {
      return await isar.dailyHouseStats.delete(id);
    });
  }

  /// الحصول على إحصائيات يوم معين
  Future<List<DailyHouseStats>> getStatsForDay(Id dayId) async {
    return await isar.dailyHouseStats
        .filter()
        .cycleDay((q) => q.idEqualTo(dayId))
        .findAll();
  }

  /// الحصول على إحصائيات عنبر معين في يوم معين
  Future<DailyHouseStats?> getStatsForHouseInDay(
    Id dayId,
    int houseNumber,
  ) async {
    return await isar.dailyHouseStats
        .filter()
        .cycleDay((q) => q.idEqualTo(dayId))
        .houseNumberEqualTo(houseNumber)
        .findFirst();
  }
}
