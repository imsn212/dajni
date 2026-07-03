// lib/pages/poultry_management/ventilation_program/services/ventilation_advisor.dart
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../models/barn_data.dart';
import '../ventilation_calculator/ventilation_math.dart';
import '../ventilation_calculator/felt_temperature_math.dart';

// ═══════════════════════════════════════════════════════════════════════
// اقتراحات اليوم — بدون بيانات فعلية (تلقائي 100%)
// ═══════════════════════════════════════════════════════════════════════

class DayRecommendation {
  final int dayNumber;
  final double idealTemp;
  final double idealHumidity;
  final double expectedWeightG;
  final double expectedFeedGPerBird;
  final double expectedWaterMlPerBird;
  final double requiredMinVent;
  final double stockingDensity;
  final double idealAirSpeed;
  final VentSchedule daySchedule;
  final VentSchedule nightSchedule;
  final String ventilationType;
  final String airDistribution;
  final double effectiveTemp;
  final double totalHeatProductionW;
  final double? heatingDeficitKW;
  final String coolingPadAdvice;
  final String inletAdvice;
  final double farmingTypeAdjustment;

  DayRecommendation({
    required this.dayNumber,
    required this.idealTemp,
    required this.idealHumidity,
    required this.expectedWeightG,
    required this.expectedFeedGPerBird,
    required this.expectedWaterMlPerBird,
    required this.requiredMinVent,
    required this.stockingDensity,
    required this.idealAirSpeed,
    required this.daySchedule,
    required this.nightSchedule,
    required this.ventilationType,
    required this.airDistribution,
    required this.effectiveTemp,
    required this.totalHeatProductionW,
    this.heatingDeficitKW,
    required this.coolingPadAdvice,
    required this.inletAdvice,
    required this.farmingTypeAdjustment,
  });
}

class VentSchedule {
  final String label;
  final String exhaustInstruction;
  final String ventMode;
  final double airSpeed;
  final double requiredVent;

  VentSchedule({
    required this.label,
    required this.exhaustInstruction,
    required this.ventMode,
    required this.airSpeed,
    required this.requiredVent,
  });
}

class SensorAnalysis {
  final int sensorIndex;
  final String position;
  final bool isOk;
  final bool isInBroodingZone;
  final String status;
  final double expectedTemp;
  final bool hasReading;
  final double? actualTemp;

  SensorAnalysis({
    required this.sensorIndex,
    required this.position,
    required this.isOk,
    required this.isInBroodingZone,
    required this.status,
    required this.expectedTemp,
    required this.hasReading,
    this.actualTemp,
  });
}

class DayAnalysis {
  final double score;
  final int dayNumber;
  final double idealTemp;
  final double maxOutsideTemp;
  final double minOutsideTemp;
  final double humidity;
  final double expectedWeightG;
  final double totalLiveWeightKg;
  final double requiredMinVent;
  final double totalAvailableVent;
  final VentSchedule daySchedule;
  final VentSchedule nightSchedule;
  final String? actualVentStatus;
  final List<String> actualVentWarnings;
  final List<SensorAnalysis> tempSensorAnalyses;
  final double stockingDensity;
  final double idealAirSpeed;
  final double achDay;
  final String achDayStatus;
  final double totalHeatProductionW;
  final String coolingPadRecommendation;
  final String inletStatus;
  final List<String> problems;
  final List<String> recommendations;
  final double? heatingDeficitKW;
  final double? avgInsideTemp;
  final double feltTemp;
  final String weightSource;   // 'وزن مدخل يدوياً' أو 'دليل السلالة'

  DayAnalysis({
    required this.score,
    required this.dayNumber,
    required this.idealTemp,
    required this.maxOutsideTemp,
    required this.minOutsideTemp,
    required this.humidity,
    required this.expectedWeightG,
    required this.totalLiveWeightKg,
    required this.requiredMinVent,
    required this.totalAvailableVent,
    required this.daySchedule,
    required this.nightSchedule,
    this.actualVentStatus,
    required this.actualVentWarnings,
    required this.tempSensorAnalyses,
    required this.stockingDensity,
    required this.idealAirSpeed,
    required this.achDay,
    required this.achDayStatus,
    required this.totalHeatProductionW,
    required this.coolingPadRecommendation,
    required this.inletStatus,
    required this.problems,
    required this.recommendations,
    this.heatingDeficitKW,
    this.avgInsideTemp,
    required this.feltTemp,
    this.weightSource = 'دليل السلالة',
  });
}

