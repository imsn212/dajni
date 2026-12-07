// barn_layout.dart
// التمثيل الهندسي الدقيق للعنبر بالمتر (بدون أي اعتماد على Flutter UI)

import 'dart:math' as math;
import '../../models/barn_data.dart';
import '../../models/ventilation_cycle.dart';
import 'materials.dart';

enum WallSide { left, right, end, front }

class LayoutWindow {
  final int id;
  final WallSide side; // left or right
  final double x0;
  final double x1;
  final double width;
  final double height;
  final double sill;

  const LayoutWindow({
    required this.id,
    required this.side,
    required this.x0,
    required this.x1,
    required this.width,
    required this.height,
    required this.sill,
  });

  double get centerX => (x0 + x1) / 2.0;
  double get area => width * height;
}

class LayoutFan {
  final int id;
  final WallSide wall; // end, left, right
  final double x;
  final double y;
  final double diameterM;
  final double capacityCmh;

  const LayoutFan({
    required this.id,
    required this.wall,
    required this.x,
    required this.y,
    required this.diameterM,
    required this.capacityCmh,
  });
}

class LayoutHeater {
  final int id;
  final double x;
  final double y;
  final double powerW;

  const LayoutHeater({
    required this.id,
    required this.x,
    required this.y,
    required this.powerW,
  });
}

class LayoutCircFan {
  final int id;
  final double x;
  final double y;
  final double capacityCmh;

  const LayoutCircFan({
    required this.id,
    required this.x,
    required this.y,
    required this.capacityCmh,
  });
}

class LayoutSensor {
  final int id;
  final String kind; // 'temp' or 'humidity'
  final String label;
  final double x;
  final double y;

  const LayoutSensor({
    required this.id,
    required this.kind,
    required this.label,
    required this.x,
    required this.y,
  });
}

class LayoutPad {
  final WallSide wall; // front, left, right
  final double x0;
  final double x1;
  final double y0;
  final double y1;
  final double height;
  final double thicknessCm;

  const LayoutPad({
    required this.wall,
    required this.x0,
    required this.x1,
    required this.y0,
    required this.y1,
    required this.height,
    required this.thicknessCm,
  });

  double get length => wall == WallSide.front ? (y1 - y0).abs() : (x1 - x0).abs();
  double get area => length * height;
}

class BarnLayout {
  final BarnData source;
  final double length;
  final double width;
  final double height;
  final BarnType barnType;
  final FarmingType farmingType;
  final InsulationLevel insulationLevel;
  final FanPlacement fanPlacement;
  final HeaterType heaterType;
  final double fanEfficiency;

  final RoofSpec roofSpec;
  final WallSpec wallSpec;

  final List<LayoutWindow> windows;
  final List<LayoutFan> fans;
  final List<LayoutHeater> heaters;
  final List<LayoutCircFan> circFans;
  final List<LayoutSensor> sensors;
  final List<LayoutPad> pads;

  final bool broodingActive;
  final double broodingX0;
  final double broodingX1;

  final double floorArea;
  final double volume;
  final double roofArea;
  final double wallArea;
  final double gEnv; // W/K
  final double leakArea; // m²
  final double totalPadArea;
  final double totalFanCapacityCmh;

  final List<String> notes;

  const BarnLayout({
    required this.source,
    required this.length,
    required this.width,
    required this.height,
    required this.barnType,
    required this.farmingType,
    required this.insulationLevel,
    required this.fanPlacement,
    required this.heaterType,
    required this.fanEfficiency,
    required this.roofSpec,
    required this.wallSpec,
    required this.windows,
    required this.fans,
    required this.heaters,
    required this.circFans,
    required this.sensors,
    required this.pads,
    required this.broodingActive,
    required this.broodingX0,
    required this.broodingX1,
    required this.floorArea,
    required this.volume,
    required this.roofArea,
    required this.wallArea,
    required this.gEnv,
    required this.leakArea,
    required this.totalPadArea,
    required this.totalFanCapacityCmh,
    required this.notes,
  });

