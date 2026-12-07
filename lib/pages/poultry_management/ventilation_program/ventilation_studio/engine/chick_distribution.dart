// chick_distribution.dart
// حساب توزيع الكتاكيت/الطيور داخل العنبر بناءً على الراحة الحرارية وسرعة الهواء

import 'dart:math' as math;
import 'dart:typed_data';
import 'barn_layout.dart';
import 'bird_model.dart';
import 'field_solver.dart';

class BirdDot {
  final double x; // بالمتر
  final double y; // بالمتر
  const BirdDot(this.x, this.y);
}

class ChickDistributionResult {
  final Float64List densityPerCell; // عدد الطيور في كل خلية
  final Float64List densityFraction; // نسبة الطيور في كل خلية (المجموع = 1)
  final List<BirdDot> dots;
  final double dotDiameterM;

  final double comfortPercent;
  final double uniformityPercent;
  final double huddlePercent;
  final double meanDeviation;
  final double draftAreaPercent;
  final double deadZonePercent;

  // متوسطات مرجحة بتوزيع الطيور
  final double birdAvgTemp;
  final double birdAvgEffectiveTemp;
  final double birdAvgRh;
  final double birdAvgAirSpeed;

  final List<String> diagnosis;

  const ChickDistributionResult({
    required this.densityPerCell,
    required this.densityFraction,
    required this.dots,
    required this.dotDiameterM,
    required this.comfortPercent,
    required this.uniformityPercent,
    required this.huddlePercent,
    required this.meanDeviation,
    required this.draftAreaPercent,
    required this.deadZonePercent,
    required this.birdAvgTemp,
    required this.birdAvgEffectiveTemp,
    required this.birdAvgRh,
    required this.birdAvgAirSpeed,
    required this.diagnosis,
  });
}

class ChickDistributor {
  ChickDistributor._();