class VentilationAdvisor {

  /// اقتراحات اليوم — بدون بيانات فعلية
  /// يحسب الاقتراحات تلقائياً من: عمر + سلالة + بيانات العنبر + حرارة خارجية
  /// dayNumber يبدأ من 0 (يوم الاستلام)
  static DayRecommendation recommendDay({
    required BarnData barn,
    required int dayNumber,
    required double maxOutsideTemp,
    required double minOutsideTemp,
    required int birdCount,
    required BreedType breed,
    required double humidity,
  }) {
    final guide = BreedGuide.of(breed);
    // breed_guide يستخدم 1-35، نحن نستخدم 0-34
    final guideDay = dayNumber <= 0 ? 1 : dayNumber.clamp(1, 35);
    final expectedWeightG = guide.bodyWeightAt(guideDay);
    final idealTemp = guide.temperatureAt(guideDay);
    final idealHumidity = guide.humidityAt(guideDay);
    final idealAirSpeed = VentilationMath.getIdealAirSpeed(guideDay);
    final expectedFeedG = guide.dailyFeedAt(guideDay);
    // المياه ≈ 1.6-2.0 × العلف
    final expectedWaterMl = expectedFeedG * 1.8;

    final totalLiveWeightKg = (expectedWeightG * birdCount) / 1000.0;
    final stockingDensity = VentilationMath.calcStockingDensity(totalLiveWeightKg, barn.floorArea);
    final ventAdj = barn.farmingTypeVentAdjustment;

    final requiredMinVent = totalLiveWeightKg * VentilationMath.getMinVentPerKg(expectedWeightG / 1000.0) * ventAdj;

    // Day Schedule
    final requiredDayVent = VentilationMath.getRequiredVent(
      totalLiveWeightKg: totalLiveWeightKg,
      avgWeightKg: expectedWeightG / 1000.0,
      outsideTemp: maxOutsideTemp,
      idealTemp: idealTemp,
      idealAirSpeed: idealAirSpeed,
      crossSectionArea: barn.crossSectionArea,
      ageInDays: guideDay,
    ) * ventAdj;

    final dayFans = VentilationMath.calcRecommendedExhausts(
      requiredVent: requiredDayVent,
      exhaustCapacity: barn.avgExhaustCapacity,
      efficiency: barn.exhaustFanEfficiency,
      maxExhausts: barn.exhaustFanCount,
    );

    final daySchedule = VentSchedule(
      label: 'نهاراً (${maxOutsideTemp.toStringAsFixed(0)}°C)',
      exhaustInstruction: 'شغّل ${dayFans.$1} شفاط بنسبة ${dayFans.$2.toStringAsFixed(0)}%',
      ventMode: maxOutsideTemp > idealTemp ? 'تبريد / نفقية' : 'تهوية دنيا',
      airSpeed: VentilationMath.calcAirSpeed(requiredDayVent, barn.crossSectionArea),
      requiredVent: requiredDayVent,
    );

    // Night Schedule
    final requiredNightVent = VentilationMath.getRequiredVent(
      totalLiveWeightKg: totalLiveWeightKg,
      avgWeightKg: expectedWeightG / 1000.0,
      outsideTemp: minOutsideTemp,
      idealTemp: idealTemp,
      idealAirSpeed: idealAirSpeed,
      crossSectionArea: barn.crossSectionArea,
      ageInDays: guideDay,
    ) * ventAdj;

    final nightFans = VentilationMath.calcRecommendedExhausts(
      requiredVent: requiredNightVent,
      exhaustCapacity: barn.avgExhaustCapacity,
      efficiency: barn.exhaustFanEfficiency,
      maxExhausts: barn.exhaustFanCount,
    );

    final nightSchedule = VentSchedule(
      label: 'ليلاً (${minOutsideTemp.toStringAsFixed(0)}°C)',
      exhaustInstruction: 'شغّل ${nightFans.$1} شفاط بنسبة ${nightFans.$2.toStringAsFixed(0)}%',
      ventMode: minOutsideTemp < idealTemp ? 'تهوية دنيا' : 'تبريد',
      airSpeed: VentilationMath.calcAirSpeed(requiredNightVent, barn.crossSectionArea),
      requiredVent: requiredNightVent,
    );

    // Ventilation type
    String ventType;
    if (dayNumber <= 7) {
      ventType = 'تهوية دنيا (Minimum)';
    } else if (maxOutsideTemp > idealTemp + 3) {
      ventType = 'تهوية نفقية (Tunnel)';
    } else if (maxOutsideTemp > idealTemp) {
      ventType = 'تهوية انتقالية (Transitional)';
    } else {
      ventType = 'تهوية دنيا (Minimum)';
    }

    // Air distribution
    String airDist;
    if (dayNumber <= 14) {
      airDist = 'توجيه الفتحات لأعلى — منع سقوط الهواء البارد مباشرة على الكتاكيت';
    } else if (maxOutsideTemp > idealTemp) {
      airDist = 'فتح كامل — تدفق نفقي لأقصى سرعة هواء وتبريد';
    } else {
      airDist = 'توزيع متساوي — فتحات جانبية بزاوية 45°';
    }

    // Effective temp (wind chill)
    final dayAirSpeed = daySchedule.airSpeed;
    final effectiveTemp = FeltTemperatureMath.calcFeltTemperature(idealTemp, humidity, dayAirSpeed, guideDay);

    // Heat production
    final heatPerKg = expectedWeightG < 1000 ? 7.0 : 5.5;
    final totalHeatW = totalLiveWeightKg * heatPerKg;

    // Heating deficit
    double? heatingDeficitKW;
    if (minOutsideTemp < idealTemp) {
      final deltaT = idealTemp - minOutsideTemp;
      final double uVal;
      switch (barn.insulationLevel) {
        case InsulationLevel.excellent: uVal = 0.3;
        case InsulationLevel.average:   uVal = 0.5;
        case InsulationLevel.weak:      uVal = 0.8;
      }
      final buildingHeatLossW = (barn.floorArea * 2.5) * uVal * deltaT;
      final ventHeatLossW = requiredNightVent * 1.2 * 1000 * deltaT / 3600;
      final deficit = buildingHeatLossW + ventHeatLossW - totalHeatW;
      if (deficit > 0) heatingDeficitKW = deficit / 1000.0;
    }

    // Cooling pad advice
    final coolingPadAdvice = maxOutsideTemp > 30
        ? 'شغّل خلايا التبريد — راقب الرطوبة (لا تتعدى 80%)'
        : 'التبريد بالخلايا غير مطلوب حالياً';

    // Inlet advice
    final inletAdvice = dayNumber < 14
        ? 'فتحات ضيقة موجهة لأعلى — حماية منطقة التحضين من التيارات الباردة'
        : 'فتحات متوسطة — توزيع هواء متساوي على طول العنبر';

    return DayRecommendation(
      dayNumber: dayNumber,
      idealTemp: idealTemp,
      idealHumidity: idealHumidity,
      expectedWeightG: expectedWeightG,
      expectedFeedGPerBird: expectedFeedG,
      expectedWaterMlPerBird: expectedWaterMl,
      requiredMinVent: requiredMinVent,
      stockingDensity: stockingDensity,
      idealAirSpeed: idealAirSpeed,
      daySchedule: daySchedule,
      nightSchedule: nightSchedule,
      ventilationType: ventType,
      airDistribution: airDist,
      effectiveTemp: effectiveTemp,
      totalHeatProductionW: totalHeatW,
      heatingDeficitKW: heatingDeficitKW,
      coolingPadAdvice: coolingPadAdvice,
      inletAdvice: inletAdvice,
      farmingTypeAdjustment: ventAdj,
    );
  }

