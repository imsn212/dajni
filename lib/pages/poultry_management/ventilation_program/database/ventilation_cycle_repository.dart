// ventilation_cycle_repository.dart — V3
import 'package:isar/isar.dart';
import '../models/ventilation_cycle.dart';
import '../models/cycle_day_temp.dart';

class VentilationCycleRepository {
  Isar get _isar => Isar.getInstance()!;

  // ── Cycle CRUD ──────────────────────────────────────────────────────

  Future<int> addCycle(VentilationCycle cycle) async {
    cycle.createdAt = DateTime.now();
    return await _isar.writeTxn(() => _isar.ventilationCycles.put(cycle));
  }

  Future<int> updateCycle(VentilationCycle cycle) async =>
      await _isar.writeTxn(() => _isar.ventilationCycles.put(cycle));

  Future<VentilationCycle?> getAnyActiveCycle() async =>
      await _isar.ventilationCycles.filter().isActiveEqualTo(true).findFirst();

  Future<List<VentilationCycle>> getActiveCycles() async =>
      await _isar.ventilationCycles.filter().isActiveEqualTo(true).findAll();

  Future<List<VentilationCycle>> getAllCycles() async =>
      await _isar.ventilationCycles.where().sortByCreatedAtDesc().findAll();

  Future<VentilationCycle?> getCycleById(int id) async =>
      await _isar.ventilationCycles.get(id);

  Future<void> endCycle(int cycleId) async {
    final cycle = await getCycleById(cycleId);
    if (cycle != null) {
      cycle.isActive = false;
      await updateCycle(cycle);
    }
  }

  /// تمديد الدورة بأيام إضافية
  Future<void> extendCycle(int cycleId, int additionalDays) async {
    final cycle = await getCycleById(cycleId);
    if (cycle != null) {
      cycle.totalDays += additionalDays;
      await updateCycle(cycle);
    }
  }

  Future<void> deleteCycleWithData(int cycleId) async {
    await _isar.writeTxn(() async {
      await _isar.cycleDayTemps.filter().cycleIdEqualTo(cycleId).deleteAll();
      await _isar.ventilationCycles.delete(cycleId);
    });
  }

  // ── Day Temp CRUD ───────────────────────────────────────────────────

  Future<int> addDayTemp(CycleDayTemp dayTemp) async {
    dayTemp.enteredAt = DateTime.now();
    return await _isar.writeTxn(() => _isar.cycleDayTemps.put(dayTemp));
  }

  /// إضافة أو تحديث بيانات يوم كامل
  Future<void> saveDayData(CycleDayTemp data) async {
    // تحقق إذا كان اليوم موجوداً بالفعل
    final existing = await getTempForDay(data.cycleId, data.dayNumber);
    if (existing != null) {
      // تحديث القيم
      existing.maxOutsideTemp = data.maxOutsideTemp;
      existing.minOutsideTemp = data.minOutsideTemp;
      existing.humidity = data.humidity;
      existing.actualTempReadings = data.actualTempReadings;
      existing.actualHumidityReadings = data.actualHumidityReadings;
      existing.actualExhaustsRunningDay = data.actualExhaustsRunningDay;
      existing.actualDutyPercentDay = data.actualDutyPercentDay;
      existing.actualExhaustsRunningNight = data.actualExhaustsRunningNight;
      existing.actualDutyPercentNight = data.actualDutyPercentNight;
      existing.notes = data.notes;
      existing.averageWeightGrams = data.averageWeightGrams;
      existing.enteredAt = DateTime.now();
      await _isar.writeTxn(() => _isar.cycleDayTemps.put(existing));
    } else {
      data.enteredAt = DateTime.now();
      await _isar.writeTxn(() => _isar.cycleDayTemps.put(data));
    }
  }

  /// إضافة حرارة لأول 5 أيام (للتوافق مع النظام القديم)
  Future<void> addPeriodTemps(
    int cycleId, int startDay, List<double> maxTemps, {
    List<double>? minTemps,
    List<double>? humidities,
  }) async {
    await _isar.writeTxn(() async {
      for (int i = 0; i < maxTemps.length; i++) {
        final dayTemp = CycleDayTemp.create(
          cycleId: cycleId,
          dayNumber: startDay + i,
          maxOutsideTemp: maxTemps[i],
          minOutsideTemp: minTemps != null && i < minTemps.length ? minTemps[i] : maxTemps[i] - 8,
          humidity: humidities != null && i < humidities.length ? humidities[i] : 55,
        );
        await _isar.cycleDayTemps.put(dayTemp);
      }
    });
  }

  Future<List<CycleDayTemp>> getTempsForCycle(int cycleId) async =>
      await _isar.cycleDayTemps
          .filter().cycleIdEqualTo(cycleId)
          .sortByDayNumber().findAll();

  Future<CycleDayTemp?> getTempForDay(int cycleId, int dayNumber) async =>
      await _isar.cycleDayTemps
          .filter().cycleIdEqualTo(cycleId).dayNumberEqualTo(dayNumber)
          .findFirst();

  Future<int> getLastEnteredDay(int cycleId) async {
    final temps = await getTempsForCycle(cycleId);
    if (temps.isEmpty) return 0;
    return temps.last.dayNumber;
  }

  Future<void> deleteAllTempsForCycle(int cycleId) async {
    await _isar.writeTxn(
        () => _isar.cycleDayTemps.filter().cycleIdEqualTo(cycleId).deleteAll());
  }
}
