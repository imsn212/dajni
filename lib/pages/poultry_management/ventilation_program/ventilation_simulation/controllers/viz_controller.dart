// viz_controller.dart — وحدة التحكم في المحاكاة الهندسية
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/viz_data.dart';
import '../physics/section_calculator.dart';
import '../physics/particle_pool.dart';
import '../../models/barn_data.dart';
import '../../services/ventilation_advisor.dart';
import '../../ventilation_calculator/ventilation_math.dart';
import '../../ventilation_calculator/thermal_math.dart';
import '../../ventilation_calculator/inlet_math.dart';
import '../../ventilation_calculator/window_opening_math.dart';

class VizController extends ChangeNotifier {
  // ── الحالة ──
  bool isPaused = false;
  VizHeatmapType heatmapType = VizHeatmapType.temperature;
  bool showHeatmap = true;
  bool showParticles = true;
  bool showBirds = true;
  bool showData = true;
  double fps = 0;
  double _simTime = 0; // الوقت التراكمي للمحاكاة

  // ── المحركات ──
  late VizConfig config;
  late SectionCalculator calculator;
  late ParticlePool particlePool;

  VizController({
    required BarnData barn,
    required int dayNumber,
    required int birdCount,
    required double outsideTemp,
    required double outsideHumidity,
    DayRecommendation? recommendation,
  }) {
    config = _buildConfig(barn, dayNumber, birdCount, outsideTemp, outsideHumidity, recommendation);
    calculator = SectionCalculator(config: config);
    particlePool = ParticlePool();
  }

  List<BarnSection> get sections => calculator.sections;



  /// تحديث كل إطار
  void update(double dt) {
    if (isPaused) return;
    
    _simTime += dt;
    bool equipmentChanged = false;

    // محاكاة عمل التايمر (1 ثانية حقيقية = 1 دقيقة محاكاة للوضوح المرئي)
    for (var eq in config.equipment) {
      if (eq.type == VizEquipType.exhaustFan && eq.timerOnMinutes > 0 && eq.isRunning) {
        double cycleTime = eq.timerOnMinutes + eq.timerOffMinutes;
        double currentCycleTime = _simTime % cycleTime;
        bool shouldBeOn = currentCycleTime < eq.timerOnMinutes;
        
        if (eq.updateTimerState(shouldBeOn)) {
          equipmentChanged = true;
        }
      }
    }

    if (equipmentChanged) {
      calculator.recalculate();
      notifyListeners();
    }

    particlePool.update(dt, config, sections);
    if (dt > 0) fps = fps * 0.9 + (1 / dt) * 0.1;
  }

  // ── أوامر التحكم ──
  void togglePause() { isPaused = !isPaused; notifyListeners(); }
  void setHeatmap(VizHeatmapType t) { heatmapType = t; showHeatmap = true; notifyListeners(); }
  void toggleHeatmap() { showHeatmap = !showHeatmap; notifyListeners(); }
  void toggleParticles() { showParticles = !showParticles; notifyListeners(); }
  void toggleBirds() { showBirds = !showBirds; notifyListeners(); }
  void toggleData() { showData = !showData; notifyListeners(); }

  /// تبديل تشغيل/إيقاف معدة
  void toggleEquipment(int index) {
    if (index < 0 || index >= config.equipment.length) return;
    config.equipment[index].isRunning = !config.equipment[index].isRunning;
    calculator.recalculate();
    notifyListeners();
  }

  /// تغيير نسبة فتح شباك
  void setWindowOpen(int index, double percent) {
    if (index < 0 || index >= config.equipment.length) return;
    config.equipment[index].openPercent = percent.clamp(0, 100);
    calculator.recalculate();
    notifyListeners();
  }