  static DayAnalysis analyzeDay({
    required BarnData barn,
    required int dayNumber,
    required double maxOutsideTemp,
    required double minOutsideTemp,
    required int birdCount,
    required double initialWeightGrams,
    required BreedType breed,
    required double humidity,
    required List<double> actualTempReadings,
    required List<double> actualHumidityReadings,
    required int actualExhaustsDay,
    required double actualDutyDay,
    required int actualExhaustsNight,
    required double actualDutyNight,
    double? averageWeightGrams,          // وزن فعلي اختياري — يفوق على دليل السلالة
  }) {
    final guide = BreedGuide.of(breed);
    final guideDay = dayNumber <= 0 ? 1 : dayNumber.clamp(1, 35);
    final breedWeightG = guide.bodyWeightAt(guideDay);

    // ✔️ استخدام الوزن الفعلي إن توفر؛ وإلا فدليل السلالة
    final effectiveWeightG = averageWeightGrams ?? breedWeightG;
    final usingManualWeight = averageWeightGrams != null;

    final idealTemp = guide.temperatureAt(guideDay);
    final idealAirSpeed = VentilationMath.getIdealAirSpeed(guideDay);
    
    final totalLiveWeightKg = (effectiveWeightG * birdCount) / 1000.0;
    final stockingDensity = VentilationMath.calcStockingDensity(totalLiveWeightKg, barn.floorArea);
    
    final ventAdj = barn.farmingTypeVentAdjustment;

    final requiredMinVent = totalLiveWeightKg * VentilationMath.getMinVentPerKg(effectiveWeightG / 1000.0) * ventAdj;
    
    final totalAvailableVent = barn.totalExhaustCapacity;
    
    // Day Schedule
    final requiredDayVent = VentilationMath.getRequiredVent(
      totalLiveWeightKg: totalLiveWeightKg,
      avgWeightKg: effectiveWeightG / 1000.0,
      outsideTemp: maxOutsideTemp,
      idealTemp: idealTemp,
      idealAirSpeed: idealAirSpeed,
      crossSectionArea: barn.crossSectionArea,
      ageInDays: guideDay,
    ) * ventAdj;
    
    final dayFans = VentilationMath.calcRecommendedExhausts(
      requiredVent: requiredDayVent,
      exhaustCapacity: barn.avgExhaustCapacity,
      efficiency: barn.exhaustFanEfficiency,
      maxExhausts: barn.exhaustFanCount,
    );
    
    final daySchedule = VentSchedule(
      label: 'نهاراً (${maxOutsideTemp.toStringAsFixed(1)}°C)',
      exhaustInstruction: 'شغّل ${dayFans.$1} شفاط بنسبة ${dayFans.$2.toStringAsFixed(0)}%',
      ventMode: maxOutsideTemp > idealTemp ? 'تبريد / نفقية' : 'تهوية دنيا',
      airSpeed: VentilationMath.calcAirSpeed(requiredDayVent, barn.crossSectionArea),
      requiredVent: requiredDayVent,
    );

    // Night Schedule
    final requiredNightVent = VentilationMath.getRequiredVent(
      totalLiveWeightKg: totalLiveWeightKg,
      avgWeightKg: effectiveWeightG / 1000.0,
      outsideTemp: minOutsideTemp,
      idealTemp: idealTemp,
      idealAirSpeed: idealAirSpeed,
      crossSectionArea: barn.crossSectionArea,
      ageInDays: guideDay,
    ) * ventAdj;
    
    final nightFans = VentilationMath.calcRecommendedExhausts(
      requiredVent: requiredNightVent,
      exhaustCapacity: barn.avgExhaustCapacity,
      efficiency: barn.exhaustFanEfficiency,
      maxExhausts: barn.exhaustFanCount,
    );
    
    final nightSchedule = VentSchedule(
      label: 'ليلاً (${minOutsideTemp.toStringAsFixed(1)}°C)',
      exhaustInstruction: 'شغّل ${nightFans.$1} شفاط بنسبة ${nightFans.$2.toStringAsFixed(0)}%',
      ventMode: minOutsideTemp < idealTemp ? 'تهوية دنيا' : 'تبريد',
      airSpeed: VentilationMath.calcAirSpeed(requiredNightVent, barn.crossSectionArea),
      requiredVent: requiredNightVent,
    );

    // Sensors
    final List<SensorAnalysis> tempSensors = [];
    final sensorPositions = barn.tempSensorPositionList;
    for (int i = 0; i < barn.tempSensorCount; i++) {
      final pos = i < sensorPositions.length ? sensorPositions[i] : 'غير محدد';
      final isBrooding = dayNumber <= 14 && (pos.contains('أول') || pos.contains('باب') || i == 0);
      
      final expectedT = isBrooding ? idealTemp : idealTemp + 1.0; 
      
      bool hasReading = i < actualTempReadings.length;
      double? actual = hasReading ? actualTempReadings[i] : null;
      
      bool isOk = true;
      String status = 'طبيعي';
      if (hasReading && actual != null) {
         if ((actual - expectedT).abs() > 2.0) {
            isOk = false;
            status = actual > expectedT ? 'حار جداً' : 'بارد جداً';
         } else if ((actual - expectedT).abs() > 1.0) {
            status = actual > expectedT ? 'يميل للحرارة' : 'يميل للبرودة';
         }
      }
      
      tempSensors.add(SensorAnalysis(
        sensorIndex: i + 1,
        position: pos,
        isOk: isOk,
        isInBroodingZone: isBrooding,
        status: status,
        expectedTemp: expectedT,
        hasReading: hasReading,
        actualTemp: actual,
      ));
    }

    final validInsideTemps = actualTempReadings.where((v) => v > 0).toList();
    final avgInsideTemp = validInsideTemps.isEmpty
        ? null
        : validInsideTemps.reduce((a, b) => a + b) / validInsideTemps.length;
    final thermalBaseTemp = avgInsideTemp ?? idealTemp;

    // ACH
    final achDay = VentilationMath.calcACH(requiredDayVent, barn.volume);
    final achDayStatus = VentilationMath.evaluateACH(achDay, maxOutsideTemp, idealTemp);
    final feltTemp = FeltTemperatureMath.calcFeltTemperature(
      thermalBaseTemp,
      humidity,
      daySchedule.airSpeed,
      guideDay,
    );

    // Heat Production
    // ✔️ استخدام الوزن الفعلي في حساب الحرارة
    final heatPerKg = effectiveWeightG < 1000 ? 7.0 : 5.5; 
    final totalHeatProductionW = totalLiveWeightKg * heatPerKg;
    
    // Insulation U-value (W/m²°C): ممتاز=0.3 / متوسط=0.5 / ضعيف=0.8
    final double uValue;
    switch (barn.insulationLevel) {
      case InsulationLevel.excellent:
        uValue = 0.3;
      case InsulationLevel.average:
        uValue = 0.5;
      case InsulationLevel.weak:
        uValue = 0.8;
    }
    
    // Heating Deficit
    double? heatingDeficitKW;
    if (minOutsideTemp < idealTemp) {
        final deltaT = idealTemp - minOutsideTemp;
        // مساحة الغلاف = أرضية + جدران + سقف (تقريباً ضعفي مساحة الأرضية)
        final envelopeArea = barn.floorArea * 2.5;
        final buildingHeatLossW = envelopeArea * uValue * deltaT;
        final ventHeatLossW = requiredNightVent * 1.2 * 1000 * deltaT / 3600;
        final requiredHeatW = buildingHeatLossW + ventHeatLossW;
        final deficitW = requiredHeatW - totalHeatProductionW;
        if (deficitW > 0) {
            heatingDeficitKW = deficitW / 1000.0;
        }
    }

    // Actual vent status
    // ✅ إصلاح: استخدام avgExhaustCapacity
    final actualDayVentM3h = VentilationMath.calcActualVentilation(
      count: actualExhaustsDay,
      capacityM3h: barn.avgExhaustCapacity,
      efficiency: barn.exhaustFanEfficiency,
      dutyPercent: actualDutyDay,
    );
    final actualNightVentM3h = VentilationMath.calcActualVentilation(
      count: actualExhaustsNight,
      capacityM3h: barn.avgExhaustCapacity,
      efficiency: barn.exhaustFanEfficiency,
      dutyPercent: actualDutyNight,
    );
    
    final actualVentStatus = "نهاراً: ${actualDayVentM3h.toStringAsFixed(0)} | ليلاً: ${actualNightVentM3h.toStringAsFixed(0)}";
    
    List<String> actualVentWarnings = [];
    if (actualExhaustsDay > 0 || actualDutyDay > 0) {
      if (actualDayVentM3h < requiredDayVent * 0.8) {
        actualVentWarnings.add("التهوية الفعلية نهاراً أقل من المطلوب");
      }
      if (actualDayVentM3h > requiredDayVent * 1.5 && maxOutsideTemp < idealTemp) {
        actualVentWarnings.add("التهوية نهاراً أعلى من المطلوب وقد تسبب إجهاد برد");
      }
    }

    // ✅ إضافة: تحذيرات التهوية الليلية
    if (actualExhaustsNight > 0 || actualDutyNight > 0) {
      if (actualNightVentM3h < requiredNightVent * 0.7) {
        actualVentWarnings.add("التهوية الفعلية ليلاً أقل من الحد الأدنى — خطر تراكم غازات");
      }
      if (actualNightVentM3h > requiredNightVent * 2.0 && minOutsideTemp < idealTemp - 3) {
        actualVentWarnings.add("التهوية ليلاً مفرطة — خطر إجهاد برد على الطيور");
      }
    }

    List<String> problems = [];
    List<String> recs = [];
    
    // ✅ تحسين: تقييم مرجح حسب الخطورة
    double score = 100;

    if (heatingDeficitKW != null && heatingDeficitKW > 0) {
        problems.add('يوجد عجز حراري متوقع ليلاً.');
        recs.add('شغل الهيترات ليلاً لتعويض العجز الحراري (${heatingDeficitKW.toStringAsFixed(1)} kW).');
        score -= heatingDeficitKW > 5 ? 20 : 12;
    }
    
    if (stockingDensity > 39) {
        problems.add('كثافة التسكين تجاوزت الحد المسموح (${stockingDensity.toStringAsFixed(1)} كجم/م²).');
        recs.add('توفير سرعة هواء عالية لتفادي الإجهاد الحراري.');
        score -= 15;
    } else if (stockingDensity > 33) {
        problems.add('كثافة التسكين مرتفعة (${stockingDensity.toStringAsFixed(1)} كجم/م²).');
        recs.add('مراقبة سلوك القطيع بعناية وزيادة التهوية عند الحاجة.');
        score -= 8;
    }
    
    bool sensorsError = tempSensors.any((s) => s.hasReading && !s.isOk);
    if (sensorsError) {
        final errorCount = tempSensors.where((s) => s.hasReading && !s.isOk).length;
        problems.add('$errorCount حساس/حساسات حرارة خارج المعدل الطبيعي.');
        recs.add('تأكد من توزيع الهواء بشكل جيد داخل العنبر وعدم وجود مناطق ركود (Dead Zones).');
        score -= errorCount * 8;
    }
    
    if (avgInsideTemp != null && feltTemp > idealTemp + 3) {
        problems.add('الحرارة المحسوسة داخل العنبر أعلى من المثالي.');
        recs.add('زِد سرعة الهواء تدريجياً وراقب الرطوبة وسلوك القطيع.');
        score -= 20;
    } else if (avgInsideTemp != null && feltTemp < idealTemp - 3) {
        problems.add('الحرارة المحسوسة داخل العنبر أقل من المثالي.');
        recs.add('ارجع للتهوية الدنيا وشغّل التدفئة حتى تصل حرارة العنبر للمدى المطلوب.');
        score -= 18;
    }

    if (maxOutsideTemp > 35) {
        problems.add('حرارة خارجية مرتفعة جداً (${maxOutsideTemp.toStringAsFixed(0)}°C).');
        recs.add('استعد لتشغيل تبريد أو تهوية إضافية، لكن اجعل القرار النهائي على قراءة حرارة العنبر.');
        score -= 8;
    } else if (maxOutsideTemp > 30 && humidity > 75) {
        recs.add('الجو الخارجي دافئ والرطوبة مرتفعة؛ راقب حرارة العنبر قبل زيادة التبريد.');
    }

    // ✅ إضافة: توصيات فترة التحضين
    if (dayNumber <= 7) {
      recs.add('فترة تحضين حرجة — تأكد من حرارة 32-34°C عند مستوى الكتاكيت.');
      if (maxOutsideTemp < idealTemp - 5) {
        recs.add('الجو بارد — شغّل الهيترات وأغلق الشبابيك للحفاظ على الحرارة.');
      }
    }

    // ✅ إضافة: تحذير التغير المفاجئ بين النهار والليل
    final dayNightDiff = maxOutsideTemp - minOutsideTemp;
    if (dayNightDiff > 12) {
      problems.add('فرق حراري كبير بين النهار والليل (${dayNightDiff.toStringAsFixed(0)}°C).');
      recs.add('اضبط الشفاطات بشكل مختلف للنهار والليل — استخدم Timer ليلاً.');
      score -= 8;
    }

    // ✅ إضافة: تحذيرات الرطوبة
    if (humidity > 80) {
      problems.add('الرطوبة مرتفعة جداً (${humidity.toStringAsFixed(0)}%) — خطر تراكم الأمونيا.');
      recs.add('زِد التهوية الدنيا وأوقف خلايا التبريد إن كانت تعمل.');
      score -= 15;
    } else if (humidity < 40) {
      problems.add('الرطوبة منخفضة جداً (${humidity.toStringAsFixed(0)}%) — خطر جفاف الجهاز التنفسي.');
      recs.add('قلل التهوية قليلاً أو شغّل خلايا التبريد لزيادة الرطوبة.');
      score -= 10;
    }

    if (actualVentWarnings.isNotEmpty) score -= actualVentWarnings.length * 5;
    
    score = score.clamp(0, 100);

    return DayAnalysis(
      score: score,
      dayNumber: dayNumber,
      idealTemp: idealTemp,
      maxOutsideTemp: maxOutsideTemp,
      minOutsideTemp: minOutsideTemp,
      humidity: humidity,
      expectedWeightG: effectiveWeightG,
      totalLiveWeightKg: totalLiveWeightKg,
      requiredMinVent: requiredMinVent,
      totalAvailableVent: totalAvailableVent,
      daySchedule: daySchedule,
      nightSchedule: nightSchedule,
      actualVentStatus: actualVentStatus,
      actualVentWarnings: actualVentWarnings,
      tempSensorAnalyses: tempSensors,
      stockingDensity: stockingDensity,
      idealAirSpeed: idealAirSpeed,
      achDay: achDay,
      achDayStatus: achDayStatus,
      totalHeatProductionW: totalHeatProductionW,
      coolingPadRecommendation: maxOutsideTemp > 30 && (avgInsideTemp == null || avgInsideTemp > idealTemp + 1)
          ? (humidity > 75
              ? 'خلايا التبريد بحذر شديد — الرطوبة مرتفعة (تشغيل متقطع فقط)'
              : 'استخدم خلايا التبريد لتخفيض الحرارة (راقب الرطوبة < 80%)')
          : 'التبريد بالخلايا غير مطلوب حالياً',
      inletStatus: dayNumber < 14
          ? 'توجيه الفتحات لأعلى لمنع سقوط الهواء البارد المباشر على الكتاكيت'
          : (maxOutsideTemp > idealTemp + 3
              ? 'فتح كامل — تدفق نفقي لأقصى سرعة هواء وتبريد'
              : 'توزيع الهواء بشكل متساوي — فتحات بزاوية 45°'),
      problems: problems,
      recommendations: recs.isEmpty ? ['التهوية والبيئة ممتازة، استمر على نفس الإعدادات. 👍'] : recs,
      heatingDeficitKW: heatingDeficitKW,
      avgInsideTemp: avgInsideTemp,
      feltTemp: feltTemp,
      weightSource: usingManualWeight
          ? 'وزن مدخل يدوياً (${effectiveWeightG.toStringAsFixed(0)} جرام)'
          : 'دليل السلالة (${effectiveWeightG.toStringAsFixed(0)} جرام)',
    );
  }
}
