// field_solver.dart
// محلّل المجال ثنائي الأبعاد (Potential Flow + Finite-Volume Thermal Field + Dead Zones)

import 'dart:math' as math;
import 'dart:typed_data';
import '../../models/barn_data.dart';
import '../../ventilation_calculator/thermal_math.dart';
import 'barn_layout.dart';
import 'bird_model.dart';
import 'diurnal_weather.dart';
import 'lumped_solver.dart';
import 'materials.dart';
import 'psychrometrics.dart';
import 'scenario.dart';

class ClimateField {
  final int nx;
  final int ny;
  final double x0;
  final double dx;
  final double dy;
  final Float64List t;
  final Float64List rh;
  final Float64List te;
  final Float64List vBird;
  final Float64List vx; // ON phase
  final Float64List vy; // ON phase
  final Float64List vxAvg; // time-averaged
  final Float64List vyAvg; // time-averaged
  final Uint8List draftMask; // 1 = تيار بارد هابط
  final Uint8List deadZoneMask; // 1 = منطقة ميتة (ركود)
  final double deadZonePercent;
  final double draftZonePercent;

  const ClimateField({
    required this.nx,
    required this.ny,
    required this.x0,
    required this.dx,
    required this.dy,
    required this.t,
    required this.rh,
    required this.te,
    required this.vBird,
    required this.vx,
    required this.vy,
    required this.vxAvg,
    required this.vyAvg,
    required this.draftMask,
    required this.deadZoneMask,
    required this.deadZonePercent,
    required this.draftZonePercent,
  });

  int idx(int i, int j) => j * nx + i;

  double cellCenterX(int i) => x0 + (i + 0.5) * dx;
  double cellCenterY(int j) => (j + 0.5) * dy;

  /// استيفاء خطي ثنائي للسرعة (vx, vy) عند (x, y) بالمتر
  (double vx, double vy) sampleVelocity(double x, double y, {bool averaged = false}) {
    final fx = ((x - x0) / dx - 0.5).clamp(0.0, nx - 1.0001);
    final fy = (y / dy - 0.5).clamp(0.0, ny - 1.0001);
    final i0 = fx.floor();
    final j0 = fy.floor();
    final i1 = math.min(i0 + 1, nx - 1);
    final j1 = math.min(j0 + 1, ny - 1);
    final tx = fx - i0;
    final ty = fy - j0;

    final arrX = averaged ? vxAvg : vx;
    final arrY = averaged ? vyAvg : vy;

    double lerp4(Float64List a) {
      final v00 = a[idx(i0, j0)];
      final v10 = a[idx(i1, j0)];
      final v01 = a[idx(i0, j1)];
      final v11 = a[idx(i1, j1)];
      return (v00 * (1 - tx) + v10 * tx) * (1 - ty) +
          (v01 * (1 - tx) + v11 * tx) * ty;
    }

    return (lerp4(arrX), lerp4(arrY));
  }

  /// استيفاء الحرارة عند (x, y) بالمتر
  double sampleTemp(double x, double y) {
    final i = ((x - x0) / dx).floor().clamp(0, nx - 1);
    final j = (y / dy).floor().clamp(0, ny - 1);
    return t[idx(i, j)];
  }
}

class FieldSolver {
  FieldSolver._();

