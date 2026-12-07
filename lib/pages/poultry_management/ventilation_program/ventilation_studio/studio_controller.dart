// studio_controller.dart
// وحدة التحكم الرئيسية لاستوديو التهوية الذكي (تحكم فردي + زوايا الشبابيك + تحديث فوري للخطة)

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../controllers/ventilation_controller.dart';
import '../models/barn_data.dart';
import '../models/cycle_day_temp.dart';
import '../models/ventilation_cycle.dart';
import 'engine/barn_layout.dart';
import 'engine/bird_model.dart';
import 'engine/climate_engine.dart';
import 'engine/diurnal_weather.dart';
import 'engine/scenario.dart';
import 'engine/standard_planner.dart';
import 'studio_storage.dart';

enum StudioTab { standard, actual, compare, plan }

enum StudioViewMode { plan2d, section, view3d }

enum StudioLayer { temp, effective, speed, humidity, deadZones }

class StudioController extends ChangeNotifier {
  final BarnData barn;
  final VentilationCycle? cycle;
  final int barnIndex;
  final CycleDayTemp? initialDayData;
  final VentilationController? parentController;

  late BarnLayout layout;
  late BirdState birds;

  int day;
  int birdCountOverride;
  double? manualWeightG;
  double? broodingLengthOverride;
  double? broodingDistOverride;

  int hour;
  double tMax;
  double tMin;
  double rhMean;
  double range;
  double wind;
  bool tMinEstimated;

  StudioTab tab;
  StudioViewMode view;
  StudioLayer layer;
  bool showAir = true;
  bool showBirds = true;
  double sectionX = 0.0;

  late VentScenario _actualDay;
  late VentScenario _actualNight;

  late SimulationResult stdResult;
  late SimulationResult actResult;
  List<HourRow> planRows = const [];
  List<CompareItem> compareItems = const [];

  Timer? _debounce;
  bool isSaving = false;
  bool _disposed = false;

  StudioController({
    required this.barn,
    required this.cycle,
    required this.day,
    this.barnIndex = 0,
    this.initialDayData,
    this.parentController,
    StudioTab initialTab = StudioTab.standard,
    StudioLayer initialLayer = StudioLayer.effective,
    bool initialShowBirds = true,
  })  : birdCountOverride = (cycle != null && cycle.birdCountForBarn(barnIndex) > 0)
            ? cycle.birdCountForBarn(barnIndex)
            : 5000,
        manualWeightG = initialDayData?.averageWeightGrams,
        broodingLengthOverride = cycle?.broodingZoneLength,
        broodingDistOverride = cycle?.broodingZoneDistanceFromDoor,
        hour = DateTime.now().hour,
        tMax = initialDayData?.maxOutsideTemp ?? 28.0,
        tMin = initialDayData?.minOutsideTemp ?? 18.0,
        rhMean = initialDayData?.humidity ?? 55.0,
        range = 10.0,
        wind = 2.0,
        tMinEstimated = false,
        tab = initialTab,
        view = StudioViewMode.plan2d,
        layer = initialLayer,
        showBirds = initialShowBirds {
    if (initialDayData != null &&
        (initialDayData!.maxOutsideTemp - initialDayData!.minOutsideTemp).abs() < 0.05) {
      tMinEstimated = true;
      tMin = tMax - range;
    }

    _rebuildLayoutAndBirds();
    sectionX = (layout.domainX0 + layout.domainX1) * 0.5;

    final wDay = DiurnalWeather.atHour(
      hour: 14,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
      wind: wind,
    );
    final wNight = DiurnalWeather.atHour(
      hour: 5,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
      wind: wind,
    );

    _actualDay = _applyDayDataOverrides(
      StandardPlanner.plan(layout, birds, wDay).scenario,
      fansRunning: initialDayData?.actualExhaustsRunningDay ?? 0,
      dutyPercent: initialDayData?.actualDutyPercentDay ?? 100.0,
    );
    _actualNight = _applyDayDataOverrides(
      StandardPlanner.plan(layout, birds, wNight).scenario,
      fansRunning: initialDayData?.actualExhaustsRunningNight ?? 0,
      dutyPercent: initialDayData?.actualDutyPercentNight ?? 100.0,
    );

    _recomputeSync();
    _loadSavedScenarios();
  }