  bool get hasValidDimensions => length > 0 && width > 0 && height > 0;
  bool get hasCoolingPad => pads.isNotEmpty && totalPadArea > 0;
  double get domainX0 => broodingActive ? broodingX0 : 0.0;
  double get domainX1 => broodingActive ? broodingX1 : length;
  double get domainLength => (domainX1 - domainX0).clamp(1.0, length);
  double get domainFraction => length > 0 ? (domainLength / length).clamp(0.05, 1.0) : 1.0;

  static double _parseMeters(String text, double fallback, double maxLen) {
    final m = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(text);
    if (m == null) return fallback.clamp(0.5, math.max(0.5, maxLen - 0.5));
    final v = double.tryParse(m.group(1)!) ?? fallback;
    return v.clamp(0.5, math.max(0.5, maxLen - 0.5));
  }

  static List<double> _centerAlternateY(int count, double width) {
    if (count <= 0) return [];
    if (count == 1) return [width * 0.5];
    final slots = List.generate(count, (i) => width * (i + 0.5) / count);
    final result = List<double>.filled(count, width * 0.5);
    final centerIdx = count ~/ 2;
    result[0] = slots[centerIdx];
    int left = centerIdx - 1;
    int right = centerIdx + 1;
    for (int i = 1; i < count; i++) {
      if (i % 2 == 1 && right < count) {
        result[i] = slots[right++];
      } else if (left >= 0) {
        result[i] = slots[left--];
      } else if (right < count) {
        result[i] = slots[right++];
      }
    }
    return result;
  }