  static ChickDistributionResult distribute({
    required BarnLayout layout,
    required BirdState birds,
    required ClimateField field,
    required bool isMinimumMode,
  }) {
    final nx = field.nx;
    final ny = field.ny;
    final nCells = nx * ny;
    final dx = field.dx;
    final dy = field.dy;
    final cellArea = dx * dy;
    final W = layout.width;

    // 1. قناع المساحة القابلة للإشغال (هامش 0.3 م عن الجدران)
    final occupiable = Uint8List(nCells);
    final weights = Float64List(nCells);
    double sumW = 0.0;
    int occupiableCount = 0;

    for (int j = 0; j < ny; j++) {
      final y = (j + 0.5) * dy;
      final nearSide = y < 0.3 || (W - y) < 0.3;
      for (int i = 0; i < nx; i++) {
        final xLocal = (i + 0.5) * dx;
        final nearEnd = xLocal < 0.3 || (layout.domainLength - xLocal) < 0.3;
        final c = field.idx(i, j);
        if (nearSide || nearEnd) {
          occupiable[c] = 0;
          weights[c] = 0.0;
          continue;
        }
        occupiable[c] = 1;
        occupiableCount++;

        final te = field.te[c];
        final diff = (te - birds.targetTemp) / birds.comfortSigma;
        double comfort = math.exp(-0.5 * diff * diff);
        if (birds.day <= 21 && field.vBird[c] > birds.idealAirSpeed + 0.3) {
          final excess = field.vBird[c] - birds.idealAirSpeed - 0.3;
          comfort *= math.exp(-excess / 0.3);
        }
        final wt = 0.15 + comfort;
        weights[c] = wt;
        sumW += wt;
      }
    }

    // 2. توزيع الطيور مع سقف الكثافة (Water-filling)
    final maxDensity = (60.0 / math.max(0.04, birds.weightKg)).clamp(12.0, 80.0);
    final capPerCell = maxDensity * cellArea;
    final counts = Float64List(nCells);
    final totalBirds = birds.birdCount.toDouble();

    if (totalBirds > 0 && sumW > 0) {
      double remaining = totalBirds;
      final capped = Uint8List(nCells);

      for (int pass = 0; pass < 5; pass++) {
        double activeW = 0.0;
        for (int c = 0; c < nCells; c++) {
          if (occupiable[c] == 1 && capped[c] == 0) {
            activeW += weights[c];
          }
        }
        if (activeW <= 0 || remaining <= 1e-3) break;

        double newRemaining = 0.0;
        for (int c = 0; c < nCells; c++) {
          if (occupiable[c] == 1 && capped[c] == 0) {
            final add = remaining * (weights[c] / activeW);
            counts[c] += add;
            if (counts[c] > capPerCell) {
              newRemaining += counts[c] - capPerCell;
              counts[c] = capPerCell;
              capped[c] = 1;
            }
          }
        }
        remaining = newRemaining;
      }
    }

    final fraction = Float64List(nCells);
    double countSum = 0.0;
    for (int c = 0; c < nCells; c++) {
      countSum += counts[c];
    }
    if (countSum > 0) {
      for (int c = 0; c < nCells; c++) {
        fraction[c] = counts[c] / countSum;
      }
    } else if (occupiableCount > 0) {
      for (int c = 0; c < nCells; c++) {
        if (occupiable[c] == 1) fraction[c] = 1.0 / occupiableCount;
      }
    }

    // 3. توليد نقاط العرض (بحد أقصى 4000 نقطة)
    final kDots = math.min(birds.birdCount, 4000);
    final dots = <BirdDot>[];
    if (kDots > 0) {
      final cdf = Float64List(nCells);
      double acc = 0.0;
      for (int c = 0; c < nCells; c++) {
        acc += fraction[c];
        cdf[c] = acc;
      }
      final rng = math.Random(42);
      for (int k = 0; k < kDots; k++) {
        final r = rng.nextDouble() * acc;
        int lo = 0;
        int hi = nCells - 1;
        while (lo < hi) {
          final mid = (lo + hi) >> 1;
          if (cdf[mid] < r) {
            lo = mid + 1;
          } else {
            hi = mid;
          }
        }
        final i = lo % nx;
        final j = lo ~/ nx;
        final x = field.x0 + (i + rng.nextDouble()) * dx;
        final y = (j + rng.nextDouble()) * dy;
        dots.add(BirdDot(x, y));
      }
    }

    final dotSize = (0.08 + ((birds.weightKg - 0.04) / (2.5 - 0.04)).clamp(0.0, 1.0) * 0.17)
        .clamp(0.08, 0.25);

    // 4. مؤشرات الجودة ومتوسطات الطيور
    double comfortBirds = 0.0;
    double sumDev = 0.0;
    double avgT = 0.0;
    double avgTe = 0.0;
    double avgRh = 0.0;
    double avgV = 0.0;
    int draftCells = 0;
    int deadCells = 0;
    final occDensities = <double>[];

    for (int c = 0; c < nCells; c++) {
      final f = fraction[c];
      avgT += field.t[c] * f;
      avgTe += field.te[c] * f;
      avgRh += field.rh[c] * f;
      avgV += field.vBird[c] * f;

      final dev = (field.te[c] - birds.targetTemp).abs();
      sumDev += dev * f;
      if (dev <= 1.5) comfortBirds += f;

      if (field.draftMask[c] == 1) draftCells++;
      if (!isMinimumMode && field.vBird[c] < 0.10 && field.te[c] > birds.targetTemp + 1.0) {
        deadCells++;
      }
      if (occupiable[c] == 1) {
        occDensities.add(counts[c] / cellArea);
      }
    }

    double uniformity = 100.0;
    double huddlePct = 20.0;
    if (occDensities.isNotEmpty) {
      final meanD = occDensities.reduce((a, b) => a + b) / occDensities.length;
      if (meanD > 0) {
        double varSum = 0.0;
        for (final d in occDensities) {
          varSum += (d - meanD) * (d - meanD);
        }
        final cv = math.sqrt(varSum / occDensities.length) / meanD;
        uniformity = ((1.0 - cv) * 100.0).clamp(0.0, 100.0);
      }
      final sorted = List<double>.from(occDensities)..sort((a, b) => b.compareTo(a));
      final topN = math.max(1, (sorted.length * 0.2).ceil());
      final topSum = sorted.take(topN).reduce((a, b) => a + b);
      final allSum = sorted.reduce((a, b) => a + b);
      if (allSum > 0) huddlePct = (topSum / allSum * 100.0).clamp(0.0, 100.0);
    }

    final draftPct = (draftCells / nCells) * 100.0;
    final deadPct = (deadCells / nCells) * 100.0;

    // 5. التشخيص بالعربية
    final diagnosis = <String>[];
    if (avgTe < birds.targetTemp - 1.8) {
      diagnosis.add(
        layout.heaters.isNotEmpty
            ? 'تجمّع الكتاكيت حول الهيترات بسبب انخفاض الحرارة المحسوسة (${avgTe.toStringAsFixed(1)}°C مقابل المطلوب ${birds.targetTemp.toStringAsFixed(1)}°C).'
            : 'إجهاد برد عام — الكتاكيت تتجمّع لتدفئة نفسها (${avgTe.toStringAsFixed(1)}°C).',
      );
    } else if (avgTe > birds.targetTemp + 2.0) {
      diagnosis.add(
        'إجهاد حراري (${avgTe.toStringAsFixed(1)}°C) — الطيور تبتعد عن المركز وتتجه نحو الجدران وفتحات الهواء.',
      );
    }

    if (draftCells > 0) {
      // تحديد الجدار والموقع التقريبي لأقرب تيار بارد
      int leftCount = 0;
      int rightCount = 0;
      double sumX = 0.0;
      for (int j = 0; j < ny; j++) {
        for (int i = 0; i < nx; i++) {
          if (field.draftMask[field.idx(i, j)] == 1) {
            if (j < ny / 2) {
              leftCount++;
            } else {
              rightCount++;
            }
            sumX += field.cellCenterX(i);
          }
        }
      }
      final avgX = (sumX / draftCells).toStringAsFixed(0);
      final wallLabel = leftCount > rightCount * 1.3
          ? 'الجدار الأيسر'
          : (rightCount > leftCount * 1.3 ? 'الجدار الأيمن' : 'الجدارين');
      diagnosis.add(
        'تيار هواء بارد هابط قرب $wallLabel عند مسافة x ≈ $avgX م يسبب هروب الطيور من هذه المنطقة.',
      );
    }

    if (deadCells > (nCells * 0.05)) {
      double sumX = 0.0;
      for (int j = 0; j < ny; j++) {
        for (int i = 0; i < nx; i++) {
          final c = field.idx(i, j);
          if (field.vBird[c] < 0.10 && field.te[c] > birds.targetTemp + 1.0) {
            sumX += field.cellCenterX(i);
          }
        }
      }
      final avgX = (sumX / deadCells).toStringAsFixed(0);
      diagnosis.add('منطقة ركود هواء ساخنة عند مسافة x ≈ $avgX م (سرعة أقل من 0.1 م/ث).');
    }

    if (diagnosis.isEmpty) {
      diagnosis.add('توزيع متجانس ومريح للقطيع داخل العنبر — استمر على هذه الإعدادات.');
    }

    return ChickDistributionResult(
      densityPerCell: counts,
      densityFraction: fraction,
      dots: dots,
      dotDiameterM: dotSize,
      comfortPercent: (comfortBirds * 100.0).clamp(0.0, 100.0),
      uniformityPercent: uniformity,
      huddlePercent: huddlePct,
      meanDeviation: sumDev,
      draftAreaPercent: draftPct,
      deadZonePercent: deadPct,
      birdAvgTemp: avgT,
      birdAvgEffectiveTemp: avgTe,
      birdAvgRh: avgRh,
      birdAvgAirSpeed: avgV,
      diagnosis: diagnosis,
    );
  }
}