  static ClimateField solve({
    required BarnLayout layout,
    required BirdState birds,
    required WeatherHour weather,
    required VentScenario scenario,
    required LumpedResult lumped,
    Float64List? birdDensityFrac,
  }) {
    final x0 = layout.domainX0;
    final domLen = layout.domainLength;
    final W = layout.width;
    final H = layout.height;

    final nx = (domLen / 1.5).round().clamp(30, 100);
    final ny = (W / 1.0).round().clamp(8, 30);
    final nCells = nx * ny;
    final dx = domLen / nx;
    final dy = W / ny;

    int idx(int i, int j) => j * nx + i;

    // 1. مصادر التدفق الحدودية (م³/ث) في طور التشغيل ON
    final qOn = math.max(1e-4, lumped.qOnCmh / 3600.0);
    final qAvg = math.max(1e-4, lumped.qAvgCmh / 3600.0);
    final avgRatio = (qAvg / qOn).clamp(0.01, 1.0);

    final inflowSrc = Float64List(nCells);
    final sinkSrc = Float64List(nCells);
    final tInletCell = Float64List(nCells);
    for (int c = 0; c < nCells; c++) {
      tInletCell[c] = weather.tOut;
    }

    double totalInletWeight = 0.0;
    final runningIndices = <int>[];
    for (int i = 0; i < layout.fans.length; i++) {
      if (i < scenario.fanOn.length && scenario.fanOn[i]) {
        runningIndices.add(i);
      }
    }

    final isNatural = runningIndices.isEmpty;

    for (int k = 0; k < layout.windows.length; k++) {
      final w = layout.windows[k];
      final angleDeg = k < scenario.windowAngleDeg.length
          ? scenario.windowAngleDeg[k]
          : (k < scenario.windowOpen.length
              ? VentScenario.openPercentToAngle(scenario.windowOpen[k])
              : 0.0);
      if (angleDeg <= 0.5) continue;
      if (w.x1 < x0 || w.x0 > x0 + domLen) continue;

      final iStart = ((math.max(w.x0, x0) - x0) / dx).floor().clamp(0, nx - 1);
      final iEnd = ((math.min(w.x1, x0 + domLen) - x0) / dx).floor().clamp(0, nx - 1);
      final jWall = w.side == WallSide.left ? 0 : ny - 1;
      final areaW = w.width * w.height * math.sin(angleDeg * math.pi / 180.0);
      final span = iEnd - iStart + 1;

      if (isNatural && scenario.windPerpendicular && w.side == WallSide.right) {
        for (int i = iStart; i <= iEnd; i++) {
          sinkSrc[idx(i, jWall)] += areaW / span;
        }
      } else {
        for (int i = iStart; i <= iEnd; i++) {
          inflowSrc[idx(i, jWall)] += areaW / span;
          tInletCell[idx(i, jWall)] = weather.tOut;
        }
        totalInletWeight += areaW;
      }
    }

    // خلايا التبريد
    if (scenario.tunnelInletOpen && layout.hasCoolingPad) {
      for (final p in layout.pads) {
        if (p.wall == WallSide.front) {
          if (x0 <= 1.0) {
            final jStart = (p.y0 / dy).floor().clamp(0, ny - 1);
            final jEnd = (p.y1 / dy).floor().clamp(0, ny - 1);
            final span = jEnd - jStart + 1;
            for (int j = jStart; j <= jEnd; j++) {
              final c = idx(0, j);
              inflowSrc[c] += p.area / span;
              tInletCell[c] = lumped.tin;
            }
            totalInletWeight += p.area;
          }
        } else {
          if (p.x1 >= x0 && p.x0 <= x0 + domLen) {
            final iStart = ((math.max(p.x0, x0) - x0) / dx).floor().clamp(0, nx - 1);
            final iEnd = ((math.min(p.x1, x0 + domLen) - x0) / dx).floor().clamp(0, nx - 1);
            final jWall = p.wall == WallSide.left ? 0 : ny - 1;
            final span = iEnd - iStart + 1;
            for (int i = iStart; i <= iEnd; i++) {
              final c = idx(i, jWall);
              inflowSrc[c] += p.area / span;
              tInletCell[c] = lumped.tin;
            }
            totalInletWeight += p.area;
          }
        }
      }
    }

    // التسريب على الجدران الجانبية
    final leakShare = layout.leakArea * layout.domainFraction;
    if (leakShare > 0 || totalInletWeight <= 0) {
      final wLeak = math.max(leakShare, 0.05) / (2.0 * nx);
      for (int i = 0; i < nx; i++) {
        inflowSrc[idx(i, 0)] += wLeak;
        inflowSrc[idx(i, ny - 1)] += wLeak;
      }
    }

    // الشفاطات (Sinks) مرجحة بسرعة المروحة
    if (runningIndices.isNotEmpty) {
      for (final fIdx in runningIndices) {
        final f = layout.fans[fIdx];
        final speedPct = fIdx < scenario.fanSpeedPct.length ? scenario.fanSpeedPct[fIdx] : 100.0;
        final qf = f.capacityCmh * layout.fanEfficiency * (speedPct / 100.0).clamp(0.2, 1.0);
        if (f.wall == WallSide.end) {
          if (x0 + domLen >= layout.length - 0.5) {
            final j0 = ((f.y - f.diameterM / 2) / dy).floor().clamp(0, ny - 1);
            final j1 = ((f.y + f.diameterM / 2) / dy).floor().clamp(0, ny - 1);
            final span = j1 - j0 + 1;
            for (int j = j0; j <= j1; j++) {
              sinkSrc[idx(nx - 1, j)] += qf / span;
            }
          } else {
            for (int j = 0; j < ny; j++) {
              sinkSrc[idx(nx - 1, j)] += qf / ny;
            }
          }
        } else {
          final jWall = f.wall == WallSide.left ? 0 : ny - 1;
          if (f.x >= x0 && f.x <= x0 + domLen) {
            final iCell = ((f.x - x0) / dx).floor().clamp(0, nx - 1);
            sinkSrc[idx(iCell, jWall)] += qf;
          } else {
            final iFace = f.x > x0 + domLen ? nx - 1 : 0;
            for (int j = 0; j < ny; j++) {
              sinkSrc[idx(iFace, j)] += qf / ny;
            }
          }
        }
      }
    }

    double sumIn = 0.0;
    double sumSink = 0.0;
    for (int c = 0; c < nCells; c++) {
      sumIn += inflowSrc[c];
      sumSink += sinkSrc[c];
    }
    if (sumSink <= 0) {
      for (int j = 0; j < ny; j++) {
        sinkSrc[idx(nx - 1, j)] += 1.0;
        sumSink += 1.0;
      }
    }

    final sNet = Float64List(nCells);
    final sInM3s = Float64List(nCells);
    for (int c = 0; c < nCells; c++) {
      final sIn = sumIn > 0 ? (inflowSrc[c] / sumIn) * qOn : 0.0;
      final sOut = sumSink > 0 ? (sinkSrc[c] / sumSink) * qOn : 0.0;
      sInM3s[c] = sIn;
      sNet[c] = sIn - sOut;
    }

    // 2. حل معادلة الجهد (Potential Flow) بطريقة SOR
    final cx = dy * H / dx;
    final cy = dx * H / dy;
    final phi = Float64List(nCells);
    const omega = 1.85;

    for (int iter = 0; iter < 600; iter++) {
      for (int j = 0; j < ny; j++) {
        for (int i = 0; i < nx; i++) {
          final c = idx(i, j);
          double sumCoef = 0.0;
          double sumNb = 0.0;
          if (i > 0) {
            sumCoef += cx;
            sumNb += cx * phi[idx(i - 1, j)];
          }
          if (i < nx - 1) {
            sumCoef += cx;
            sumNb += cx * phi[idx(i + 1, j)];
          }
          if (j > 0) {
            sumCoef += cy;
            sumNb += cy * phi[idx(i, j - 1)];
          }
          if (j < ny - 1) {
            sumCoef += cy;
            sumNb += cy * phi[idx(i, j + 1)];
          }
          final target = (sumNb + sNet[c]) / sumCoef;
          phi[c] = phi[c] + omega * (target - phi[c]);
        }
      }
      if (iter % 50 == 49) {
        double mean = 0.0;
        for (int c = 0; c < nCells; c++) {
          mean += phi[c];
        }
        mean /= nCells;
        for (int c = 0; c < nCells; c++) {
          phi[c] -= mean;
        }
      }
    }

    // حساب السرعات في الخلايا (ON و Average)
    final vx = Float64List(nCells);
    final vy = Float64List(nCells);
    final vxAvg = Float64List(nCells);
    final vyAvg = Float64List(nCells);
    final faceAreaX = dy * H;
    final faceAreaY = dx * H;

    for (int j = 0; j < ny; j++) {
      for (int i = 0; i < nx; i++) {
        final c = idx(i, j);
        double uLeft = 0.0;
        double uRight = 0.0;
        if (i > 0) uLeft = cx * (phi[idx(i - 1, j)] - phi[c]) / faceAreaX;
        if (i < nx - 1) uRight = cx * (phi[c] - phi[idx(i + 1, j)]) / faceAreaX;
        final uVal = (i > 0 && i < nx - 1)
            ? 0.5 * (uLeft + uRight)
            : (i == 0 ? uRight : uLeft);

        double vBot = 0.0;
        double vTop = 0.0;
        if (j > 0) vBot = cy * (phi[idx(i, j - 1)] - phi[c]) / faceAreaY;
        if (j < ny - 1) vTop = cy * (phi[c] - phi[idx(i, j + 1)]) / faceAreaY;
        final vVal = (j > 0 && j < ny - 1)
            ? 0.5 * (vBot + vTop)
            : (j == 0 ? vTop : vBot);

        vx[c] = uVal;
        vy[c] = vVal;
        vxAvg[c] = uVal * avgRatio;
        vyAvg[c] = vVal * avgRatio;
      }
    }

    // 3. سرعة الهواء عند مستوى الطائر + مناطق السقوط (رقم أرخميدس)
    final vBird = Float64List(nCells);
    final draftMask = Uint8List(nCells);
    final isTunnel = scenario.tunnelInletOpen || lumped.tunnelSpeed >= 1.0;

    for (int c = 0; c < nCells; c++) {
      final speed = math.sqrt(vx[c] * vx[c] + vy[c] * vy[c]);
      vBird[c] = isTunnel ? speed : 0.6 * speed;
    }

    if (!isTunnel &&
        runningIndices.isNotEmpty &&
        (lumped.jetStatus == JetStatus.earlyDrop || lumped.jetStatus == JetStatus.overshoot)) {
      final targetDist = lumped.dropPointM;
      for (int k = 0; k < layout.windows.length; k++) {
        final w = layout.windows[k];
        final angleDeg = k < scenario.windowAngleDeg.length ? scenario.windowAngleDeg[k] : 0.0;
        if (angleDeg <= 0.5) continue;
        if (w.x1 < x0 || w.x0 > x0 + domLen) continue;

        final iStart = ((math.max(w.x0, x0) - x0) / dx).floor().clamp(0, nx - 1);
        final iEnd = ((math.min(w.x1, x0 + domLen) - x0) / dx).floor().clamp(0, nx - 1);

        for (int j = 0; j < ny; j++) {
          final yCell = (j + 0.5) * dy;
          final distFromWall = w.side == WallSide.left ? yCell : (W - yCell);
          if ((distFromWall - targetDist).abs() <= 1.5) {
            for (int i = iStart; i <= iEnd; i++) {
              final c = idx(i, j);
              draftMask[c] = 1;
              final factor = lumped.jetStatus == JetStatus.earlyDrop
                  ? (1.0 - targetDist / math.max(1.0, W * 0.5)).clamp(0.15, 1.0)
                  : 0.4;
              vBird[c] += 0.25 * lumped.vJet * factor;
            }
          }
        }
      }
    }

    // مراوح التقليب
    final activeCircFans = scenario.circFansOn
        ? layout.circFans
            .where((cf) => !layout.broodingActive || (cf.x >= x0 && cf.x <= x0 + domLen))
            .toList()
        : <LayoutCircFan>[];

    if (activeCircFans.isNotEmpty) {
      for (int j = 0; j < ny; j++) {
        final yCell = (j + 0.5) * dy;
        for (int i = 0; i < nx; i++) {
          final xCell = x0 + (i + 0.5) * dx;
          for (final cf in activeCircFans) {
            if ((xCell - cf.x).abs() <= 4.0 && (yCell - cf.y).abs() <= 4.0) {
              vBird[idx(i, j)] += 0.5;
            }
          }
        }
      }
    }

    // 4. حقل الحرارة (Finite Volume Gauss-Seidel)
    final tField = Float64List(nCells);
    for (int c = 0; c < nCells; c++) {
      tField[c] = lumped.ti;
    }

    final rho = PhysicsConstants.airDensity(lumped.ti);
    const cp = PhysicsConstants.cpAir;
    final rhoCp = rho * cp;
    final cellArea = dx * dy;
    final domFloorArea = layout.floorArea * layout.domainFraction;

    final double kBase;
    if (isTunnel) {
      kBase = 0.05;
    } else if (isNatural) {
      kBase = 0.30;
    } else if (lumped.jetStatus == JetStatus.ideal) {
      kBase = 0.60;
    } else {
      kBase = 0.20;
    }

    // توزيع حرارة الهيترات (W)
    final heaterWattsPerCell = Float64List(nCells);
    final domHeaters = layout.heaters
        .where((h) => !layout.broodingActive || (h.x >= x0 && h.x <= x0 + domLen))
        .toList();
    if (lumped.heatersKw > 0.01 && domHeaters.isNotEmpty) {
      final totalHeatW = lumped.heatersKw * 1000.0;
      final activeHeaters = scenario.heaterMode == HeaterMode.manual
          ? domHeaters.take(scenario.heatersOnCount.clamp(0, domHeaters.length)).toList()
          : domHeaters;
      if (activeHeaters.isNotEmpty) {
        final perHeaterW = totalHeatW / activeHeaters.length;
        for (final h in activeHeaters) {
          double wSum = 0.0;
          final weights = Float64List(nCells);
          for (int j = 0; j < ny; j++) {
            final yc = (j + 0.5) * dy;
            for (int i = 0; i < nx; i++) {
              final xc = x0 + (i + 0.5) * dx;
              final r2 = (xc - h.x) * (xc - h.x) + (yc - h.y) * (yc - h.y);
              if (r2 < 144.0) {
                final wt = math.exp(-r2 / 18.0);
                weights[idx(i, j)] = wt;
                wSum += wt;
              }
            }
          }
          if (wSum > 0) {
            for (int c = 0; c < nCells; c++) {
              if (weights[c] > 0) {
                heaterWattsPerCell[c] += perHeaterW * (weights[c] / wSum);
              }
            }
          }
        }
      }
    }

    final gEnvCell = (layout.gEnv * layout.domainFraction) * (cellArea / domFloorArea);
    final solarCellW = (lumped.solarKw * 1000.0) * (cellArea / domFloorArea);
    final birdsTotalW = lumped.birdsSensibleKw * 1000.0;

    final kCell = Float64List(nCells);
    for (int j = 0; j < ny; j++) {
      for (int i = 0; i < nx; i++) {
        final xCell = x0 + (i + 0.5) * dx;
        double kVal = kBase;
        for (final cf in activeCircFans) {
          if ((xCell - cf.x).abs() <= 10.0) {
            kVal += 0.5;
            break;
          }
        }
        kCell[idx(i, j)] = kVal;
      }
    }

    for (int iter = 0; iter < 500; iter++) {
      for (int j = 0; j < ny; j++) {
        for (int i = 0; i < nx; i++) {
          final c = idx(i, j);
          final birdFrac = birdDensityFrac != null ? birdDensityFrac[c] : (1.0 / nCells);
          final qCell = birdsTotalW * birdFrac + heaterWattsPerCell[c] + solarCellW;

          double num = rhoCp * sInM3s[c] * avgRatio * tInletCell[c] + qCell + gEnvCell * weather.tOut;
          double den = rhoCp * sInM3s[c] * avgRatio + gEnvCell;

          void addNeighbor(int ni, int nj, double fluxToC, double faceArea, double dist) {
            final nc = idx(ni, nj);
            final kMix = 0.5 * (kCell[c] + kCell[nc]);
            final dCoef = rhoCp * kMix * faceArea / dist;
            final fIn = math.max(0.0, fluxToC) * avgRatio;
            num += (rhoCp * fIn + dCoef) * tField[nc];
            den += rhoCp * fIn + dCoef;
          }

          if (i > 0) {
            final fFromLeft = cx * (phi[idx(i - 1, j)] - phi[c]);
            addNeighbor(i - 1, j, fFromLeft, faceAreaX, dx);
          }
          if (i < nx - 1) {
            final fFromRight = cx * (phi[idx(i + 1, j)] - phi[c]);
            addNeighbor(i + 1, j, fFromRight, faceAreaX, dx);
          }
          if (j > 0) {
            final fFromBot = cy * (phi[idx(i, j - 1)] - phi[c]);
            addNeighbor(i, j - 1, fFromBot, faceAreaY, dy);
          }
          if (j < ny - 1) {
            final fFromTop = cy * (phi[idx(i, j + 1)] - phi[c]);
            addNeighbor(i, j + 1, fFromTop, faceAreaY, dy);
          }

          if (den > 1e-6) {
            tField[c] = (num / den).clamp(-10.0, 65.0);
          }
        }
      }
    }

    // تطبيق انخفاض الحرارة في خلايا التيار البارد الهابط
    for (int c = 0; c < nCells; c++) {
      if (draftMask[c] == 1) {
        tField[c] = tField[c] - 0.35 * (tField[c] - lumped.tin);
      }
    }

    // 5. الرطوبة والحرارة المحسوسة في كل خلية
    final rhField = Float64List(nCells);
    final teField = Float64List(nCells);
    final dTi = lumped.ti - lumped.tin;

    for (int c = 0; c < nCells; c++) {
      final double wCell;
      if (dTi.abs() < 0.2) {
        wCell = lumped.wI;
      } else {
        final ratio = ((tField[c] - lumped.tin) / dTi).clamp(0.0, 1.5);
        wCell = lumped.wIn + (lumped.wI - lumped.wIn) * ratio;
      }
      final rhC = Psychrometrics.relativeHumidity(wCell, tField[c]).clamp(10.0, 100.0);
      rhField[c] = rhC;
      teField[c] = ThermalMath.getEffectiveTemp(tField[c], rhC, vBird[c], birds.day);
    }

    // 6. كشف المناطق الميتة (Dead Zones) (§3.4)
    final deadZoneMask = Uint8List(nCells);
    final isMin = lumped.modeLabel.contains('دنيا');
    double sumV = 0.0;
    for (int c = 0; c < nCells; c++) {
      sumV += vBird[c];
    }
    final meanV = sumV / nCells;

    int deadCount = 0;
    int draftCount = 0;
    for (int c = 0; c < nCells; c++) {
      if (draftMask[c] == 1) draftCount++;
      final bool isDead;
      if (isMin) {
        isDead = vBird[c] < 0.04 || (vBird[c] < 0.20 * meanV && rhField[c] > 75.0);
      } else if (isTunnel) {
        isDead = vBird[c] < 0.30;
      } else {
        isDead = vBird[c] < 0.15;
      }
      if (isDead) {
        deadZoneMask[c] = 1;
        deadCount++;
      }
    }

    return ClimateField(
      nx: nx,
      ny: ny,
      x0: x0,
      dx: dx,
      dy: dy,
      t: tField,
      rh: rhField,
      te: teField,
      vBird: vBird,
      vx: vx,
      vy: vy,
      vxAvg: vxAvg,
      vyAvg: vyAvg,
      draftMask: draftMask,
      deadZoneMask: deadZoneMask,
      deadZonePercent: (deadCount / nCells) * 100.0,
      draftZonePercent: (draftCount / nCells) * 100.0,
    );
  }
}