  factory BarnLayout.fromBarn(
    BarnData barn, {
    VentilationCycle? cycle,
    int day = 1,
    double? broodingLengthOverride,
    double? broodingDistOverride,
  }) {
    final L = barn.barnLength > 0 ? barn.barnLength : 100.0;
    final W = barn.barnWidth > 0 ? barn.barnWidth : 12.0;
    final H = barn.barnHeight > 0 ? barn.barnHeight : 3.0;
    final notes = <String>[];

    if (barn.barnLength <= 0 || barn.barnWidth <= 0 || barn.barnHeight <= 0) {
      notes.add('أبعاد العنبر غير مكتملة — تم استخدام أبعاد افتراضية للمعاينة');
    }

    final roofSpec = BarnMaterials.roofSpec(barn.roofMaterial, barn.insulationLevel);
    final wallSpec = BarnMaterials.wallSpec(barn.wallMaterial, barn.insulationLevel);

    // 1. الشبابيك
    final windows = <LayoutWindow>[];
    final dist = barn.windowDistribution;
    final hasLeft = dist == WindowDistribution.equal || dist == WindowDistribution.leftOnly;
    final hasRight = dist == WindowDistribution.equal || dist == WindowDistribution.rightOnly;
    final totalWins = barn.windowCount;
    final leftCount = hasLeft ? (hasRight ? (totalWins / 2).ceil() : totalWins) : 0;
    final rightCount = hasRight ? (hasLeft ? (totalWins / 2).floor() : totalWins) : 0;

    final rawW = barn.windowWidth > 0 ? barn.windowWidth : 1.2;
    final rawH = barn.windowHeight > 0 ? barn.windowHeight : 0.6;
    final sill = barn.sillHeight.clamp(0.2, math.max(0.3, H - rawH)).toDouble();

    int winId = 1;
    void addSideWindows(int k, WallSide side) {
      if (k <= 0) return;
      double w = rawW;
      if (k * w > 0.95 * L) {
        w = (0.9 * L) / k;
        notes.add('تم تقليص عرض الشباك تلقائياً ليناسب طول الجدار');
      }
      for (int i = 0; i < k; i++) {
        final cx = L * (i + 0.5) / k;
        windows.add(LayoutWindow(
          id: winId++,
          side: side,
          x0: (cx - w / 2).clamp(0.0, L),
          x1: (cx + w / 2).clamp(0.0, L),
          width: w,
          height: rawH,
          sill: sill,
        ));
      }
    }

    addSideWindows(leftCount, WallSide.left);
    addSideWindows(rightCount, WallSide.right);

    // 2. الشفاطات
    final fans = <LayoutFan>[];
    final nFans = barn.exhaustFanCount;
    final capList = barn.hasVariableExhaustCapacity && barn.exhaustCapacities.isNotEmpty
        ? barn.exhaustCapacitiesList
        : <double>[];
    final defaultCap = barn.avgExhaustCapacity > 0 ? barn.avgExhaustCapacity : 35000.0;
    if (nFans > 0 && barn.avgExhaustCapacity <= 0) {
      notes.add('تم افتراض قدرة الشفاط 35,000 م³/ساعة');
    }

    double capAt(int i) => i < capList.length ? capList[i] : defaultCap;
    double diamFor(double qCmh) {
      final dInch = (math.sqrt(math.max(qCmh, 1000) / 1.699 / 750.0 / 0.785) * 12.0)
          .clamp(20.0, 72.0);
      return dInch * 0.0254;
    }

    if (nFans > 0) {
      if (barn.fanPlacement == FanPlacement.sideWalls) {
        for (int i = 0; i < nFans; i++) {
          final q = capAt(i);
          final d = diamFor(q);
          final isLeft = i % 2 == 0;
          final x = L * (i + 0.5) / nFans;
          fans.add(LayoutFan(
            id: i + 1,
            wall: isLeft ? WallSide.left : WallSide.right,
            x: x,
            y: isLeft ? 0.0 : W,
            diameterM: d,
            capacityCmh: q,
          ));
        }
      } else {
        final endCount = barn.fanPlacement == FanPlacement.endAndSide
            ? (nFans / 2).ceil()
            : nFans;
        final sideCount = nFans - endCount;

        // توزيع جدار النهاية مع كشف الفائض
        final endFansIdx = <int>[];
        final overflowIdx = <int>[];
        double sumD = 0.0;
        for (int i = 0; i < endCount; i++) {
          final d = diamFor(capAt(i));
          if (sumD + d <= 0.95 * W) {
            endFansIdx.add(i);
            sumD += d;
          } else {
            overflowIdx.add(i);
          }
        }
        if (overflowIdx.isNotEmpty) {
          notes.add('تم ترحيل ${overflowIdx.length} شفاط للجدران الجانبية لضيق عرض جدار النهاية');
        }

        final yEnd = _centerAlternateY(endFansIdx.length, W);
        for (int k = 0; k < endFansIdx.length; k++) {
          final idx = endFansIdx[k];
          final q = capAt(idx);
          fans.add(LayoutFan(
            id: idx + 1,
            wall: WallSide.end,
            x: L,
            y: yEnd[k],
            diameterM: diamFor(q),
            capacityCmh: q,
          ));
        }

        // الفائض + شفاطات الجوانب
        final allSide = <int>[
          ...overflowIdx,
          for (int i = endCount; i < nFans; i++) i,
        ];
        final isOverflowOnly = sideCount == 0;
        for (int k = 0; k < allSide.length; k++) {
          final idx = allSide[k];
          final q = capAt(idx);
          final d = diamFor(q);
          final isLeft = k % 2 == 0;
          final stepBack = (k ~/ 2 + 1) * 1.5 * d;
          final x = isOverflowOnly
              ? (L - stepBack).clamp(L * 0.5, L - 0.5)
              : (L * (0.60 + 0.36 * (k + 0.5) / math.max(1, allSide.length)))
                  .clamp(L * 0.55, L - 0.5).toDouble();
          fans.add(LayoutFan(
            id: idx + 1,
            wall: isLeft ? WallSide.left : WallSide.right,
            x: x,
            y: isLeft ? 0.0 : W,
            diameterM: d,
            capacityCmh: q,
          ));
        }
        fans.sort((a, b) => a.id.compareTo(b.id));
      }
    }

    // 3. الهيترات
    final heaters = <LayoutHeater>[];
    final hPos = barn.heaterPositionList;
    final hCount = barn.heaterCount;
    double heaterW = barn.heaterCapacityBTU * PhysicsConstants.btuPerHourToWatt;
    if (hCount > 0 && heaterW <= 0) {
      heaterW = 14650.0; // ~50,000 BTU/h
      notes.add('تم افتراض قدرة الهيتر 50,000 BTU/ساعة');
    }
    for (int i = 0; i < hCount; i++) {
      final fallbackX = L * (i + 1) / (hCount + 1);
      final x = i < hPos.length ? _parseMeters(hPos[i], fallbackX, L) : fallbackX;
      final y = W >= 14.0 ? (i % 2 == 0 ? W / 3.0 : 2.0 * W / 3.0) : W / 2.0;
      heaters.add(LayoutHeater(id: i + 1, x: x, y: y, powerW: heaterW));
    }

    // 4. مراوح التقليب
    final circFans = <LayoutCircFan>[];
    final cPos = barn.circulationFanPositionList;
    final cCount = barn.circulationFanCount;
    final cCap = barn.circulationFanCapacity > 0 ? barn.circulationFanCapacity : 5000.0;
    for (int i = 0; i < cCount; i++) {
      final fallbackX = L * (i + 0.5) / cCount;
      final x = i < cPos.length ? _parseMeters(cPos[i], fallbackX, L) : fallbackX;
      circFans.add(LayoutCircFan(id: i + 1, x: x, y: W / 2.0, capacityCmh: cCap));
    }

    // 5. الحساسات
    final sensors = <LayoutSensor>[];
    if (barn.hasTempSensor && barn.tempSensorCount > 0) {
      final pos = barn.tempSensorPositionList;
      for (int i = 0; i < barn.tempSensorCount; i++) {
        final fallbackX = L * (i + 1) / (barn.tempSensorCount + 1);
        final x = i < pos.length ? _parseMeters(pos[i], fallbackX, L) : fallbackX;
        final y = i % 2 == 0 ? 0.3 * W : 0.7 * W;
        sensors.add(LayoutSensor(
          id: i + 1,
          kind: 'temp',
          label: 'ح${i + 1}',
          x: x,
          y: y,
        ));
      }
    }
    if (barn.hasHumiditySensor && barn.humiditySensorCount > 0) {
      final pos = barn.humiditySensorPositionList;
      for (int i = 0; i < barn.humiditySensorCount; i++) {
        final fallbackX = L * (i + 1) / (barn.humiditySensorCount + 1);
        final x = i < pos.length ? _parseMeters(pos[i], fallbackX, L) : fallbackX;
        final y = i % 2 == 0 ? 0.7 * W : 0.3 * W;
        sensors.add(LayoutSensor(
          id: i + 1,
          kind: 'humidity',
          label: 'ر${i + 1}',
          x: x,
          y: y,
        ));
      }
    }

    // 6. خلايا التبريد
    final pads = <LayoutPad>[];
    if (barn.hasCoolingPad && barn.coolingPadLength > 0 && barn.coolingPadHeight > 0) {
      final padL = barn.coolingPadLength;
      final padH = barn.coolingPadHeight.clamp(0.5, H);
      final thick = barn.coolingPadThickness > 0 ? barn.coolingPadThickness : 15.0;

      switch (barn.coolingPadPlacement) {
        case CoolingPadPlacement.front:
          final frontW = math.min(padL, W);
          final yStart = (W - frontW) / 2.0;
          pads.add(LayoutPad(
            wall: WallSide.front,
            x0: 0.0,
            x1: 0.0,
            y0: yStart,
            y1: yStart + frontW,
            height: padH,
            thicknessCm: thick,
          ));
          final extra = padL - frontW;
          if (extra > 0.2) {
            final sideLen = math.min(extra / 2.0, L * 0.45);
            pads.add(LayoutPad(
              wall: WallSide.left,
              x0: 0.5,
              x1: 0.5 + sideLen,
              y0: 0.0,
              y1: 0.0,
              height: padH,
              thicknessCm: thick,
            ));
            pads.add(LayoutPad(
              wall: WallSide.right,
              x0: 0.5,
              x1: 0.5 + sideLen,
              y0: W,
              y1: W,
              height: padH,
              thicknessCm: thick,
            ));
          }
          break;
        case CoolingPadPlacement.bothSides:
          final sideLen = math.min(padL / 2.0, L * 0.6);
          pads.add(LayoutPad(
            wall: WallSide.left,
            x0: 0.5,
            x1: 0.5 + sideLen,
            y0: 0.0,
            y1: 0.0,
            height: padH,
            thicknessCm: thick,
          ));
          pads.add(LayoutPad(
            wall: WallSide.right,
            x0: 0.5,
            x1: 0.5 + sideLen,
            y0: W,
            y1: W,
            height: padH,
            thicknessCm: thick,
          ));
          break;
        case CoolingPadPlacement.leftSide:
          final sideLen = math.min(padL, L * 0.6);
          pads.add(LayoutPad(
            wall: WallSide.left,
            x0: 0.5,
            x1: 0.5 + sideLen,
            y0: 0.0,
            y1: 0.0,
            height: padH,
            thicknessCm: thick,
          ));
          break;
        case CoolingPadPlacement.rightSide:
          final sideLen = math.min(padL, L * 0.6);
          pads.add(LayoutPad(
            wall: WallSide.right,
            x0: 0.5,
            x1: 0.5 + sideLen,
            y0: W,
            y1: W,
            height: padH,
            thicknessCm: thick,
          ));
          break;
      }
    }

    // 7. منطقة التحضين
    final effBroodLen = broodingLengthOverride ?? (cycle?.broodingZoneLength ?? 0.0);
    final effBroodDist = broodingDistOverride ?? (cycle?.broodingZoneDistanceFromDoor ?? 0.0);
    final broodingActive = effBroodLen > 0 && day <= 14;
    double broodX0 = 0.0;
    double broodX1 = L;
    if (broodingActive) {
      broodX0 = effBroodDist.clamp(0.0, math.max(0.0, L - 2.0));
      broodX1 = (broodX0 + effBroodLen).clamp(broodX0 + 2.0, L);
    }

    // 8. المساحات والخصائص الحرارية
    final floorArea = L * W;
    final volume = floorArea * H;
    final roofArea = floorArea * 1.08;
    final totalWinArea = windows.fold(0.0, (s, w) => s + w.area);
    final wallArea = math.max(1.0, 2.0 * (L + W) * H - totalWinArea);
    final gEnv = roofSpec.uValue * roofArea + wallSpec.uValue * wallArea;
    final leakFactor = BarnMaterials.leakageAreaFactor(barn.insulationLevel, barn.barnType);
    final leakArea = leakFactor * (roofArea + wallArea);
    final totalPadArea = pads.fold(0.0, (s, p) => s + p.area);
    final eff = (barn.exhaustFanEfficiency > 0 ? barn.exhaustFanEfficiency : 100.0) / 100.0;
    final totalFanCap = fans.fold(0.0, (s, f) => s + f.capacityCmh * eff);

    return BarnLayout(
      source: barn,
      length: L,
      width: W,
      height: H,
      barnType: barn.barnType,
      farmingType: barn.farmingType,
      insulationLevel: barn.insulationLevel,
      fanPlacement: barn.fanPlacement,
      heaterType: barn.heaterType,
      fanEfficiency: eff,
      roofSpec: roofSpec,
      wallSpec: wallSpec,
      windows: windows,
      fans: fans,
      heaters: heaters,
      circFans: circFans,
      sensors: sensors,
      pads: pads,
      broodingActive: broodingActive,
      broodingX0: broodX0,
      broodingX1: broodX1,
      floorArea: floorArea,
      volume: volume,
      roofArea: roofArea,
      wallArea: wallArea,
      gEnv: gEnv,
      leakArea: leakArea,
      totalPadArea: totalPadArea,
      totalFanCapacityCmh: totalFanCap,
      notes: notes,
    );
  }
}
