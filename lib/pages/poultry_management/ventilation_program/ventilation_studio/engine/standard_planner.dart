// standard_planner.dart
// المخطّط القياسي لإعدادات الشركة المثالية (Aviagen/Cobb) + خطة الـ 24 ساعة

import 'dart:math' as math;
import '../../models/barn_data.dart';
import '../../ventilation_calculator/ventilation_math.dart';
import 'barn_layout.dart';
import 'bird_model.dart';
import 'diurnal_weather.dart';
import 'lumped_solver.dart';
import 'materials.dart';
import 'scenario.dart';

class StandardPlan {
  final VentScenario scenario;
  final List<String> rationale;

  const StandardPlan({required this.scenario, required this.rationale});
}

class HourRow {
  final int hour;
  final WeatherHour weather;
  final VentScenario stdScenario;
  final LumpedResult stdResult;
  final VentScenario actScenario;
  final LumpedResult actResult;

  const HourRow({
    required this.hour,
    required this.weather,
    required this.stdScenario,
    required this.stdResult,
    required this.actScenario,
    required this.actResult,
  });
}

class StandardPlanner {
  StandardPlanner._();

  static StandardPlan plan(
    BarnLayout layout,
    BirdState birds,
    WeatherHour weather,
  ) {
    final rationale = <String>[];
    final nFans = layout.fans.length;
    final nWins = layout.windows.length;
    final domFrac = layout.domainFraction;
    final domGEnv = layout.gEnv * domFrac;
    final rho = PhysicsConstants.airDensity(weather.tOut);
    const cp = PhysicsConstants.cpAir;

    rationale.add(
      'التهوية الدنيا (Aviagen 2018) = ${birds.birdCount} طائر × ${birds.minVentPerBird.toStringAsFixed(3)} = ${birds.minVentCmh.toStringAsFixed(0)} م³/س',
    );

    if (layout.barnType == BarnType.open) {
      return _planOpenBarn(layout, birds, weather, rationale);
    }

    // 1. التدفق المطلوب لإزالة الحرارة
    final tLim = birds.targetTemp + 1.0;
    final dtLim = tLim - weather.tOut;
    final qBirdsW = birds.sensibleHeatWatts(birds.targetTemp);
    final qSolarW = layout.roofSpec.uValue *
        layout.roofArea *
        domFrac *
        layout.roofSpec.solarAbsorptance *
        weather.solar /
        17.0;

    final double qReq;
    if (dtLim <= 0.3) {
      qReq = layout.totalFanCapacityCmh;
    } else {
      final heatToRemove = math.max(0.0, qBirdsW + qSolarW - domGEnv * (tLim - weather.tOut));
      qReq = (heatToRemove / (rho * cp * dtLim)) * 3600.0;
    }

    final qNeed = math.max(birds.minVentCmh, qReq)
        .clamp(0.0, math.max(birds.minVentCmh, layout.totalFanCapacityCmh))
        .toDouble();

    if (nFans == 0) {
      final angles = List<double>.filled(nWins, 30.0);
      final sc = VentScenario(
        fanOn: const [],
        timerEnabled: false,
        timerOnSec: 60,
        timerCycleSec: 300,
        windowOpen: angles.map(VentScenario.angleToOpenPercent).toList(),
        windowAngleDeg: angles,
        tunnelInletOpen: false,
        padWaterOn: false,
        heaterMode: HeaterMode.thermostat,
        heatersOnCount: layout.heaters.length,
        heaterSetpoint: birds.targetTemp,
        circFansOn: layout.circFans.isNotEmpty,
        windSpeed: weather.wind,
        modeLabel: 'تهوية طبيعية',
        rationale: rationale,
      );
      _appendHeatingAlert(layout, birds, weather, sc, rationale);
      return StandardPlan(scenario: sc, rationale: rationale);
    }

    // سعة الشفاط عند الضغط التشغيلي (~0.85 عند 22 Pa)
    final effCap0AtDP = math.max(100.0, layout.fans.first.capacityCmh * layout.fanEfficiency * 0.85);
    final avgCapAtDP = math.max(100.0, (layout.totalFanCapacityCmh / nFans) * 0.85);
    final crossArea = math.max(1.0, layout.width * layout.height);

    // 2. التهوية النفقية
    final canTunnel = layout.fanPlacement != FanPlacement.sideWalls &&
        birds.day >= 14 &&
        (weather.tOut > birds.targetTemp + 2.0 || (qNeed / (crossArea * 3600.0)) > 1.0);

    if (canTunnel) {
      final qTarget = math.max(qNeed, birds.idealAirSpeed * crossArea * 3600.0);
      int count = (qTarget / avgCapAtDP).ceil().clamp(1, nFans);
      final fanOn = List<bool>.generate(nFans, (i) => i < count);
      final angles = List<double>.filled(nWins, 0.0);
      bool tunnelInlet = true;

      if (!layout.hasCoolingPad) {
        for (int i = 0; i < nWins; i++) {
          if (layout.windows[i].centerX <= layout.length * 0.25) {
            angles[i] = 90.0;
          }
        }
        tunnelInlet = false;
      }

      bool padWaterOn = false;
      if (layout.hasCoolingPad && weather.tOut > 28.0 && weather.rhOut < 75.0) {
        final testSc = VentScenario(
          fanOn: List<bool>.filled(nFans, true),
          timerEnabled: false,
          timerOnSec: 300,
          timerCycleSec: 300,
          windowOpen: angles.map(VentScenario.angleToOpenPercent).toList(),
          windowAngleDeg: angles,
          tunnelInletOpen: tunnelInlet,
          padWaterOn: false,
          heaterMode: HeaterMode.off,
          heatersOnCount: 0,
          heaterSetpoint: birds.targetTemp,
          circFansOn: false,
          windSpeed: weather.wind,
        );
        final dryRes = LumpedSolver.solve(layout, birds, weather, testSc);
        if (dryRes.ti > birds.targetTemp + 2.0) {
          padWaterOn = true;
          count = nFans;
          for (int i = 0; i < nFans; i++) {
            fanOn[i] = true;
          }
        }
      }

      final estSpeed = (count * avgCapAtDP / 3600.0) / crossArea;
      rationale.add(
        'وضع نفقي (Tunnel): تشغيل $count شفاط للوصول إلى سرعة هواء ${estSpeed.toStringAsFixed(2)} م/ث',
      );

      final sc = VentScenario(
        fanOn: fanOn,
        timerEnabled: false,
        timerOnSec: 300,
        timerCycleSec: 300,
        windowOpen: angles.map(VentScenario.angleToOpenPercent).toList(),
        windowAngleDeg: angles,
        tunnelInletOpen: tunnelInlet,
        padWaterOn: padWaterOn,
        heaterMode: HeaterMode.thermostat,
        heatersOnCount: layout.heaters.length,
        heaterSetpoint: birds.targetTemp,
        circFansOn: false,
        windSpeed: weather.wind,
        modeLabel: 'تهوية نفقية (Tunnel)',
        rationale: rationale,
      );

      if (padWaterOn) {
        final res = LumpedSolver.solve(layout, birds, weather, sc);
        rationale.add('خلايا التبريد: الهواء يدخل عند ${res.tPad.toStringAsFixed(1)}°C');
      }
      return StandardPlan(scenario: sc, rationale: rationale);
    }

    // 3 & 4. التهوية الدنيا (دورة 300 ث بحد أدنى 30 ث) أو الانتقالية
    int runningCount;
    bool timerEnabled = false;
    double onSec = 300.0;
    const double cycleSec = 300.0;

    if (qNeed <= effCap0AtDP || qNeed <= 1.05 * birds.minVentCmh) {
      runningCount = 1;
      double duty = (qNeed / effCap0AtDP).clamp(0.10, 1.0);
      if (duty > 0.85 && nFans >= 2) {
        runningCount = 2;
        duty = (qNeed / (2.0 * effCap0AtDP)).clamp(0.10, 1.0);
      }
      if (duty < 0.98) {
        timerEnabled = true;
        onSec = (duty * cycleSec).clamp(30.0, 300.0);
        rationale.add(
          'تايمر قياسي (دورة 5 دقائق): ${onSec.toStringAsFixed(0)} ث تشغيل / ${(cycleSec - onSec).toStringAsFixed(0)} ث إيقاف',
        );
      }
    } else {
      final rec = VentilationMath.calcRecommendedExhausts(
        requiredVent: qNeed,
        exhaustCapacity: avgCapAtDP / layout.fanEfficiency,
        efficiency: layout.fanEfficiency * 100.0,
        maxExhausts: nFans,
      );
      runningCount = rec.$1.clamp(1, nFans);
      final duty = rec.$2 / 100.0;
      if (duty < 0.98) {
        timerEnabled = true;
        onSec = (duty * cycleSec).clamp(30.0, 300.0);
        rationale.add(
          'تشغيل $runningCount شفاط (الأخير بتايمر ${onSec.toStringAsFixed(0)} / 300 ث)',
        );
      }
    }

    final fanOn = List<bool>.generate(nFans, (i) => i < runningCount);
    final qOnAtDPM3s = fanOn
            .asMap()
            .entries
            .where((e) => e.value)
            .fold(0.0, (s, e) => s + layout.fans[e.key].capacityCmh * layout.fanEfficiency * 0.85) /
        3600.0;

    // 5. حساب فتحات الشبابيك بالزاوية والـ سم (§2 #7 & §3.2)
    final dpTarget = (17.5 + (layout.width - 10.0) * 0.8).clamp(17.5, 30.0);
    final aReq = math.max(
      0.0,
      (qOnAtDPM3s / (0.62 * math.sqrt(2.0 * dpTarget / rho))) - layout.leakArea,
    );

    final angles = List<double>.filled(nWins, 0.0);
    if (nWins > 0 && aReq > 0) {
      final allowed = <int>[];
      for (int i = 0; i < nWins; i++) {
        final w = layout.windows[i];
        if (!layout.broodingActive || (w.centerX >= layout.domainX0 && w.centerX <= layout.domainX1)) {
          allowed.add(i);
        }
      }
      if (allowed.isEmpty) {
        for (int i = 0; i < nWins; i++) {
          allowed.add(i);
        }
      }

      final leftIdx = allowed.where((i) => layout.windows[i].side == WallSide.left).toList();
      final rightIdx = allowed.where((i) => layout.windows[i].side == WallSide.right).toList();
      final interleaved = <int>[];
      final maxLen = math.max(leftIdx.length, rightIdx.length);
      for (int i = 0; i < maxLen; i++) {
        if (i < leftIdx.length) interleaved.add(leftIdx[i]);
        if (i < rightIdx.length) interleaved.add(rightIdx[i]);
      }

      int k = interleaved.length;
      final winW = layout.windows[interleaved.first].width;
      final winH = layout.windows[interleaved.first].height;
      const double minOpenM = 0.04; // 4 سم كحد أدنى لمنع اختناق التيار

      while (k > 2 && (aReq / (k * winW)) < minOpenM) {
        k = math.max(2, (k / 2).floor());
      }
      if (k > 1 && (aReq / (k * winW)) < minOpenM && interleaved.length == 1) {
        k = 1;
      }

      final hEff = (aReq / math.max(0.01, k * winW)).clamp(minOpenM, winH);
      final angleDeg = (math.asin((hEff / math.max(0.05, winH)).clamp(0.0, 1.0)) * 180.0 / math.pi)
          .clamp(5.0, 90.0);

      final step = interleaved.length / k;
      for (int i = 0; i < k; i++) {
        final idx = interleaved[(i * step).floor().clamp(0, interleaved.length - 1)];
        angles[idx] = angleDeg;
      }

      final vJet = math.sqrt(2.0 * dpTarget / rho);
      rationale.add(
        'فتح $k شباك بزاوية ${angleDeg.toStringAsFixed(0)}° (${(hEff * 100).toStringAsFixed(1)} سم) ⇒ ضغط ${dpTarget.toStringAsFixed(0)} Pa ⇒ سرعة دخول ${vJet.toStringAsFixed(1)} م/ث',
      );
    }

    final sc = VentScenario(
      fanOn: fanOn,
      timerEnabled: timerEnabled,
      timerOnSec: onSec,
      timerCycleSec: cycleSec,
      windowOpen: angles.map(VentScenario.angleToOpenPercent).toList(),
      windowAngleDeg: angles,
      tunnelInletOpen: false,
      padWaterOn: false,
      heaterMode: HeaterMode.thermostat,
      heatersOnCount: layout.heaters.length,
      heaterSetpoint: birds.targetTemp,
      circFansOn: layout.circFans.isNotEmpty,
      windSpeed: weather.wind,
      modeLabel: timerEnabled ? 'تهوية دنيا (Minimum)' : 'تهوية انتقالية (Transitional)',
      rationale: rationale,
    );

    _appendHeatingAlert(layout, birds, weather, sc, rationale);
    return StandardPlan(scenario: sc, rationale: rationale);
  }

