// lumped_solver.dart
// المحلّل الكتلي (Lumped Thermal & Airflow Solver) لحساب التوازن الحراري والرطوبي والضغط
// يعتمد على هندسة الفتحات بالزاوية ومنحنى الشفاط ورقم أرخميدس ونقطة سقوط الهواء

import 'dart:math' as math;
import '../../models/barn_data.dart';
import 'barn_layout.dart';
import 'bird_model.dart';
import 'diurnal_weather.dart';
import 'materials.dart';
import 'psychrometrics.dart';
import 'scenario.dart';

enum JetStatus { ideal, earlyDrop, overshoot, stagnant }

class LumpedResult {
  final double ti; // الحرارة الداخلية المتزنة (°C)
  final double rhi; // الرطوبة الداخلية (%)
  final double tin; // حرارة الهواء الداخل بعد الخلط/التبريد (°C)
  final double tPad; // حرارة الهواء الخارج من خلايا التبريد (°C)
  final double wIn; // الرطوبة النوعية الداخلة
  final double wI; // الرطوبة النوعية الداخلية

  final double qAvgCmh; // التدفق المتوسط (م³/س)
  final double qOnCmh; // التدفق أثناء تشغيل التايمر (م³/س)
  final double deltaP; // فرق الضغط الساكن (Pa)
  final double vJet; // سرعة اندفاع الهواء من الفتحات (م/ث)
  final double throwM; // مدى رمية الهواء (م)
  final double archimedesNumber; // رقم أرخميدس للتيار الداخل
  final double dropPointM; // نقطة سقوط الهواء بالمتر من الجدار
  final JetStatus jetStatus; // تقييم مسار التيار
  final double openWindowAreaM2; // إجمالي مساحة الشبابيك المفتوحة (م²)
  final double avgWindowAngleDeg; // متوسط زاوية الفتح (°)
  final double avgWindowOpenCm; // متوسط فتحة الشباك بالسم

  final double ach; // مرات تغيير الهواء في الساعة
  final double exchangeMinutes; // زمن تبديل هواء العنبر (دقيقة)
  final double tunnelSpeed; // السرعة النفقية المتوسطة (م/ث)

  // تفصيل الأحمال الحرارية بالكيلوواط
  final double birdsSensibleKw;
  final double heatersKw;
  final double requiredHeatKw;
  final double heatingDeficitKw;
  final double solarKw;
  final double ventLossKw;
  final double envLossKw;
  final double padCoolingKw;

  final double gasKgPerHour;
  final double fanKw;
  final String modeLabel;
  final double kWPerDegree;

  final bool condensation;
  final double co2Ppm;
  final double nh3Ppm;

  const LumpedResult({
    required this.ti,
    required this.rhi,
    required this.tin,
    required this.tPad,
    required this.wIn,
    required this.wI,
    required this.qAvgCmh,
    required this.qOnCmh,
    required this.deltaP,
    required this.vJet,
    required this.throwM,
    required this.archimedesNumber,
    required this.dropPointM,
    required this.jetStatus,
    required this.openWindowAreaM2,
    required this.avgWindowAngleDeg,
    required this.avgWindowOpenCm,
    required this.ach,
    required this.exchangeMinutes,
    required this.tunnelSpeed,
    required this.birdsSensibleKw,
    required this.heatersKw,
    required this.requiredHeatKw,
    required this.heatingDeficitKw,
    required this.solarKw,
    required this.ventLossKw,
    required this.envLossKw,
    required this.padCoolingKw,
    required this.gasKgPerHour,
    required this.fanKw,
    required this.modeLabel,
    required this.kWPerDegree,
    required this.condensation,
    required this.co2Ppm,
    required this.nh3Ppm,
  });
}

class LumpedSolver {
  LumpedSolver._();

  static const double _cdOrifice = 0.62;

