import '../../isar_service.dart';
import 'package:isar/isar.dart';
import '../models/cycle.dart';
import '../models/cycle_day.dart';

/// مخزن بيانات الدورات للتعامل مع قاعدة البيانات
class CycleRepository {
  // ✅ استخدام getter لتجنب Stack Overflow عند تهيئة IsarService
  Isar get isar => IsarService().isar;

  CycleRepository();

  /// إضافة دورة جديدة
  Future<Id> addCycle(Cycle cycle) async {
    return await isar.writeTxn(() async {
      return await isar.cycles.put(cycle);
    });
  }

  /// الحصول على كل الدورات
  Future<List<Cycle>> getAllCycles() async {
    return await isar.cycles.where().findAll();
  }

  /// الحصول على دورة بواسطة المعرف
  Future<Cycle?> getCycleById(Id id) async {
    return await isar.cycles.get(id);
  }

  /// تحديث بيانات دورة موجودة
  Future<Id> updateCycle(Cycle cycle) async {
    return await isar.writeTxn(() async {
      return await isar.cycles.put(cycle);
    });
  }

  /// حذف دورة مع حذف كل الأيام والسجلات المرتبطة بها (Cascade Delete)
  Future<bool> deleteCycle(Id id) async {
    return await isar.writeTxn(() async {
      // أولاً نحصل على الدورة لنتمكن من الوصول للأيام المرتبطة بها
      final cycle = await isar.cycles.get(id);
      if (cycle != null) {
        // تحميل الأيام المرتبطة
        await cycle.days.load();

        // حذف كل الأيام المرتبطة (والتي بدورها يجب أن تحذف السجلات المرتبطة بها إذا لزم الأمر في CycleDayRepository)
        // ملاحظة: هنا سنحذف الأيام مباشرة، ولكن يفضل أن يكون منطق الحذف لكل موديل في الـ Repository الخاص به
        // للتبسيط هنا، سنقوم بحذف الأيام المرتبطة يدوياً
        for (final day in cycle.days) {
          await isar.cycleDays.delete(day.id);
          // يمكن إضافة منطق لحذف DailyRecords و HouseStats هنا أيضاً إذا لم تكن مرتبطة بـ Cascade في Isar
        }

        // أخيراً حذف الدورة نفسها
        return await isar.cycles.delete(id);
      }
      return false;
    });
  }

  /// الحصول على الدورات النشطة فقط
  Future<List<Cycle>> getActiveCycles() async {
    return await isar.cycles.filter().isActiveEqualTo(true).findAll();
  }

  /// مراقبة التغييرات في الدورات
  Stream<List<Cycle>> watchCycles() {
    return isar.cycles.where().watch(fireImmediately: true);
  }
}