  static void _appendHeatingAlert(
    BarnLayout layout,
    BirdState birds,
    WeatherHour weather,
    VentScenario sc,
    List<String> rationale,
  ) {
    final res = LumpedSolver.solve(layout, birds, weather, sc);
    if (res.heatingDeficitKw > 0.5) {
      rationale.add(
        '⚠️ تحتاج تدفئة بقدرة ${res.requiredHeatKw.toStringAsFixed(1)} kW (حوالي ${(res.requiredHeatKw / 12.8).toStringAsFixed(1)} كجم غاز/ساعة) للوصول لـ ${birds.targetTemp.toStringAsFixed(1)}°C — الدفايات المسجلة داخل التحضين غير كافية (عجز ${res.heatingDeficitKw.toStringAsFixed(1)} kW).',
      );
    } else if (res.requiredHeatKw > 0.5) {
      rationale.add(
        '🔥 التدفئة المطلوبة: ${res.requiredHeatKw.toStringAsFixed(1)} kW (${res.gasKgPerHour.toStringAsFixed(2)} كجم غاز/ساعة)',
      );
    }
  }

  static StandardPlan _planOpenBarn(
    BarnLayout layout,
    BirdState birds,
    WeatherHour weather,
    List<String> rationale,
  ) {
    final nFans = layout.fans.length;
    final nWins = layout.windows.length;

    VentScenario makeCurtain(double angleDeg, int fanCount) {
      final angles = List<double>.filled(nWins, angleDeg);
      return VentScenario(
        fanOn: List<bool>.generate(nFans, (i) => i < fanCount),
        timerEnabled: false,
        timerOnSec: 300,
        timerCycleSec: 300,
        windowOpen: angles.map(VentScenario.angleToOpenPercent).toList(),
        windowAngleDeg: angles,
        tunnelInletOpen: false,
        padWaterOn: false,
        heaterMode: HeaterMode.thermostat,
        heatersOnCount: layout.heaters.length,
        heaterSetpoint: birds.targetTemp,
        circFansOn: layout.circFans.isNotEmpty,
        windSpeed: weather.wind,
      );
    }

    double lo = 5.0;
    double hi = 90.0;
    for (int iter = 0; iter < 15; iter++) {
      final mid = 0.5 * (lo + hi);
      final res = LumpedSolver.solve(layout, birds, weather, makeCurtain(mid, 0));
      if (res.ti > birds.targetTemp) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final bestAngle = 0.5 * (lo + hi);
    var sc = makeCurtain(bestAngle, 0);
    var res = LumpedSolver.solve(layout, birds, weather, sc);

    int fansUsed = 0;
    if (bestAngle > 80.0 && res.ti > birds.targetTemp + 1.5 && nFans > 0) {
      for (int c = 1; c <= nFans; c++) {
        fansUsed = c;
        sc = makeCurtain(90.0, c);
        res = LumpedSolver.solve(layout, birds, weather, sc);
        if (res.ti <= birds.targetTemp + 1.0) break;
      }
      rationale.add('عنبر مفتوح: فتح الستائر 100% + تشغيل $fansUsed شفاط لتقليل الإجهاد الحراري');
    } else {
      rationale.add(
        'عنبر مفتوح: فتح الستائر بنسبة ${VentScenario.angleToOpenPercent(bestAngle).toStringAsFixed(0)}%',
      );
    }

    final finalSc = sc.copyWith(modeLabel: 'عنبر مفتوح', rationale: rationale);
    _appendHeatingAlert(layout, birds, weather, finalSc, rationale);
    return StandardPlan(scenario: finalSc, rationale: rationale);
  }

  /// توليد خطة 24 ساعة مقارنة بين القياسي والتشغيل الفعلي (نهار 7..18 / ليل)
  static List<HourRow> plan24h({
    required BarnLayout layout,
    required BirdState birds,
    required double tMax,
    required double tMin,
    required double rhMean,
    required double wind,
    required VentScenario actualDay,
    required VentScenario actualNight,
  }) {
    final hours = DiurnalWeather.build24Hours(
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
      wind: wind,
    );
    return hours.map((wh) {
      final stdPlan = plan(layout, birds, wh);
      final stdRes = LumpedSolver.solve(layout, birds, wh, stdPlan.scenario);
      final isDay = wh.hour >= 7 && wh.hour < 19;
      final actSc = isDay ? actualDay : actualNight;
      final actRes = LumpedSolver.solve(layout, birds, wh, actSc);
      return HourRow(
        hour: wh.hour,
        weather: wh,
        stdScenario: stdPlan.scenario,
        stdResult: stdRes,
        actScenario: actSc,
        actResult: actRes,
      );
    }).toList();
  }
}
