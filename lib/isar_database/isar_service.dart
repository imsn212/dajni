import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'cycles/models/cycle.dart';
import 'cycles/models/cycle_day.dart';
import 'cycles/models/daily_record.dart';
import 'cycles/models/disease.dart';
import 'cycles/models/daily_house_stats.dart';
import 'package:dajn/pages/poultry_management/ventilation_program/models/barn_data.dart';
import 'package:dajn/pages/poultry_management/ventilation_program/models/ventilation_cycle.dart';
import 'package:dajn/pages/poultry_management/ventilation_program/models/cycle_day_temp.dart';

// المخازن (Repositories)
import 'cycles/repositories/cycle_repository.dart';
import 'cycles/repositories/cycle_day_repository.dart';
import 'cycles/repositories/daily_house_stats_repository.dart';
import 'cycles/repositories/daily_record_repository.dart';
import 'cycles/repositories/disease_repository.dart';
import 'package:dajn/pages/poultry_management/ventilation_program/database/barn_repository.dart';
import 'package:dajn/pages/poultry_management/ventilation_program/database/ventilation_cycle_repository.dart';

/// كلاس موحد لإدارة قاعدة البيانات Isar
/// يجمع بين إدارة نسخة قاعدة البيانات وجميع عمليات CRUD
/// يستخدم نمط Singleton لضمان وجود نسخة واحدة فقط
class IsarService {
  static final IsarService _instance = IsarService._internal();
  static Isar? _isar;

  // المخازن (Repositories)
  late final CycleRepository cycleRepo;
  late final CycleDayRepository dayRepo;
  late final DailyHouseStatsRepository statsRepo;
  late final DiseaseRepository diseaseRepo;
  late final DailyRecordRepository recordRepo;
  late final BarnRepository barnRepo;
  late final VentilationCycleRepository ventCycleRepo;

  /// المصنع لإرجاع النسخة الواحدة من الكلاس
  factory IsarService() {
    return _instance;
  }

  IsarService._internal() {
    // تهيئة المخازن
    cycleRepo = CycleRepository();
    dayRepo = CycleDayRepository();
    statsRepo = DailyHouseStatsRepository();
    diseaseRepo = DiseaseRepository();
    recordRepo = DailyRecordRepository();
    barnRepo = BarnRepository();
    ventCycleRepo = VentilationCycleRepository();
  }