  void setOutsideTemp(double temp) {
    config = VizConfig(
      barnLength: config.barnLength, barnWidth: config.barnWidth,
      barnHeight: config.barnHeight, idealTemp: config.idealTemp,
      outsideTemp: temp, actualInsideTemp: config.actualInsideTemp, 
      outsideHumidity: config.outsideHumidity,
      insideHumidity: config.insideHumidity, birdCount: config.birdCount,
      dayNumber: config.dayNumber, coolingPadDepth: config.coolingPadDepth,
      coolingPadPlacement: config.coolingPadPlacement,
      curtainOpenPercent: config.curtainOpenPercent,
      equipment: config.equipment,
    );
    calculator = SectionCalculator(config: config);
    notifyListeners();
  }

  /// تغيير الحرارة الداخلية الفعلية
  void setInsideTemp(double temp) {
    config = VizConfig(
      barnLength: config.barnLength, barnWidth: config.barnWidth,
      barnHeight: config.barnHeight, idealTemp: config.idealTemp,
      outsideTemp: config.outsideTemp, actualInsideTemp: temp,
      outsideHumidity: config.outsideHumidity,
      insideHumidity: config.insideHumidity, birdCount: config.birdCount,
      dayNumber: config.dayNumber, coolingPadDepth: config.coolingPadDepth,
      coolingPadPlacement: config.coolingPadPlacement,
      curtainOpenPercent: config.curtainOpenPercent,
      equipment: config.equipment,
    );
    calculator = SectionCalculator(config: config);
    notifyListeners();
  }

  void reset() {
    particlePool.reset();
    calculator.recalculate();
    notifyListeners();
  }