  static LumpedResult solve(
    BarnLayout layout,
    BirdState birds,
    WeatherHour weather,
    VentScenario scenario,
  ) {
    final f = layout.domainFraction;
    final domVol = math.max(10.0, layout.volume * f);
    final domGEnv = math.max(1.0, layout.gEnv * f);

    // الهيترات المتاحة داخل النطاق
    final domHeaters = layout.heaters
        .where((h) => !layout.broodingActive || (h.x >= layout.domainX0 && h.x <= layout.domainX1))
        .toList();

    // 1. هندسة مساحات الفتحات بالزاوية (§3.1)
    double aWin = 0.0;
    double aWinLeft = 0.0;
    double aWinRight = 0.0;
    double aWinInZone = 0.0;
    double sumHEff = 0.0;
    double sumAngle = 0.0;
    double avgWinHeight = 0.6;
    int openWinCount = 0;

    for (int i = 0; i < layout.windows.length; i++) {
      final w = layout.windows[i];
      final angleDeg = i < scenario.windowAngleDeg.length
          ? scenario.windowAngleDeg[i].clamp(0.0, 90.0)
          : (i < scenario.windowOpen.length
              ? VentScenario.openPercentToAngle(scenario.windowOpen[i])
              : 0.0);

      if (angleDeg > 0.5) {
        final thetaRad = angleDeg * math.pi / 180.0;
        final hEff = w.height * math.sin(thetaRad);
        final a = w.width * hEff;
        aWin += a;
        if (w.side == WallSide.left) aWinLeft += a;
        if (w.side == WallSide.right) aWinRight += a;
        if (!layout.broodingActive || (w.centerX >= layout.domainX0 && w.centerX <= layout.domainX1)) {
          aWinInZone += a;
        }
        sumHEff += hEff;
        sumAngle += angleDeg;
        avgWinHeight += w.height;
        openWinCount++;
      }
    }
    if (openWinCount > 0) avgWinHeight /= (openWinCount + 1);
    final avgHEff = openWinCount > 0 ? (sumHEff / openWinCount) : 0.05;
    final avgWindowAngleDeg = openWinCount > 0 ? (sumAngle / openWinCount) : 0.0;
    final avgWindowOpenCm = openWinCount > 0 ? (avgHEff * 100.0) : 0.0;

    final aPad = scenario.tunnelInletOpen ? layout.totalPadArea : 0.0;
    final aLeak = layout.leakArea;
    final aTot = aWin + aPad + aLeak;

    // 2. الشفاطات في طور التشغيل (ON) مع منحنى الضغط الساكن (§3.2)
    final runningIndices = <int>[];
    for (int i = 0; i < layout.fans.length; i++) {
      if (i < scenario.fanOn.length && scenario.fanOn[i]) {
        runningIndices.add(i);
      }
    }

    final rhoOut = PhysicsConstants.airDensity(weather.tOut);
    double deltaP = 0.0;
    double qFanOnM3s = 0.0;
    double qFanAvgM3s = 0.0;

    double fanFlowCmh(int idx, double dp) {
      final fan = layout.fans[idx];
      final speedPct = idx < scenario.fanSpeedPct.length ? scenario.fanSpeedPct[idx] : 100.0;
      final s = (speedPct / 100.0).clamp(0.2, 1.0);
      final ratio = (dp / 50.0).clamp(0.0, 2.0);
      final factor = math.max(0.08, 1.0 - 0.55 * math.pow(ratio, 1.3));
      return fan.capacityCmh * layout.fanEfficiency * s * factor;
    }

    if (runningIndices.isNotEmpty) {
      if (aTot <= 1e-6) {
        deltaP = 75.0;
      } else {
        double lo = 0.0;
        double hi = 75.0;
        for (int iter = 0; iter < 45; iter++) {
          final mid = 0.5 * (lo + hi);
          double qSumM3s = 0.0;
          for (final idx in runningIndices) {
            qSumM3s += fanFlowCmh(idx, mid) / 3600.0;
          }
          final qInlet = _cdOrifice * aTot * math.sqrt(2.0 * mid / rhoOut);
          if (qSumM3s > qInlet) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        deltaP = 0.5 * (lo + hi);
      }

      for (int k = 0; k < runningIndices.length; k++) {
        final idx = runningIndices[k];
        final q = fanFlowCmh(idx, deltaP) / 3600.0;
        qFanOnM3s += q;
        final isLast = k == runningIndices.length - 1;
        final duty = (isLast && scenario.timerEnabled) ? scenario.lastFanDuty : 1.0;
        qFanAvgM3s += q * duty;
      }
    }

    final vJet = runningIndices.isNotEmpty ? math.sqrt(2.0 * deltaP / rhoOut) : 0.0;

    // 3. التهوية الطبيعية + التكرار الحراري
    final hasNaturalPath = aWin > 0.01 || layout.barnType == BarnType.open;
    final achLeak = switch (layout.insulationLevel) {
      InsulationLevel.excellent => 0.25,
      InsulationLevel.average => 0.5,
      InsulationLevel.weak => 1.0,
    };

    double ti = birds.targetTemp;
    double qOnM3s = math.max(qFanOnM3s, 1e-4);
    double qAvgM3s = math.max(qFanAvgM3s, 1e-4);
    double tin = weather.tOut;
    double tPad = weather.tOut;
    double wIn = weather.wOut;
    double qHeat = 0.0;
    double neededHeatW = 0.0;
    double qBirds = 0.0;
    final qSolar = layout.roofSpec.uValue *
        layout.roofArea *
        f *
        layout.roofSpec.solarAbsorptance *
        weather.solar /
        17.0;

    final maxAvailHeatW = domHeaters.fold(0.0, (s, h) => s + h.powerW);
    final manualHeatW = domHeaters
        .take(scenario.heatersOnCount.clamp(0, domHeaters.length))
        .fold(0.0, (s, h) => s + h.powerW);

    for (int iter = 0; iter < 40; iter++) {
      double qNat = 0.0;
      if (hasNaturalPath && aWin > 0.005) {
        final cw = scenario.windPerpendicular ? 0.35 : 0.15;
        final bothSides = aWinLeft > 0.005 && aWinRight > 0.005;
        final qWind = bothSides
            ? cw * (aWin / 2.0) * scenario.windSpeed
            : 0.025 * aWin * scenario.windSpeed;
        final dT = math.max(0.0, ti - weather.tOut);
        final qStack = _cdOrifice *
            (aWin / 2.0) *
            math.sqrt(2.0 * PhysicsConstants.gravity * math.max(0.5, avgWinHeight) * dT / (ti + 273.15));
        qNat = math.sqrt(qWind * qWind + qStack * qStack);
      }

      if (runningIndices.isEmpty && aWin <= 0.005 && !scenario.tunnelInletOpen) {
        final qLeak = achLeak * domVol / 3600.0;
        qOnM3s = qLeak;
        qAvgM3s = qLeak;
      } else {
        qOnM3s = math.sqrt(qFanOnM3s * qFanOnM3s + qNat * qNat);
        qAvgM3s = math.sqrt(qFanAvgM3s * qFanAvgM3s + qNat * qNat);
        if (qAvgM3s < 1e-4) {
          final qLeak = achLeak * domVol / 3600.0;
          qOnM3s = qLeak;
          qAvgM3s = qLeak;
        }
      }

      // 4. حصة منطقة التحضين
      if (layout.broodingActive && runningIndices.isNotEmpty) {
        final denom = math.max(1e-6, aWin + aLeak + (scenario.tunnelInletOpen ? aPad : 0.0));
        final padInZone = scenario.tunnelInletOpen ? aPad * f : 0.0;
        final share = ((aWinInZone + aLeak * f + padInZone) / denom).clamp(0.05, 1.0);
        qOnM3s *= share;
        qAvgM3s *= share;
      }

      // 5. هواء الدخول وخلايا التبريد
      if (scenario.padWaterOn && scenario.tunnelInletOpen && layout.hasCoolingPad) {
        final avgThick = layout.pads.first.thicknessCm;
        final eta = avgThick <= 12.0 ? 0.70 : 0.80;
        final twb = Psychrometrics.wetBulbTemp(weather.tOut, weather.rhOut);
        tPad = weather.tOut - eta * math.max(0.0, weather.tOut - twb);
        final faceSpeed = avgThick <= 12.0 ? 1.25 : 1.80;
        final maxPadFlow = layout.totalPadArea * faceSpeed;
        final fPad = (maxPadFlow / math.max(1e-6, qOnM3s)).clamp(0.0, 1.0);
        tin = fPad * tPad + (1.0 - fPad) * weather.tOut;
        wIn = weather.wOut +
            fPad * PhysicsConstants.cpAir * math.max(0.0, weather.tOut - tPad) / PhysicsConstants.hfgWater;
      } else {
        tPad = weather.tOut;
        tin = weather.tOut;
        wIn = weather.wOut;
      }

      // 6. اتزان الطاقة
      final rhoIn = PhysicsConstants.airDensity(tin);
      final gVent = rhoIn * PhysicsConstants.cpAir * qAvgM3s;
      qBirds = birds.sensibleHeatWatts(ti);

      final setpoint = scenario.heaterMode == HeaterMode.thermostat
          ? scenario.heaterSetpoint
          : birds.targetTemp;
      neededHeatW = math.max(
        0.0,
        (gVent + domGEnv) * setpoint - (gVent * tin + domGEnv * weather.tOut + qBirds + qSolar),
      );

      switch (scenario.heaterMode) {
        case HeaterMode.off:
          qHeat = 0.0;
          break;
        case HeaterMode.manual:
          qHeat = manualHeatW;
          break;
        case HeaterMode.thermostat:
          qHeat = neededHeatW.clamp(0.0, maxAvailHeatW);
          break;
      }

      final tiNew = (gVent * tin + domGEnv * weather.tOut + qBirds + qHeat + qSolar) /
          math.max(1.0, gVent + domGEnv);
      ti = 0.5 * ti + 0.5 * tiNew;
    }

    // 7. رقم أرخميدس ورمية الهواء ونقطة السقوط (§3.3)
    final W = layout.width;
    final dTJet = math.max(0.5, ti - weather.tOut);
    final ar = (PhysicsConstants.gravity * math.max(0.02, avgHEff) * dTJet) /
        ((ti + 273.15) * math.max(0.25, vJet * vJet));

    double throwM;
    double dropPointM;
    JetStatus jetStatus;
    if (runningIndices.isEmpty || aWin <= 0.005) {
      throwM = 0.0;
      dropPointM = 0.0;
      jetStatus = JetStatus.stagnant;
    } else {
      throwM = math.min(
        W,
        0.55 * vJet * math.sqrt(math.max(0.02, avgHEff) / (0.012 + ar)),
      );
      if (ar > 0.022 || throwM < 0.45 * W) {
        jetStatus = JetStatus.earlyDrop;
        dropPointM = throwM.clamp(0.8, 0.90 * W);
      } else if (throwM > 0.85 * W || deltaP > 35.0) {
        jetStatus = JetStatus.overshoot;
        final bothSides = aWinLeft > 0.005 && aWinRight > 0.005;
        dropPointM = bothSides ? (W * 0.5) : (W * 0.85);
      } else {
        jetStatus = JetStatus.ideal;
        dropPointM = W * 0.5;
      }
    }

    // 8. جودة الهواء والرطوبة
    final rhoI = PhysicsConstants.airDensity(ti);
    final qHeatKw = qHeat / 1000.0;
    final requiredHeatKw = neededHeatW / 1000.0;
    final heatingDeficitKw = math.max(0.0, requiredHeatKw - qHeatKw);

    final isDirectGas = layout.heaterType == HeaterType.directGas;
    final heaterMoisture = isDirectGas ? (0.16 / 3600.0) * qHeatKw : 0.0;
    final mWater = birds.moistureProductionKgPerSec(ti) + heaterMoisture;
    final wI = wIn + mWater / math.max(1e-4, rhoI * qAvgM3s);
    final rawRh = Psychrometrics.relativeHumidity(wI, ti);
    final condensation = rawRh >= 99.5;
    final rhi = rawRh.clamp(10.0, 100.0);

    final qAvgCmh = qAvgM3s * 3600.0;
    final qOnCmh = qOnM3s * 3600.0;

    final heaterCo2 = isDirectGas ? 0.1 * qHeatKw : 0.0;
    final co2Ppm = 420.0 +
        ((birds.co2ProductionM3PerHour(ti) + heaterCo2) / math.max(1.0, qAvgCmh)) * 1e6;

    final nh3Base = (2.0 + 0.35 * birds.day).clamp(2.0, 15.0);
    final nh3Ppm = nh3Base *
        (1.0 + math.max(0.0, rhi - 60.0) / 20.0) *
        (birds.minVentCmh / math.max(1.0, qAvgCmh)).clamp(0.5, 4.0);

    // 9. المخرجات المشتقة
    final ach = qAvgCmh / domVol;
    final exchangeMinutes = 60.0 / math.max(0.01, ach);
    final crossArea = math.max(1.0, layout.width * layout.height * 0.9);
    final tunnelSpeed = qOnM3s / crossArea;

    final rhoFinal = PhysicsConstants.airDensity(tin);
    final gVentFinal = rhoFinal * PhysicsConstants.cpAir * qAvgM3s;
    final ventLossKw = gVentFinal * (ti - tin) / 1000.0;
    final envLossKw = domGEnv * (ti - weather.tOut) / 1000.0;
    final padCoolingKw = gVentFinal * math.max(0.0, weather.tOut - tin) / 1000.0;

    final gasKgPerHour = layout.heaterType == HeaterType.electric ? 0.0 : qHeatKw / 12.8;
    double fanKw = 0.0;
    for (int k = 0; k < runningIndices.length; k++) {
      final idx = runningIndices[k];
      final fan = layout.fans[idx];
      final speedPct = idx < scenario.fanSpeedPct.length ? scenario.fanSpeedPct[idx] : 100.0;
      final s = (speedPct / 100.0).clamp(0.2, 1.0);
      final isLast = k == runningIndices.length - 1;
      final duty = (isLast && scenario.timerEnabled) ? scenario.lastFanDuty : 1.0;
      fanKw += (fan.capacityCmh / 35000.0) * 1.1 * (s * s * math.sqrt(s)) * duty;
    }

    final hasEndFanRunning = runningIndices.any((i) => layout.fans[i].wall == WallSide.end);
    String modeLabel;
    if (runningIndices.isEmpty) {
      modeLabel = 'تهوية طبيعية';
    } else if ((hasEndFanRunning && scenario.tunnelInletOpen) || tunnelSpeed >= 1.0) {
      modeLabel = 'تهوية نفقية (Tunnel)';
    } else if (scenario.timerEnabled || qAvgCmh <= 1.2 * birds.minVentCmh) {
      modeLabel = 'تهوية دنيا (Minimum)';
    } else {
      modeLabel = 'تهوية انتقالية (Transitional)';
    }

    final kwPerDegree = (gVentFinal + domGEnv) / 1000.0;

    return LumpedResult(
      ti: ti,
      rhi: rhi,
      tin: tin,
      tPad: tPad,
      wIn: wIn,
      wI: wI,
      qAvgCmh: qAvgCmh,
      qOnCmh: qOnCmh,
      deltaP: deltaP,
      vJet: vJet,
      throwM: throwM,
      archimedesNumber: ar,
      dropPointM: dropPointM,
      jetStatus: jetStatus,
      openWindowAreaM2: aWin,
      avgWindowAngleDeg: avgWindowAngleDeg,
      avgWindowOpenCm: avgWindowOpenCm,
      ach: ach,
      exchangeMinutes: exchangeMinutes,
      tunnelSpeed: tunnelSpeed,
      birdsSensibleKw: qBirds / 1000.0,
      heatersKw: qHeatKw,
      requiredHeatKw: requiredHeatKw,
      heatingDeficitKw: heatingDeficitKw,
      solarKw: qSolar / 1000.0,
      ventLossKw: ventLossKw,
      envLossKw: envLossKw,
      padCoolingKw: padCoolingKw,
      gasKgPerHour: gasKgPerHour,
      fanKw: fanKw,
      modeLabel: modeLabel,
      kWPerDegree: kwPerDegree,
      condensation: condensation,
      co2Ppm: co2Ppm,
      nh3Ppm: nh3Ppm,
    );
  }
}
