// ventilation_controller.dart — V3
import 'package:flutter/foundation.dart';
import 'package:dajn/isar_database/isar_service.dart';
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../models/barn_data.dart';
import '../models/ventilation_cycle.dart';
import '../models/cycle_day_temp.dart';
import '../services/ventilation_advisor.dart';

class VentilationController extends ChangeNotifier {
  final _isarService = IsarService();

  // ── State ────────────────────────────────────────────────────────────
  List<BarnData> barns = [];
  VentilationCycle? activeCycle;
  List<BarnData> activeBarns = [];   // العنابر المرتبطة بالدورة النشطة
  List<CycleDayTemp> cycleTemps = [];
  DayAnalysis? todayAnalysis;        // تحليل اليوم الحالي (عنبر أول)
  bool isLoading = false;
  String? errorMessage;

  // ── Load ─────────────────────────────────────────────────────────────
  Future<void> loadAll() async {
    isLoading = true;
    notifyListeners();
    try {
      barns = await _isarService.barnRepo.getAllBarns();
      activeCycle = await _isarService.ventCycleRepo.getAnyActiveCycle();
      if (activeCycle != null) {
        await _loadActiveCycleData();
      } else {
        activeBarns = [];
        cycleTemps = [];
        todayAnalysis = null;
      }
      errorMessage = null;
    } catch (e) {
      errorMessage = 'خطأ في تحميل البيانات: $e';
      debugPrint(errorMessage);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> _loadActiveCycleData() async {
    final ids = activeCycle!.barnIdList;
    activeBarns = [];
    for (final id in ids) {
      final b = await _isarService.barnRepo.getBarnById(id);
      if (b != null) activeBarns.add(b);
    }
    cycleTemps = await _isarService.ventCycleRepo.getTempsForCycle(activeCycle!.id);
    _analyzeToday();
  }

  // ── Barns CRUD ───────────────────────────────────────────────────────
  Future<int> addBarn(BarnData barn) async {
    final id = await _isarService.barnRepo.addBarn(barn);
    barns = await _isarService.barnRepo.getAllBarns();
    notifyListeners();
    return id;
  }

  Future<void> updateBarn(BarnData barn) async {
    await _isarService.barnRepo.updateBarn(barn);
    barns = await _isarService.barnRepo.getAllBarns();
    if (activeCycle != null) await _loadActiveCycleData();
    notifyListeners();
  }

  Future<void> deleteBarn(int id) async {
    await _isarService.barnRepo.deleteBarn(id);
    barns = await _isarService.barnRepo.getAllBarns();
    notifyListeners();
  }

  // ── Cycle Management ─────────────────────────────────────────────────

  /// بدء دورة جديدة بعنابر متعددة
  Future<void> startNewCycle({
    required List<int> barnIds,
    required List<int> birdCounts,
    required int breedIndex,
    required double initialWeightGrams,
    double broodingZoneLength = 0,
    double broodingZoneDistanceFromDoor = 0,
    String broodingSensorIds = '',
    String broodingHeaterIds = '',
  }) async {
    if (activeCycle != null) {
      await _isarService.ventCycleRepo.endCycle(activeCycle!.id);
    }

    final cycle = VentilationCycle.create(
      barnIdList: barnIds,
      birdCountList: birdCounts,
      breedIndex: breedIndex,
      initialWeightGrams: initialWeightGrams,
      startDate: DateTime.now(),
      broodingZoneLength: broodingZoneLength,
      broodingZoneDistanceFromDoor: broodingZoneDistanceFromDoor,
      broodingSensorIds: broodingSensorIds,
      broodingHeaterIds: broodingHeaterIds,
    );

    await _isarService.ventCycleRepo.addCycle(cycle);

    await loadAll();
  }

  Future<void> endActiveCycle() async {
    if (activeCycle == null) return;
    await _isarService.ventCycleRepo.endCycle(activeCycle!.id);
    activeCycle = null;
    activeBarns = [];
    cycleTemps = [];
    todayAnalysis = null;
    notifyListeners();
  }

  Future<void> deleteActiveCycle() async {
    if (activeCycle == null) return;
    await _isarService.ventCycleRepo.deleteCycleWithData(activeCycle!.id);
    activeCycle = null;
    activeBarns = [];
    cycleTemps = [];
    todayAnalysis = null;
    notifyListeners();
  }

  /// تمديد الدورة النشطة بأيام إضافية
  Future<void> extendActiveCycle(int additionalDays) async {
    if (activeCycle == null) return;
    await _isarService.ventCycleRepo.extendCycle(activeCycle!.id, additionalDays);
    activeCycle = await _isarService.ventCycleRepo.getCycleById(activeCycle!.id);
    notifyListeners();
  }

  // ── Day Data ─────────────────────────────────────────────────────────

  /// حفظ بيانات يوم كامل (إضافة أو تحديث)
  Future<void> saveDayData({
    required int day,
    required double maxTemp,
    required double minTemp,
    required double humidity,
    List<double> actualTempReadings = const [],
    List<double> actualHumidityReadings = const [],
    int actualExhaustsDay = 0,
    double actualDutyDay = 100,
    int actualExhaustsNight = 0,
    double actualDutyNight = 100,
    String? notes,
    double? averageWeightGrams,
  }) async {
    if (activeCycle == null) return;

    final data = CycleDayTemp.create(
      cycleId: activeCycle!.id,
      dayNumber: day,
      maxOutsideTemp: maxTemp,
      minOutsideTemp: minTemp,
      humidity: humidity,
      actualExhaustsRunningDay: actualExhaustsDay,
      actualDutyPercentDay: actualDutyDay,
      actualExhaustsRunningNight: actualExhaustsNight,
      actualDutyPercentNight: actualDutyNight,
      notes: notes,
      averageWeightGrams: averageWeightGrams,
    )
      ..setTempReadings(actualTempReadings)
      ..setHumidityReadings(actualHumidityReadings);

    await _isarService.ventCycleRepo.saveDayData(data);
    cycleTemps = await _isarService.ventCycleRepo.getTempsForCycle(activeCycle!.id);
    _analyzeToday();
    notifyListeners();
  }

  // ── Analysis ─────────────────────────────────────────────────────────

  void _analyzeToday() {
    if (activeCycle == null || activeBarns.isEmpty) {
      todayAnalysis = null;
      return;
    }
    final currentDay = activeCycle!.currentDay;
    final temp = _tempForDay(currentDay);
    if (temp == null) { todayAnalysis = null; return; }

    todayAnalysis = _analyzeDay(
      barn: activeBarns.first,
      day: currentDay,
      dayData: temp,
      birdCount: activeCycle!.birdCountForBarn(0),
    );
  }

  DayAnalysis _analyzeDay({
    required BarnData barn,
    required int day,
    required CycleDayTemp dayData,
    required int birdCount,
  }) {
    final breed = BreedType.values[activeCycle!.breedIndex
        .clamp(0, BreedType.values.length - 1)];
    return VentilationAdvisor.analyzeDay(
      barn: barn,
      dayNumber: day,
      maxOutsideTemp: dayData.maxOutsideTemp,
      minOutsideTemp: dayData.minOutsideTemp,
      birdCount: birdCount,
      initialWeightGrams: activeCycle!.initialWeightGrams,
      breed: breed,
      humidity: dayData.humidity,
      actualTempReadings: dayData.actualTempReadingList,
      actualHumidityReadings: dayData.actualHumidityReadingList,
      actualExhaustsDay: dayData.actualExhaustsRunningDay,
      actualDutyDay: dayData.actualDutyPercentDay,
      actualExhaustsNight: dayData.actualExhaustsRunningNight,
      actualDutyNight: dayData.actualDutyPercentNight,
      averageWeightGrams: dayData.averageWeightGrams,
    );
  }

  /// تحليل يوم محدد لعنبر محدد
  DayAnalysis? analyzeSpecificDay(int day, {int barnIndex = 0, double? customInsideTemp}) {
    if (activeCycle == null || activeBarns.isEmpty) return null;
    if (barnIndex >= activeBarns.length) return null;
    final temp = _tempForDay(day);
    if (temp == null) return null;
    
    final breed = BreedType.values[activeCycle!.breedIndex.clamp(0, BreedType.values.length - 1)];
    
    return VentilationAdvisor.analyzeDay(
      barn: activeBarns[barnIndex],
      dayNumber: day,
      maxOutsideTemp: temp.maxOutsideTemp,
      minOutsideTemp: temp.minOutsideTemp,
      birdCount: activeCycle!.birdCountForBarn(barnIndex),
      initialWeightGrams: activeCycle!.initialWeightGrams,
      breed: breed,
      humidity: temp.humidity,
      actualTempReadings: customInsideTemp != null ? [customInsideTemp] : temp.actualTempReadingList,
      actualHumidityReadings: temp.actualHumidityReadingList,
      actualExhaustsDay: temp.actualExhaustsRunningDay,
      actualDutyDay: temp.actualDutyPercentDay,
      actualExhaustsNight: temp.actualExhaustsRunningNight,
      actualDutyNight: temp.actualDutyPercentNight,
      averageWeightGrams: temp.averageWeightGrams,
    );
  }

  /// تحليل يوم محدد لكل العنابر
  List<DayAnalysis> analyzeSpecificDayAllBarns(int day) {
    if (activeCycle == null || activeBarns.isEmpty) return [];
    final temp = _tempForDay(day);
    if (temp == null) return [];
    final results = <DayAnalysis>[];
    for (int i = 0; i < activeBarns.length; i++) {
      results.add(_analyzeDay(
        barn: activeBarns[i],
        day: day,
        dayData: temp,
        birdCount: activeCycle!.birdCountForBarn(i),
      ));
    }
    return results;
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  CycleDayTemp? _tempForDay(int day) {
    try {
      return cycleTemps.firstWhere((t) => t.dayNumber == day);
    } catch (_) {
      return null;
    }
  }

  /// إرجاع بيانات اليوم
  CycleDayTemp? getDayData(int day) => _tempForDay(day);

  /// هل يوم معين لديه بيانات؟
  bool hasDayData(int day) => _tempForDay(day) != null;

  /// آخر يوم تم إدخال بياناته
  int get lastEnteredDay {
    if (cycleTemps.isEmpty) return 0;
    return cycleTemps.map((t) => t.dayNumber).reduce((a, b) => a > b ? a : b);
  }

  /// اليوم التالي الذي يحتاج إدخال
  int get nextDayNeedingInput {
    final last = lastEnteredDay;
    if (activeCycle == null) return 1;
    return (last + 1).clamp(1, activeCycle!.totalDays);
  }

  BreedType? get activeBreed {
    if (activeCycle == null) return null;
    return BreedType.values[
        activeCycle!.breedIndex.clamp(0, BreedType.values.length - 1)];
  }
}
