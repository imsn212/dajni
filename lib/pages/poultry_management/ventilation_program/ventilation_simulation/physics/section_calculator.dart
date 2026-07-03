// section_calculator.dart — حسابات بيئية لكل شريحة من العنبر (V2)
// يحسب الحرارة والرطوبة وسرعة الهواء والضغط بناءً على:
// عدد الشبابيك المفتوحة ونسبة الفتح + الشفاطات الشغالة + خلايا التبريد
// + الهيترات الشغالة + مراوح التقليب + Dead Zones
import 'dart:math';
import '../models/viz_data.dart';
import '../../ventilation_calculator/thermal_math.dart';
import '../../ventilation_calculator/cooling_pad_math.dart';
import '../../ventilation_calculator/ventilation_math.dart';
import '../../ventilation_calculator/inlet_math.dart';

class SectionCalculator {
  final VizConfig config;
  late List<BarnSection> sections;
  final int sectionCount;

  SectionCalculator({required this.config})
    : sectionCount = (config.barnLength / 5).clamp(6, 25).toInt() {
    _buildSections();
  }

  void _buildSections() {
    final step = config.barnLength / sectionCount;
    sections = List.generate(sectionCount, (i) => BarnSection(
      index: i,
      startMeter: i * step,
      endMeter: (i + 1) * step,
    ));
    recalculate();
  }