  /// تعيين الشبابيك بنظام تبادلي (شباك مفتوح وشباك مغلق)
  void setStaggeredWindows(bool enabled, double percent, {bool broodingZoneOnly = false, double broodingZoneLength = 0}) {
    bool openNext = true;
    for (var w in config.windows) {
      bool inBrooding = true;
      if (broodingZoneOnly && broodingZoneLength > 0) {
        double distFromDoor = w.yNorm * config.barnLength;
        if (distFromDoor > broodingZoneLength) {
          inBrooding = false;
        }
      }

      if (!inBrooding) {
        w.openPercent = 0;
      } else {
        if (enabled) {
          w.openPercent = openNext ? percent : 0.0;
          openNext = !openNext;
        } else {
          w.openPercent = percent;
        }
      }
    }
    calculator.recalculate();
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════
  // بناء الإعدادات من بيانات العنبر
  // ═══════════════════════════════════════════════════════
  VizConfig _buildConfig(BarnData barn, int day, int birds, double outT, double outH, DayRecommendation? rec) {
    final eq = <VizEquipment>[];
    
    // ── حسابات الموصى به ديناميكياً باستخدام المحرك الرياضي ──
    int recFans = 0;
    double windowOpenPercent = 0.0;
    int recommendedWindowsCount = barn.windowCount;
    double dutyPercent = 100.0;
    
    if (rec != null) {
      final idealTemp = rec.idealTemp;
      final idealAirSpeed = VentilationMath.getIdealAirSpeed(day);
      final avgWeightKg = (day * 0.05).clamp(0.05, 3.0);
      final totalLiveWeightKg = birds * avgWeightKg;
      
      final requiredVent = VentilationMath.getRequiredVent(
        totalLiveWeightKg: totalLiveWeightKg,
        avgWeightKg: avgWeightKg,
        outsideTemp: outT,
        idealTemp: idealTemp,
        idealAirSpeed: idealAirSpeed,
        crossSectionArea: barn.barnWidth * barn.barnHeight,
        ageInDays: day,
      );

      final recResult = VentilationMath.calcRecommendedExhausts(
        requiredVent: requiredVent,
        exhaustCapacity: barn.avgExhaustCapacity > 0 ? barn.avgExhaustCapacity : 35000,
        efficiency: 80.0,
        maxExhausts: barn.exhaustFanCount,
      );
      recFans = recResult.$1;
      dutyPercent = recResult.$2;
      
      final idealArea = InletMath.idealInletArea(requiredVent, targetSpeedMs: 4.0);
      final singleWindowArea = WindowOpeningMath.calcWindowArea(barn.windowWidth, barn.windowHeight);
      
      if (singleWindowArea > 0 && idealArea > 0) {
        double minPercent = 25.0; // فتحة 25% كحد أدنى لضمان اندفاع الهواء
        double reqWindowsAtMinPercent = idealArea / (singleWindowArea * (minPercent / 100.0));
        
        if (reqWindowsAtMinPercent <= barn.windowCount) {
          recommendedWindowsCount = reqWindowsAtMinPercent.ceil();
          // يفضل أن يكون العدد زوجي للتوزيع على الجانبين
          if (recommendedWindowsCount % 2 != 0 && recommendedWindowsCount > 1 && recommendedWindowsCount < barn.windowCount) {
            recommendedWindowsCount++;
          }
          windowOpenPercent = (idealArea / (recommendedWindowsCount * singleWindowArea) * 100).clamp(5.0, 100.0);
        } else {
          recommendedWindowsCount = barn.windowCount;
          windowOpenPercent = (idealArea / (recommendedWindowsCount * singleWindowArea) * 100).clamp(25.0, 100.0);
        }
      }
    } else {
      recFans = 1; // الوضع الافتراضي إذا لم يكن تاب التوصيات
      recommendedWindowsCount = barn.windowCount > 0 ? (barn.windowCount * 0.2).ceil() : 0;
      windowOpenPercent = 15.0;
      dutyPercent = 100.0;
    }

    // ── شفاطات (في نهاية العنبر = y≈0.97) ──
    // ترتيب: الأول وسط → الثاني يمين → الثالث شمال → ...
    final capList = barn.hasVariableExhaustCapacity && barn.exhaustCapacities.isNotEmpty
        ? barn.exhaustCapacities.split('|').map((s) => double.tryParse(s.trim()) ?? 35000).toList()
        : <double>[];
    final fanCount = barn.exhaustFanCount;
    final xPositions = _centerAlternatePositions(fanCount);

    for (int i = 0; i < fanCount; i++) {
      final capCMH = capList.length > i ? capList[i] : barn.avgExhaustCapacity;
      final estDiamInch = capCMH > 0 ? (sqrt(capCMH / 1.699 / 750 / 0.785) * 12).clamp(20.0, 72.0) : 50.0;
      
      bool isRunning = i < recFans;
      double tOn = 0;
      double tOff = 0;
      
      if (isRunning && i == recFans - 1 && dutyPercent < 100.0) {
        // دورة افتراضية 5 دقائق
        tOn = 5.0 * (dutyPercent / 100.0);
        tOff = 5.0 - tOn;
      }
      
      eq.add(VizEquipment(
        type: VizEquipType.exhaustFan,
        label: 'شفاط ${i + 1}',
        xNorm: xPositions[i],
        yNorm: 0.97,
        isRunning: isRunning,
        diameterInch: estDiamInch,
        timerOnMinutes: tOn,
        timerOffMinutes: tOff,
      ));
    }

    // ── خلايا تبريد (على الجوانب أو الأمام) ──
    if (barn.hasCoolingPad) {
      final isRunning = outT > 28 && recFans >= fanCount ~/ 2;
      switch (barn.coolingPadPlacement) {
        case CoolingPadPlacement.bothSides:
          eq.add(VizEquipment(type: VizEquipType.coolingPad, label: 'خلية يسار', xNorm: 0.01, yNorm: 0.06, isRunning: isRunning));
          eq.add(VizEquipment(type: VizEquipType.coolingPad, label: 'خلية يمين', xNorm: 0.99, yNorm: 0.06, isRunning: isRunning));
          break;
        case CoolingPadPlacement.front:
          eq.add(VizEquipment(type: VizEquipType.coolingPad, label: 'خلية أمامية', xNorm: 0.5, yNorm: 0.01, isRunning: isRunning));
          break;
        case CoolingPadPlacement.rightSide:
          eq.add(VizEquipment(type: VizEquipType.coolingPad, label: 'خلية يمين', xNorm: 0.99, yNorm: 0.06, isRunning: isRunning));
          break;
        case CoolingPadPlacement.leftSide:
          eq.add(VizEquipment(type: VizEquipType.coolingPad, label: 'خلية يسار', xNorm: 0.01, yNorm: 0.06, isRunning: isRunning));
          break;
      }
    }

    // ── شبابيك (حسب التوزيع) ──
    final dist = barn.windowDistribution;
    final bool hasLeft  = dist == WindowDistribution.equal || dist == WindowDistribution.leftOnly;
    final bool hasRight = dist == WindowDistribution.equal || dist == WindowDistribution.rightOnly;
    
    final int leftCount  = hasLeft ? (hasRight ? (barn.windowCount / 2).ceil() : barn.windowCount) : 0;
    final int rightCount = hasRight ? (hasLeft ? (barn.windowCount / 2).floor() : barn.windowCount) : 0;

    List<bool> leftRunning = List.filled(leftCount, false);
    List<bool> rightRunning = List.filled(rightCount, false);
    
    // حصر الشبابيك المفتوحة في مساحة التحضين للأعمار الصغيرة
    final isBroodingPeriod = day <= 14;
    final double maxActiveDepth = isBroodingPeriod ? barn.broodingZoneLength / max(barn.barnLength, 1) : 1.0;

    List<int> validLeftIndices = [];
    for (int i = 0; i < leftCount; i++) {
      if ((i + 0.5) / leftCount <= maxActiveDepth) validLeftIndices.add(i);
    }
    
    List<int> validRightIndices = [];
    for (int i = 0; i < rightCount; i++) {
      if ((i + 0.5) / rightCount <= maxActiveDepth) validRightIndices.add(i);
    }
    
    if (barn.windowCount > 0 && recommendedWindowsCount > 0) {
      final totalValid = validLeftIndices.length + validRightIndices.length;
      if (totalValid > 0) {
        int leftRec = (recommendedWindowsCount * (validLeftIndices.length / totalValid)).round();
        int rightRec = recommendedWindowsCount - leftRec;
        
        leftRec = min(leftRec, validLeftIndices.length);
        rightRec = min(rightRec, validRightIndices.length);
        
        if (leftRec > 0 && validLeftIndices.isNotEmpty) {
          double step = validLeftIndices.length / leftRec;
          for (int i = 0; i < leftRec; i++) {
            final idx = validLeftIndices[(i * step).floor().clamp(0, validLeftIndices.length - 1)];
            leftRunning[idx] = true;
          }
        }
        if (rightRec > 0 && validRightIndices.isNotEmpty) {
          double step = validRightIndices.length / rightRec;
          for (int i = 0; i < rightRec; i++) {
            final idx = validRightIndices[(i * step).floor().clamp(0, validRightIndices.length - 1)];
            rightRunning[idx] = true;
          }
        }
      }
    }

    int winLabel = 1;
    for (int i = 0; i < leftCount; i++) {
      final yPos = (i + 0.5) / leftCount;
      eq.add(VizEquipment(
        type: VizEquipType.window, label: 'ش${winLabel++}',
        xNorm: 0.01, yNorm: yPos,
        isRunning: leftRunning[i],
        openPercent: leftRunning[i] ? windowOpenPercent : 0.0,
      ));
    }
    for (int i = 0; i < rightCount; i++) {
      final yPos = (i + 0.5) / rightCount;
      eq.add(VizEquipment(
        type: VizEquipType.window, label: 'ش${winLabel++}',
        xNorm: 0.99, yNorm: yPos,
        isRunning: rightRunning[i],
        openPercent: rightRunning[i] ? windowOpenPercent : 0.0,
      ));
    }

    // ── هيترات (مع مواقع إن وُجدت) ──
    final hPositions = barn.heaterPositions.isNotEmpty
        ? barn.heaterPositions.split('|')
        : <String>[];
    for (int i = 0; i < barn.heaterCount; i++) {
      double yN = (i + 1) / (barn.heaterCount + 1);
      // محاولة استخراج موقع بالمتر
      if (hPositions.length > i) {
        final m = RegExp(r'(\d+)').firstMatch(hPositions[i]);
        if (m != null) {
          yN = (double.tryParse(m.group(1)!) ?? 0) / barn.barnLength;
          yN = yN.clamp(0.05, 0.95);
        }
      }
      eq.add(VizEquipment(
        type: VizEquipType.heater, label: 'هيتر ${i + 1}',
        xNorm: 0.5, yNorm: yN,
        isRunning: outT < (rec?.idealTemp ?? 30),
      ));
    }

    // ── مراوح تقليب ──
    final cPositions = barn.circulationFanPositions.isNotEmpty
        ? barn.circulationFanPositions.split('|')
        : <String>[];
    for (int i = 0; i < barn.circulationFanCount; i++) {
      double yN = (i + 0.5) / barn.circulationFanCount.clamp(1, 20);
      if (cPositions.length > i) {
        final m = RegExp(r'(\d+)').firstMatch(cPositions[i]);
        if (m != null) {
          yN = (double.tryParse(m.group(1)!) ?? 0) / barn.barnLength;
          yN = yN.clamp(0.05, 0.95);
        }
      }
      eq.add(VizEquipment(
        type: VizEquipType.circulationFan, label: 'مروحة تقليب ${i + 1}',
        xNorm: 0.5, yNorm: yN,
      ));
    }

    // ── حساسات الحرارة ──
    _addSensors(eq, barn.hasTempSensor, barn.tempSensorCount,
      barn.tempSensorPositions, barn.barnLength, '🌡️', 'حرارة');
    // ── حساسات الرطوبة ──
    _addSensors(eq, barn.hasHumiditySensor, barn.humiditySensorCount,
      barn.humiditySensorPositions, barn.barnLength, '💧', 'رطوبة');
    // ── حساسات الضغط ──
    _addSensors(eq, barn.hasPressureSensor, barn.pressureSensorCount,
      barn.pressureSensorPositions, barn.barnLength, '📏', 'ضغط');
    // ── حساسات سرعة الهواء ──
    _addSensors(eq, barn.hasAirSpeedSensor, barn.airSpeedSensorCount,
      barn.airSpeedSensorPositions, barn.barnLength, '🌀', 'سرعة');

    return VizConfig(
      barnLength: barn.barnLength,
      barnWidth: barn.barnWidth,
      barnHeight: barn.barnHeight,
      idealTemp: rec?.idealTemp ?? 30,
      outsideTemp: outT,
      outsideHumidity: outH,
      birdCount: birds,
      dayNumber: day,
      coolingPadDepth: barn.coolingPadLength > 0 ? barn.coolingPadLength : 10,
      coolingPadPlacement: VizCoolingPadPlacement.values[barn.coolingPadPlacement.index],
      curtainOpenPercent: 100,
      equipment: eq,
    );
  }

  void _addSensors(List<VizEquipment> eq, bool has, int count, String positions, double barnLen, String emoji, String prefix) {
    if (!has || count <= 0) return;
    final posList = positions.isNotEmpty ? positions.split('|') : <String>[];
    for (int i = 0; i < count; i++) {
      double yN = (i + 1) / (count + 1);
      if (posList.length > i) {
        final m = RegExp(r'(\d+)').firstMatch(posList[i]);
        if (m != null) {
          yN = (double.tryParse(m.group(1)!) ?? 0) / barnLen;
          yN = yN.clamp(0.05, 0.95);
        }
      }
      eq.add(VizEquipment(
        type: VizEquipType.sensor, label: '$emoji $prefix ${i + 1}',
        xNorm: 0.3 + (i % 2) * 0.4, // توزيع يسار/يمين المنتصف
        yNorm: yN,
      ));
    }
  }

  /// ترتيب الشفاطات: الأول وسط → الثاني يمين → الثالث شمال → ...
  static List<double> _centerAlternatePositions(int count) {
    if (count <= 0) return [];
    if (count == 1) return [0.5];
    final result = List<double>.filled(count, 0);
    // المواقع المتاحة موزعة بالتساوي
    final slots = List.generate(count, (i) => (i + 0.5) / count);
    // الأول = الوسط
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
}
