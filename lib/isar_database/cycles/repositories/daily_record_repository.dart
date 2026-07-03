import 'package:isar/isar.dart';
import '../../isar_service.dart';
import '../models/daily_record.dart';
import '../models/cycle.dart';

/// مخزن بيانات السجلات اليومية
class DailyRecordRepository {
  // ✅ استخدام getter لتجنب Stack Overflow عند تهيئة IsarService
  Isar get isar => IsarService().isar;

  DailyRecordRepository();

  /// إضافة سجل جديد
  Future<Id> addDailyRecord(DailyRecord record) async {
    return await isar.writeTxn(() async {
      final id = await isar.dailyRecords.put(record);
      await record.cycleDay.save();
      return id;
    });
  }

  /// تحديث سجل
  Future<Id> updateRecord(DailyRecord record) async {
    return await isar.writeTxn(() async {
      final id = await isar.dailyRecords.put(record);
      await record.cycleDay.save();
      return id;
    });
  }

  /// حذف سجل
  Future<bool> deleteDailyRecord(Id id) async {
    return await isar.writeTxn(() async {
      return await isar.dailyRecords.delete(id);
    });
  }

  /// الحصول على السجلات لدورة معينة
  /// ✅ تم تغيير الاستعلام للوصول عبر cycleDay بدلاً من العلاقة المباشرة مع الدورة
  Future<List<DailyRecord>> getRecordsForCycle(Id cycleId) async {
    final allRecords = await isar.dailyRecords.where().findAll();
    final filtered = <DailyRecord>[];
    for (final record in allRecords) {
      await record.cycleDay.load();
      if (record.cycleDay.value != null) {
        await record.cycleDay.value!.cycle.load();
        if (record.cycleDay.value!.cycle.value?.id == cycleId) {
          filtered.add(record);
        }
      }
    }
    return filtered;
  }

  /// الحصول على السجلات ليوم معين
  Future<List<DailyRecord>> getRecordsForDay(Id dayId) async {
    // Since we can't filter by cycleDay.id directly, we need to load and filter manually
    final allRecords = await isar.dailyRecords.where().findAll();
    final filtered = <DailyRecord>[];
    for (final record in allRecords) {
      await record.cycleDay.load();
      if (record.cycleDay.value?.id == dayId) {
        filtered.add(record);
      }
    }
    return filtered;
  }
}