  /// إعادة حساب كل الشرائح
  void recalculate() {
    final fans = config.fans;
    final windows = config.windows;
    final heaters = config.heaters;
    final totalFanCount = max(fans.length, 1);
    final runningFans = fans.where((f) => f.isRunning).length;
    final runningFanList = fans.where((f) => f.isRunning).toList();

    // ── إجمالي سعة الشفاطات الشغالة (م³/ساعة) ──
    final activeCapacity = runningFanList.fold(0.0, (s, f) => s + f.capacityCMH);

    // ── حساب مساحة الشبابيك المفتوحة ──
    final openWindows = windows.where((w) => w.isRunning && w.openPercent > 0).toList();
    final totalWindowArea = openWindows.fold(0.0, (sum, w) {
      return sum + 0.72 * (w.openPercent / 100);
    });

    // ── سرعة الهواء الإجمالية من الشفاطات ──
    final fanAirSpeed = activeCapacity > 0
        ? VentilationMath.calcAirSpeed(activeCapacity, config.crossSectionArea)
        : 0.0;

    // ── سرعة الهواء عند الشبابيك ──
    final windowInletSpeed = totalWindowArea > 0 && activeCapacity > 0
        ? InletMath.inletAirSpeed(activeCapacity, totalWindowArea)
        : 0.0;

    final hasPad = config.hasCoolingPad;
    final padRatio = config.coolingPadDepth / max(config.barnLength, 1);

    // ── الضغط الساكن ──
    final basePressure = totalWindowArea > 0 && activeCapacity > 0
        ? InletMath.estimateStaticPressure(windowInletSpeed) * -1.0
        : -5.0;

    // ── وزن الطائر (منحنى أُسي تقريبي أدق من الخطي) ──
    // الصيغة: W(d) ≈ 42 × (d+1)^2.2 × معامل التباطؤ — تقريب عملي
    final day = config.dayNumber.clamp(1, 42);
    final birdWeightKg = (42 * pow(day + 1, 2.2) * 0.0018).clamp(0.042, 3.2);

    // ── الحرارة الكلية من الطيور (ThermalMath CIGR formula) ──
    final totalHeatWatts = ThermalMath.totalHeatProductionWatts(config.birdCount, birdWeightKg);

    // ── حرارة Sensible فقط (تسخن الهواء) ──
    // نسبة Sensible تقل مع ارتفاع الحرارة (يزداد التبخر)
    final outsideT = config.outsideTemp;
    final sensibleRatio = outsideT < 20
        ? 0.75
        : (0.75 - (outsideT - 20) * 0.015).clamp(0.30, 0.75);
    final sensibleHeatWatts = totalHeatWatts * sensibleRatio;

    // ── ارتفاع الحرارة من الطيور عبر العنبر ──
    // ΔT = Q_sensible / (massFlowRate × Cp)
    // Cp_air ≈ 0.335 Wh/(m³.K) × activeCapacity(m³/h) = W/K
    final airflowForHeat = max(activeCapacity, config.barnLength * config.crossSectionArea * 0.5);
    final totalBirdHeatIncrease = sensibleHeatWatts / (airflowForHeat * 0.335);

    // ── رطوبة من الطيور (إنتاج بخار الماء) ──
    // إنتاج بخار الماء ≈ 0.7 × إجمالي الحرارة / 2450 (kJ/kg التبخر) → g/s لكل طائر
    final latentHeatWatts = totalHeatWatts * (1 - sensibleRatio);
    final moistureProductionGS = latentHeatWatts / 2450.0; // g/s للقطيع كله
    // ارتفاع الرطوبة بالنسبة المئوية على طول العنبر
    // Δrh% ≈ (moisture_g/s × 3600) / (airflow_m³/h × air_density × w_ratio_factor)
    final humidityRiseTotal = (moistureProductionGS * 3600) / max(airflowForHeat * 1.2, 1) * 0.1;

    // ── إجمالي قدرة التدفئة من الهيترات ──
    final runningHeaters = heaters.where((h) => h.isRunning).toList();

    // ── مراوح التقليب (تقلل التباين الحراري) ──
    final circFans = config.equipment
        .where((e) => e.type == VizEquipType.circulationFan && e.isRunning)
        .toList();
    final hasCircFans = circFans.isNotEmpty;

    for (final s in sections) {
      final depth = s.midMeter / config.barnLength; // 0=باب, 1=شفاطات

      // ── 1. درجة الحرارة ──

      // أ) تبريد خلايا التبريد (في الجزء الأول من العنبر)
      double padCooling = 0;
      if (hasPad && depth < padRatio) {
        final expectedAfterPad = CoolingPadMath.expectedTempAfterPad(
          config.outsideTemp, config.outsideHumidity);
        final maxDrop = config.outsideTemp - expectedAfterPad;
        padCooling = maxDrop * (1.0 - depth / padRatio);
      }

      // ب) تراكم حرارة الطيور تدريجياً
      final birdHeat = depth * totalBirdHeatIncrease;

      // ج) تأثير الهيترات — كل هيتر يرفع حرارة الشريحة القريبة منه
      double heaterContrib = 0;
      for (final heater in runningHeaters) {
        final dist = (depth - heater.yNorm).abs();
        if (dist < 0.12) {
          // افتراض قدرة 50,000 BTU = 14.6 kW لكل هيتر
          final heaterKW = 14.6;
          // تأثير الهيتر يتناقص مع المسافة (Gaussian decay)
          final influence = exp(-pow(dist / 0.06, 2));
          heaterContrib += (heaterKW * 1000 / (airflowForHeat * 0.335)) * influence;
        }
      }

      final baseTemp = config.actualInsideTemp ?? config.outsideTemp;

      // الحرارة الإجمالية للشريحة
      s.temperature = baseTemp - padCooling + birdHeat + heaterContrib;

      // د) مراوح التقليب تُقلل التباين الحراري
      if (hasCircFans) {
        // كل مروحة تقليب تقرّب الحرارة من المتوسط في نصف قطر 20م
        for (final cf in circFans) {
          final dist = (depth - cf.yNorm).abs();
          if (dist < 0.15) {
            final avgTemp = baseTemp + totalBirdHeatIncrease * 0.5;
            final mixRatio = (1 - dist / 0.15) * 0.3; // 30% mixing
            s.temperature = s.temperature * (1 - mixRatio) + avgTemp * mixRatio;
          }
        }
      }

      // ── 2. سرعة الهواء (نموذج محسن) ──
      if (runningFans == 0) {
        // بدون شفاطات — حركة هواء طبيعية ضئيلة
        s.airSpeed = 0.05 + depth * 0.03;
      } else if (depth < 0.5) {
        // المرحلة 1: الهواء يدخل من الشبابيك ويتوزع أفقياً
        // السرعة تبدأ قوية عند الشبابيك ثم تتباطأ في المنتصف
        final inletEffect = windowInletSpeed.clamp(0.0, 4.0);
        final decayFactor = 1.0 - (depth / 0.5) * 0.6; // تراجع 60% حتى المنتصف
        final pullFactor = fanAirSpeed * (depth / 0.5) * 0.2; // سحب خفيف للشفاطات
        s.airSpeed = (inletEffect * decayFactor + pullFactor).clamp(0.05, 4.5);
      } else {
        // المرحلة 2: سحب قوي نحو الشفاطات
        final progress = (depth - 0.5) / 0.5; // 0=منتصف, 1=نهاية
        final accel = 1.0 + progress * 2.5; // تسارع تصاعدي
        final fanFraction = runningFans / totalFanCount;
        s.airSpeed = (fanAirSpeed * accel * fanFraction).clamp(0.05, 5.0);
      }

      // تأثير مراوح التقليب على السرعة المحلية
      if (hasCircFans) {
        for (final cf in circFans) {
          final dist = (depth - cf.yNorm).abs();
          if (dist < 0.10) {
            // مروحة التقليب ترفع السرعة المحلية
            final boost = 0.5 * (1 - dist / 0.10);
            s.airSpeed = (s.airSpeed + boost).clamp(0.05, 5.0);
          }
        }
      }

      // ── 3. Dead Zone — منطقة ركود ──
      // شريحة تعتبر Dead Zone إذا كانت سرعة الهواء < 0.15 م/ث وهناك تهوية كافية
      s.isDeadZone = runningFans > 0 && s.airSpeed < 0.15;

      // ── 4. الرطوبة ──
      double padHumidity = 0;
      if (hasPad && depth < padRatio) {
        // خلايا التبريد تضيف رطوبة في الجزء الأمامي
        padHumidity = 15.0 * (1 - depth / padRatio);
      }
      // الطيور تضيف رطوبة تراكمياً (نسبة من الإجمالي)
      final birdHumidity = depth * humidityRiseTotal;
      s.humidity = (config.outsideHumidity + padHumidity + birdHumidity).clamp(30.0, 92.0);

      // ── 5. الحرارة المحسوسة (ThermalMath) ──
      s.effectiveTemp = ThermalMath.getEffectiveTemp(
          s.temperature, s.humidity, s.airSpeed, config.dayNumber);

      // ── 6. الضغط ──
      // يتراكم من الباب (ضغط صفر تقريباً) نحو الشفاطات (ضغط سلبي أقوى)
      s.pressure = basePressure * (0.2 + depth * 0.8);

      // ── 7. معدل التبخر ──
      s.evapRate = (s.airSpeed * 0.85 * (100 - s.humidity) / 100
              * config.crossSectionArea / 1000)
          .clamp(0.0, 25.0);
    }
  }
}
