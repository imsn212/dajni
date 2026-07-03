// barn_repository.dart
// مخزن عمليات CRUD لبيانات العنابر — يتعامل مع Isar مباشرة

import 'package:isar/isar.dart';
import '../models/barn_data.dart';

/// مخزن بيانات العنابر
/// يوفر جميع عمليات القراءة والكتابة والحذف لبيانات العنابر
class BarnRepository {
  /// الحصول على نسخة Isar المفتوحة
  Isar get _isar => Isar.getInstance()!;

  // ════════════════════════════════════════
  // عمليات القراءة
  // ════════════════════════════════════════

  /// جلب كل العنابر المحفوظة مرتبة بتاريخ الإنشاء
  Future<List<BarnData>> getAllBarns() async {
    return await _isar.barnDatas
        .where()
        .sortByCreatedAt()
        .findAll();
  }

  /// جلب عنبر محدد بواسطة المعرف
  Future<BarnData?> getBarnById(int id) async {
    return await _isar.barnDatas.get(id);
  }

  /// جلب عدد العنابر المحفوظة
  Future<int> getBarnCount() async {
    return await _isar.barnDatas.count();
  }

  /// مراقبة التغيرات في العنابر (Stream)
  Stream<List<BarnData>> watchBarns() {
    return _isar.barnDatas
        .where()
        .watch(fireImmediately: true)
        .map((barns) {
      barns.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return barns;
    });
  }

  // ════════════════════════════════════════
  // عمليات الكتابة
  // ════════════════════════════════════════

  /// إضافة عنبر جديد
  Future<int> addBarn(BarnData barn) async {
    barn.createdAt = DateTime.now();
    barn.updatedAt = DateTime.now();
    return await _isar.writeTxn(() async {
      return await _isar.barnDatas.put(barn);
    });
  }

  /// تحديث بيانات عنبر موجود
  Future<int> updateBarn(BarnData barn) async {
    barn.updatedAt = DateTime.now();
    return await _isar.writeTxn(() async {
      return await _isar.barnDatas.put(barn);
    });
  }

  /// حفظ عنبر (إضافة أو تحديث تلقائياً)
  Future<int> saveBarn(BarnData barn) async {
    if (barn.id == Isar.autoIncrement) {
      return await addBarn(barn);
    } else {
      return await updateBarn(barn);
    }
  }

  // ════════════════════════════════════════
  // عمليات الحذف
  // ════════════════════════════════════════

  /// حذف عنبر بواسطة المعرف
  Future<bool> deleteBarn(int id) async {
    return await _isar.writeTxn(() async {
      return await _isar.barnDatas.delete(id);
    });
  }

  /// حذف كل العنابر
  Future<void> deleteAllBarns() async {
    await _isar.writeTxn(() async {
      await _isar.barnDatas.clear();
    });
  }
}
