import 'package:isar/isar.dart';
import '../../isar_service.dart';
import '../models/disease.dart';
import '../models/cycle.dart';
import '../models/cycle_day.dart';

/// مخزن بيانات الأمراض
class DiseaseRepository {
  // ✅ استخدام getter لتجنب Stack Overflow عند تهيئة IsarService
  Isar get isar => IsarService().isar;

  DiseaseRepository();

  /// تسجيل مرض جديد
  Future<Id> addDisease(Disease disease) async {
    return await isar.writeTxn(() async {
      final id = await isar.diseases.put(disease);
      await disease.cycleDay.save();
      return id;
    });
  }

  /// تحديث بيانات مرض
  Future<Id> updateDisease(Disease disease) async {
    return await isar.writeTxn(() async {
      final id = await isar.diseases.put(disease);
      await disease.cycleDay.save();
      return id;
    });
  }

  /// حذف سجل مرض
  Future<bool> deleteDisease(Id id) async {
    return await isar.writeTxn(() async {
      return await isar.diseases.delete(id);
    });
  }

  /// الحصول على الأمراض المسجلة في يوم معين
  Future<List<Disease>> getDiseasesForDay(Id dayId) async {
    return await isar.diseases
        .filter()
        .cycleDay((q) => q.idEqualTo(dayId))
        .findAll();
  }

  /// الحصول على الأمراض لدورة معينة
  /// ✅ تم تغيير الاستعلام للوصول عبر cycleDay بدلاً من العلاقة المباشرة مع الدورة
  Future<List<Disease>> getDiseasesForCycle(Id cycleId) async {
    final allDiseases = await isar.diseases.where().findAll();
    final filtered = <Disease>[];
    for (final disease in allDiseases) {
      await disease.cycleDay.load();
      if (disease.cycleDay.value != null) {
        await disease.cycleDay.value!.cycle.load();
        if (disease.cycleDay.value!.cycle.value?.id == cycleId) {
          filtered.add(disease);
        }
      }
    }
    return filtered;
  }
}