  void _rebuildLayoutAndBirds() {
    layout = BarnLayout.fromBarn(
      barn,
      cycle: cycle,
      day: day,
      broodingLengthOverride: broodingLengthOverride,
      broodingDistOverride: broodingDistOverride,
    );
    final breedIdx = (cycle?.breedIndex ?? 0).clamp(0, BreedType.values.length - 1);
    final breed = BreedType.values[breedIdx];
    birds = BirdState.of(
      breed,
      day,
      birdCountOverride,
      barn.farmingType,
      manualWeightG: manualWeightG,
    );
  }

  bool get isDayPeriod => hour >= 7 && hour < 19;

  VentScenario get activeActual => isDayPeriod ? _actualDay : _actualNight;

  set activeActual(VentScenario sc) {
    if (isDayPeriod) {
      _actualDay = sc;
    } else {
      _actualNight = sc;
    }
  }

  VentScenario _applyDayDataOverrides(
    VentScenario base, {
    required int fansRunning,
    required double dutyPercent,
  }) {
    if (fansRunning <= 0 || layout.fans.isEmpty) return base;
    final n = fansRunning.clamp(0, layout.fans.length);
    final fanOn = List<bool>.generate(layout.fans.length, (i) => i < n);
    final hasTimer = dutyPercent < 98.0;
    return base.copyWith(
      fanOn: fanOn,
      timerEnabled: hasTimer,
      timerOnSec: hasTimer ? (300.0 * (dutyPercent / 100.0)).clamp(15.0, 300.0) : 300.0,
      timerCycleSec: 300.0,
    );
  }

  Future<void> _loadSavedScenarios() async {
    final cId = cycle?.id ?? 0;
    final bId = barn.id;
    final savedDay = await StudioStorage.load(
      cycleId: cId,
      day: day,
      barnId: bId,
      isDayPeriod: true,
      fanCount: layout.fans.length,
      windowCount: layout.windows.length,
    );
    final savedNight = await StudioStorage.load(
      cycleId: cId,
      day: day,
      barnId: bId,
      isDayPeriod: false,
      fanCount: layout.fans.length,
      windowCount: layout.windows.length,
    );
    if (savedDay != null) _actualDay = savedDay;
    if (savedNight != null) _actualNight = savedNight;
    if ((savedDay != null || savedNight != null) && !_disposed) {
      _recomputeSync();
      notifyListeners();
    }
  }