  /// دالة لفتح قاعدة البيانات إذا لم تكن مفتوحة بالفعل
  /// يجب استدعاء هذه الدالة في بداية تشغيل التطبيق (في main.dart)
  Future<void> init() async {
    if (_isar != null && _isar!.isOpen) {
      return;
    }

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [
        CycleSchema,
        CycleDaySchema,
        DailyRecordSchema,
        DiseaseSchema,
        DailyHouseStatsSchema,
        BarnDataSchema,
        VentilationCycleSchema,
        CycleDayTempSchema,
      ],
      directory: dir.path,
      inspector:
          false, // ❌ تم تعطيل المفتش لتجنب مشاكل الذاكرة والـ Stack Overflow
    );
  }

  /// الحصول على نسخة Isar المفتوحة
  /// يرمي خطأ إذا لم يتم تهيئة قاعدة البيانات بعد
  Isar get isar {
    if (_isar == null) {
      throw Exception('Isar لم يتم تهيئته. استدعِ init() أولاً.');
    }
    return _isar!;
  }

  /// للتوافق مع الكود القديم - يُفضل استخدام المخازن مباشرة
  Future<Isar> get db async {
    return isar;
  }

  // ==========================================
  // عمليات الدورة (Cycle Operations)
  // ==========================================

  /// إضافة دورة جديدة
  Future<int> addCycle(Cycle cycle) async {
    return await cycleRepo.addCycle(cycle);
  }

  /// تحديث بيانات الدورة
  Future<int> updateCycle(Cycle cycle) async {
    return await cycleRepo.updateCycle(cycle);
  }

  /// جلب كل الدورات مرتبة بالتاريخ الأحدث
  Future<List<Cycle>> getAllCycles() async {
    return await cycleRepo.getAllCycles();
  }

  /// جلب دورة محددة بواسطة المعرف
  Future<Cycle?> getCycleById(int id) async {
    return await cycleRepo.getCycleById(id);
  }

  /// حذف دورة مع كل بياناتها المرتبطة (Cascade Delete)
  Future<void> deleteCycle(int id) async {
    await cycleRepo.deleteCycle(id);
  }

  /// مراقبة التغيرات في الدورات (Stream)
  Stream<List<Cycle>> watchCycles() {
    return cycleRepo.watchCycles();
  }

  // ==========================================
  // عمليات أيام الدورة (Cycle Day Operations)
  // ==========================================

  /// حفظ يوم (إضافة أو تحديث)
  Future<int> saveCycleDay(CycleDay day) async {
    if (day.id == Isar.autoIncrement) {
      return await dayRepo.addCycleDay(day);
    } else {
      return await dayRepo.updateCycleDay(day);
    }
  }

  /// جلب الأيام لدورة محددة
  Future<List<CycleDay>> getDaysForCycle(int cycleId) async {
    return await dayRepo.getDaysForCycle(cycleId);
  }

  /// حذف يوم
  Future<bool> deleteDay(int id) async {
    return await dayRepo.deleteCycleDay(id);
  }

  // ==========================================
  // إحصائيات العنابر (Daily House Stats Operations)
  // ==========================================

  /// حفظ إحصائيات عنبر
  /// ملاحظة: هذا يتطلب وجود CycleDay مرتبط
  Future<int> saveDailyHouseStats(DailyHouseStats stats) async {
    if (stats.id == Isar.autoIncrement) {
      return await statsRepo.addHouseStats(stats);
    } else {
      return await statsRepo.updateHouseStats(stats);
    }
  }

  /// حفظ إحصائيات مع ربط تلقائي باليوم
  /// يقوم بالبحث عن اليوم أو إنشاؤه ثم الحفظ
  Future<int> saveDailyHouseStatsWithDate(
    DailyHouseStats stats,
    int cycleId,
    DateTime date,
  ) async {
    // 1. البحث عن اليوم
    CycleDay? day = await dayRepo.getDayForDate(cycleId, date);

    // 2. إنشاء اليوم لو مش موجود
    if (day == null) {
      // نحسب رقم اليوم
      final cycle = await cycleRepo.getCycleById(cycleId);
      int dayNumber = 1;
      if (cycle != null) {
        dayNumber = date.difference(cycle.startDate).inDays + 1;
      }

      day = CycleDay()
        ..date = date
        ..dayNumber = dayNumber;
      day.cycle.value = cycle;

      await dayRepo.addCycleDay(day);
    }

    // 3. ربط الإحصائيات باليوم
    stats.cycleDay.value = day;

    // 4. الحفظ
    return await saveDailyHouseStats(stats);
  }

  /// جلب إحصائيات العنابر لدورة
  Future<List<DailyHouseStats>> getHouseStatsForCycle(int cycleId) async {
    final days = await dayRepo.getDaysForCycle(cycleId);
    final List<DailyHouseStats> allStats = [];

    for (final day in days) {
      final stats = await statsRepo.getStatsForDay(day.id);
      allStats.addAll(stats);
    }
    return allStats;
  }

  /// حذف إحصائيات يوم كامل (كل العنابر) لدورة معينة وتاريخ معين
  Future<void> deleteDailyHouseStatsDate(int cycleId, DateTime date) async {
    final day = await dayRepo.getDayForDate(cycleId, date);
    if (day != null) {
      final stats = await statsRepo.getStatsForDay(day.id);
      for (final stat in stats) {
        await statsRepo.deleteHouseStats(stat.id);
      }
    }
  }

  // ==========================================
  // عمليات الأمراض (Disease Operations)
  // ==========================================

  /// حفظ مرض (إضافة أو تحديث)
  Future<int> saveDisease(Disease disease) async {
    if (disease.id == Isar.autoIncrement) {
      return await diseaseRepo.addDisease(disease);
    } else {
      return await diseaseRepo.updateDisease(disease);
    }
  }

  /// جلب الأمراض لدورة محددة
  Future<List<Disease>> getDiseasesForCycle(int cycleId) async {
    return await diseaseRepo.getDiseasesForCycle(cycleId);
  }

  /// حفظ مرض مع ربط تلقائي باليوم (يحسب التاريخ من عمر الإصابة)
  Future<int> saveDiseaseWithLinking(Disease disease, int cycleId) async {
    // 1. جلب الدورة لحساب التاريخ
    final cycle = await cycleRepo.getCycleById(cycleId);
    if (cycle == null) throw Exception('Cycle not found');

    int age = disease.infectionAge ?? 1;
    if (age < 1) age = 1;

    // تاريخ الإصابة = تاريخ بداية الدورة + (العمر - 1)
    // نقوم بتصفير الوقت لضمان التطابق مع CycleDay
    final rawDate = cycle.startDate.add(Duration(days: age - 1));
    final date = DateTime(rawDate.year, rawDate.month, rawDate.day);

    // 2. البحث عن اليوم أو إنشاؤه
    CycleDay? day = await dayRepo.getDayForDate(cycleId, date);
    if (day == null) {
      day = CycleDay()
        ..date = date
        ..dayNumber = age;
      day.cycle.value = cycle;
      await dayRepo.addCycleDay(day);
    }

    // 3. ربط المرض باليوم
    disease.cycleDay.value = day;

    // 4. الحفظ
    return await saveDisease(disease);
  }

  /// حذف مرض
  Future<bool> deleteDisease(int id) async {
    return await diseaseRepo.deleteDisease(id);
  }

  // ==========================================
  // السجلات اليومية العامة (Daily Record Operations)
  // ==========================================

  /// إضافة سجل يومي
  Future<int> addDailyRecord(DailyRecord record) async {
    return await recordRepo.addDailyRecord(record);
  }

  /// جلب السجلات حسب الدورة والنوع
  Future<List<DailyRecord>> getRecordsByCycleAndType(
    int cycleId,
    String type,
  ) async {
    final days = await dayRepo.getDaysForCycle(cycleId);
    List<DailyRecord> results = [];
    for (var day in days) {
      await day.records.load();
      results.addAll(day.records.where((r) => r.type == type));
    }
    return results;
  }

  /// جلب كل السجلات لدورة
  Future<List<DailyRecord>> getAllRecordsByCycle(int cycleId) async {
    return await recordRepo.getRecordsForCycle(cycleId);
  }

  /// حذف سجل
  Future<void> deleteRecord(int id) async {
    await recordRepo.deleteDailyRecord(id);
  }

  /// مسح الدقائق والثواني من التاريخ لضمان البحث الصحيح
  DateTime normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

/// للتوافق مع الكود القديم الذي يستخدم IsarInstance
/// يُفضل استخدام IsarService مباشرة
typedef IsarInstance = IsarService;
