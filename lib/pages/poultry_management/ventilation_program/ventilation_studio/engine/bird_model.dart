// bird_model.dart
// نموذج حالة القطيع الحرارية والتهوية الدنيا والإنتاج الحراري حسب السلالة والعمر (0-42 يوم)

import 'dart:math' as math;
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../../models/barn_data.dart';
import '../../ventilation_calculator/thermal_math.dart';
import '../../ventilation_calculator/ventilation_math.dart';
import 'materials.dart';

class BirdState {
  final BreedType breed;
  final int day;
  final int birdCount;
  final FarmingType farmingType;
  final double weightKg;
  final double guideWeightKg;
  final bool isManualWeight;
  final double targetTemp;
  final double targetRh;
  final double feedGPerBird;
  final double waterMlPerBird;
  final double idealAirSpeed;
  final double minVentPerBird;
  final double minVentPerKg;
  final double minVentCmh;
  final double summerMaxVentCmh;
  final double fcrTarget;
  final String feedPhase;
  final double comfortSigma;

  const BirdState({
    required this.breed,
    required this.day,
    required this.birdCount,
    required this.farmingType,
    required this.weightKg,
    required this.guideWeightKg,
    required this.isManualWeight,
    required this.targetTemp,
    required this.targetRh,
    required this.feedGPerBird,
    required this.waterMlPerBird,
    required this.idealAirSpeed,
    required this.minVentPerBird,
    required this.minVentPerKg,
    required this.minVentCmh,
    required this.summerMaxVentCmh,
    required this.fcrTarget,
    required this.feedPhase,
    required this.comfortSigma,
  });

  double get totalWeightKg => weightKg * birdCount;

  factory BirdState.of(
    BreedType breed,
    int day,
    int birdCount,
    FarmingType farmingType, {
    double? manualWeightG,
  }) {
    final guide = BreedGuide.of(breed);
    final clampedDay = day.clamp(0, 42);

    double guideW = guide.bodyWeightAt(clampedDay);
    if (day > 42) {
      final w41 = guide.bodyWeightAt(41);
      final w42 = guide.bodyWeightAt(42);
      guideW = w42 + math.max(50.0, w42 - w41) * (day - 42);
    }

    final guideWeightKg = guideW / 1000.0;
    final hasManual = manualWeightG != null && manualWeightG > 0;
    final weightKg = hasManual ? manualWeightG / 1000.0 : guideWeightKg;

    final targetT = guide.temperatureAt(clampedDay);
    final targetRh = guide.humidityAt(clampedDay);
    final feed = guide.dailyFeedAt(clampedDay);
    final water = guide.waterMlPerBird(clampedDay, ambientTempC: targetT);
    final idealSpeed = guide.idealAirSpeedMs(clampedDay);

    final minPerBird = VentilationMath.getMinVentPerBird(weightKg);
    final minPerKg = VentilationMath.getMinVentPerKg(weightKg);
    final adj = farmingType == FarmingType.battery ? 1.15 : 1.0;
    final minVentCmh = birdCount * minPerBird * adj;
    final summerMaxVentCmh = birdCount * guide.summerMaxVentCmhPerBird(clampedDay) * adj;

    final double sigma = day <= 7 ? 1.2 : (day <= 21 ? 1.8 : 2.5);

    return BirdState(
      breed: breed,
      day: day,
      birdCount: birdCount,
      farmingType: farmingType,
      weightKg: weightKg,
      guideWeightKg: guideWeightKg,
      isManualWeight: hasManual,
      targetTemp: targetT,
      targetRh: targetRh,
      feedGPerBird: feed,
      waterMlPerBird: water,
      idealAirSpeed: idealSpeed,
      minVentPerBird: minPerBird,
      minVentPerKg: minPerKg,
      minVentCmh: minVentCmh,
      summerMaxVentCmh: summerMaxVentCmh,
      fcrTarget: guide.fcrTarget(clampedDay),
      feedPhase: guide.feedPhaseAt(clampedDay),
      comfortSigma: sigma,
    );
  }

  /// إجمالي الحرارة الكلية للقطيع (وات) عند درجة الحرارة المحيطة T
  double totalHeatWatts(double tempC) {
    if (birdCount <= 0 || weightKg <= 0) return 0.0;
    final dt = 20.0 - tempC;
    final factor = (1.0 + 4e-5 * dt * dt * dt).clamp(0.7, 1.4);
    final perBird = 10.62 * math.pow(weightKg, 0.75) * factor;
    return birdCount * perBird;
  }

  /// نسبة الحرارة المحسوسة من الكلية باستخدام ThermalMath
  double sensibleFraction(double tempC) {
    final total = ThermalMath.birdHeatProductionWatts(weightKg);
    if (total <= 0) return 0.7;
    return (ThermalMath.sensibleHeatWatts(weightKg, tempC) / total).clamp(0.35, 0.80);
  }

  /// الحرارة المحسوسة للقطيع (وات)
  double sensibleHeatWatts(double tempC) => totalHeatWatts(tempC) * sensibleFraction(tempC);

  /// الحرارة الكامنة للقطيع (وات)
  double latentHeatWatts(double tempC) => totalHeatWatts(tempC) * (1.0 - sensibleFraction(tempC));

  /// معدل إنتاج بخار الماء من الطيور والفرشة (kg/s)
  double moistureProductionKgPerSec(double tempC) {
    final litterFactor = farmingType == FarmingType.battery ? 1.1 : 1.3;
    return (latentHeatWatts(tempC) / PhysicsConstants.hfgWater) * litterFactor;
  }

  /// معدل إنتاج ثاني أكسيد الكربون (m³/h)
  double co2ProductionM3PerHour(double tempC) {
    return 0.185 * (totalHeatWatts(tempC) / 1000.0);
  }
}