  void _scheduleRecompute() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (_disposed) return;
      _recomputeSync();
      notifyListeners();
    });
  }

  void _recomputeSync() {
    final wh = DiurnalWeather.atHour(
      hour: hour,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
      wind: wind,
    );
    final stdPlan = StandardPlanner.plan(layout, birds, wh);
    stdResult = ClimateEngine.simulate(
      layout: layout,
      birds: birds,
      weather: wh,
      scenario: stdPlan.scenario,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
    );
    actResult = ClimateEngine.simulate(
      layout: layout,
      birds: birds,
      weather: wh,
      scenario: activeActual,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
    );
    compareItems = ClimateEngine.compare(
      birds: birds,
      std: stdResult,
      act: actResult,
    );
    _recomputePlan24h();
  }

  void _recomputePlan24h() {
    planRows = StandardPlanner.plan24h(
      layout: layout,
      birds: birds,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
      wind: wind,
      actualDay: _actualDay,
      actualNight: _actualNight,
    );
  }

  // ── تعديل سريع للدورة/التحضين ──
  void updateQuickParams({
    int? newDay,
    double? newWeightG,
    int? newBirdCount,
    double? newBroodingLength,
    double? newBroodingDist,
  }) {
    if (newDay != null) day = newDay.clamp(0, 60);
    if (newWeightG != null) {
      manualWeightG = newWeightG > 0 ? newWeightG : null;
    }
    if (newBirdCount != null && newBirdCount > 0) {
      birdCountOverride = newBirdCount;
    }
    if (newBroodingLength != null) broodingLengthOverride = newBroodingLength;
    if (newBroodingDist != null) broodingDistOverride = newBroodingDist;

    _rebuildLayoutAndBirds();
    sectionX = sectionX.clamp(layout.domainX0, layout.domainX1);
    _recomputeSync();
    notifyListeners();
  }

  // ── تغييرات الواجهة ──

  void setTab(StudioTab t) {
    tab = t;
    if (t == StudioTab.plan) {
      _recomputePlan24h();
    }
    notifyListeners();
  }

  void setView(StudioViewMode v) {
    view = v;
    notifyListeners();
  }

  void setLayer(StudioLayer l) {
    layer = l;
    notifyListeners();
  }

  void toggleAir() {
    showAir = !showAir;
    notifyListeners();
  }

  void toggleBirds() {
    showBirds = !showBirds;
    notifyListeners();
  }

  void setSectionX(double x) {
    sectionX = x.clamp(0.0, layout.length);
    notifyListeners();
  }

  void setHour(int h) {
    hour = h.clamp(0, 23);
    _scheduleRecompute();
    notifyListeners();
  }

  void setWeather({
    required double maxT,
    required double minT,
    required double rh,
    required double dayRange,
    required double windSpeed,
    bool estimatedMin = false,
  }) {
    tMax = maxT;
    tMin = minT;
    rhMean = rh.clamp(15.0, 98.0);
    range = dayRange.clamp(2.0, 25.0);
    wind = windSpeed.clamp(0.0, 15.0);
    tMinEstimated = estimatedMin;
    _actualDay = _actualDay.copyWith(windSpeed: wind);
    _actualNight = _actualNight.copyWith(windSpeed: wind);
    _recomputeSync();
    notifyListeners();
  }

  // ── تعديل التشغيل الفعلي (فردي ودفعي) ──

  void toggleFan(int fanIndex) {
    if (fanIndex < 0 || fanIndex >= layout.fans.length) return;
    final fans = List<bool>.from(activeActual.fanOn);
    fans[fanIndex] = !fans[fanIndex];
    final anyRunning = fans.any((e) => e);
    activeActual = activeActual.copyWith(
      fanOn: fans,
      timerEnabled: anyRunning ? activeActual.timerEnabled : false,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setFanSpeed(int fanIndex, double speedPct) {
    if (fanIndex < 0 || fanIndex >= layout.fans.length) return;
    final speeds = List<double>.from(activeActual.fanSpeedPct);
    speeds[fanIndex] = speedPct.clamp(20.0, 100.0);
    activeActual = activeActual.copyWith(fanSpeedPct: speeds);
    _scheduleRecompute();
    notifyListeners();
  }

  void setFanCount(int count) {
    final c = count.clamp(0, layout.fans.length);
    final fans = List<bool>.generate(layout.fans.length, (i) => i < c);
    activeActual = activeActual.copyWith(
      fanOn: fans,
      timerEnabled: c == 0 ? false : activeActual.timerEnabled,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setTimer({required bool enabled, double? onSec, double? cycleSec}) {
    final cyc = (cycleSec ?? activeActual.timerCycleSec).clamp(30.0, 600.0);
    final on = (onSec ?? activeActual.timerOnSec).clamp(10.0, cyc);
    activeActual = activeActual.copyWith(
      timerEnabled: enabled,
      timerOnSec: on,
      timerCycleSec: cyc,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setWindowAngle(int windowIndex, double angleDeg) {
    if (windowIndex < 0 || windowIndex >= layout.windows.length) return;
    final angles = List<double>.from(activeActual.windowAngleDeg);
    angles[windowIndex] = angleDeg.clamp(0.0, 90.0);
    activeActual = activeActual.copyWith(windowAngleDeg: angles);
    _scheduleRecompute();
    notifyListeners();
  }

  void setWindowsAngleBatch(List<int> indices, double angleDeg) {
    final angles = List<double>.from(activeActual.windowAngleDeg);
    final clamped = angleDeg.clamp(0.0, 90.0);
    for (final idx in indices) {
      if (idx >= 0 && idx < angles.length) {
        angles[idx] = clamped;
      }
    }
    activeActual = activeActual.copyWith(windowAngleDeg: angles);
    _scheduleRecompute();
    notifyListeners();
  }

  void setWindowOpeningCm(int windowIndex, double cm) {
    if (windowIndex < 0 || windowIndex >= layout.windows.length) return;
    final hM = math.max(0.05, layout.windows[windowIndex].height);
    final ratio = ((cm / 100.0) / hM).clamp(0.0, 1.0);
    final deg = (math.asin(ratio) * 180.0 / math.pi).clamp(0.0, 90.0);
    setWindowAngle(windowIndex, deg);
  }

  void setWindowsEven(int count, double angleOrPercent, {bool broodingOnly = false, bool isAngle = true}) {
    final nWins = layout.windows.length;
    final angles = List<double>.filled(nWins, 0.0);
    final targetAngle = isAngle
        ? angleOrPercent.clamp(0.0, 90.0)
        : VentScenario.openPercentToAngle(angleOrPercent);

    if (nWins > 0 && count > 0) {
      final allowed = <int>[];
      for (int i = 0; i < nWins; i++) {
        final w = layout.windows[i];
        if (!broodingOnly ||
            !layout.broodingActive ||
            (w.centerX >= layout.domainX0 && w.centerX <= layout.domainX1)) {
          allowed.add(i);
        }
      }
      if (allowed.isNotEmpty) {
        final left = allowed.where((i) => layout.windows[i].side == WallSide.left).toList();
        final right = allowed.where((i) => layout.windows[i].side == WallSide.right).toList();
        final interleaved = <int>[];
        final maxLen = math.max(left.length, right.length);
        for (int i = 0; i < maxLen; i++) {
          if (i < left.length) interleaved.add(left[i]);
          if (i < right.length) interleaved.add(right[i]);
        }
        final k = count.clamp(0, interleaved.length);
        final step = interleaved.length / math.max(1, k);
        for (int i = 0; i < k; i++) {
          final idx = interleaved[(i * step).floor().clamp(0, interleaved.length - 1)];
          angles[idx] = targetAngle;
        }
      }
    }
    activeActual = activeActual.copyWith(windowAngleDeg: angles);
    _scheduleRecompute();
    notifyListeners();
  }

  void toggleWindow(int windowIndex) {
    if (windowIndex < 0 || windowIndex >= layout.windows.length) return;
    final cur = activeActual.windowAngleDeg[windowIndex];
    if (cur < 5.0) {
      setWindowAngle(windowIndex, 30.0);
    } else if (cur < 60.0) {
      setWindowAngle(windowIndex, 90.0);
    } else {
      setWindowAngle(windowIndex, 0.0);
    }
  }

  void setPad(bool on) {
    activeActual = activeActual.copyWith(
      padWaterOn: on,
      tunnelInletOpen: on ? true : activeActual.tunnelInletOpen,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setTunnelInlet(bool open) {
    activeActual = activeActual.copyWith(
      tunnelInletOpen: open,
      padWaterOn: open ? activeActual.padWaterOn : false,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setHeaterMode(HeaterMode mode, {int? count, double? setpoint}) {
    activeActual = activeActual.copyWith(
      heaterMode: mode,
      heatersOnCount: (count ?? activeActual.heatersOnCount).clamp(0, layout.heaters.length),
      heaterSetpoint: setpoint ?? activeActual.heaterSetpoint,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setCirc(bool on) {
    activeActual = activeActual.copyWith(circFansOn: on);
    _scheduleRecompute();
    notifyListeners();
  }

  void setCurtain(double percent) {
    final deg = VentScenario.openPercentToAngle(percent);
    activeActual = activeActual.copyWith(
      windowAngleDeg: List<double>.filled(layout.windows.length, deg),
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void setWind(double speed, {bool? perpendicular}) {
    wind = speed.clamp(0.0, 15.0);
    activeActual = activeActual.copyWith(
      windSpeed: wind,
      windPerpendicular: perpendicular ?? activeActual.windPerpendicular,
    );
    _scheduleRecompute();
    notifyListeners();
  }

  void copyStandardToActual() {
    activeActual = stdResult.scenario.copyWith();
    _recomputeSync();
    notifyListeners();
  }

  Future<bool> saveActual() async {
    isSaving = true;
    notifyListeners();
    try {
      await StudioStorage.save(
        cycleId: cycle?.id ?? 0,
        day: day,
        barnId: barn.id,
        isDayPeriod: isDayPeriod,
        scenario: activeActual,
      );

      final ctrl = parentController;
      if (ctrl != null && cycle != null) {
        final existing = ctrl.getDayData(day) ?? initialDayData;
        final curFans = activeActual.runningFanCount;
        final curDuty = activeActual.effectiveDutyPercent;

        await ctrl.saveDayData(
          day: day,
          maxTemp: tMax,
          minTemp: tMin,
          humidity: rhMean,
          actualTempReadings: existing?.actualTempReadingList ?? const [],
          actualHumidityReadings: existing?.actualHumidityReadingList ?? const [],
          actualExhaustsDay: isDayPeriod ? curFans : (existing?.actualExhaustsRunningDay ?? 0),
          actualDutyDay: isDayPeriod ? curDuty : (existing?.actualDutyPercentDay ?? 100.0),
          actualExhaustsNight: !isDayPeriod ? curFans : (existing?.actualExhaustsRunningNight ?? 0),
          actualDutyNight: !isDayPeriod ? curDuty : (existing?.actualDutyPercentNight ?? 100.0),
          notes: existing?.notes,
          averageWeightGrams: manualWeightG ?? existing?.averageWeightGrams,
        );
      }
      isSaving = false;
      if (!_disposed) notifyListeners();
      return true;
    } catch (_) {
      isSaving = false;
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
