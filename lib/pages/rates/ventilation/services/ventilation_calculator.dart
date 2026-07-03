// ventilation_calculator.dart
// معادلات التهوية — المصدر: Aviagen / Ross Broiler Management Manual & MWPS-32

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import 'ventilation_analysis_result.dart';

class VentilationCalculator {

  // ─── م³/ساعة لكل كجم وزن حي (Minimum Ventilation) ───────────
  // Interpolation دقيق للتهوية الدنيا بناءً على جداول Aviagen الحديثة
  static double getMinVentPerKg(double avgWeightKg) {
    if (avgWeightKg <= 0.1) {
      return 1.22;
    }
    if (avgWeightKg >= 4.0) {
      return 0.60;
    }
    
    final points = [
      MapEntry(0.1, 1.22),
      MapEntry(0.5, 1.15),
      MapEntry(1.0, 1.00),
      MapEntry(2.0, 0.90),
      MapEntry(3.0, 0.80),
      MapEntry(4.0, 0.60),
    ];
    
    for (int i = 0; i < points.length - 1; i++) {
      if (avgWeightKg >= points[i].key && avgWeightKg <= points[i + 1].key) {
        final w1 = points[i].key;
        final v1 = points[i].value;
        final w2 = points[i + 1].key;
        final v2 = points[i + 1].value;
        return v1 + (v2 - v1) * ((avgWeightKg - w1) / (w2 - w1));
      }
    }
    return 0.60;
  }

  // ─── التهوية المطلوبة (Required Ventilation) ديناميكية ────────
  // تحسب بناءً على حرارة الجو الخارجي لتحديد النمط (Minimum / Transition / Tunnel)
  static double getRequiredVent(
    double totalLiveWeight,
    double avgWeightKg,
    double outsideTemp,
    double idealTemp,
    double idealAirSpeed,
    double crossSectionArea
  ) {
    // 1. التهوية الدنيا (Minimum) لحفظ الأكسجين وتقليل الرطوبة
    final minVent = totalLiveWeight * getMinVentPerKg(avgWeightKg);
    
    // 2. التهوية القصوى (Tunnel) للوصول لسرعة الهواء المثالية
    double maxVent;
    if (crossSectionArea > 0) {
      maxVent = idealAirSpeed * crossSectionArea * 3600;
    } else {
      // الحد الأقصى في حال عدم وجود مساحة مقطع (تقريبي: 5 إلى 10 حسب الوزن)
      double maxVentRate = avgWeightKg < 1.0 ? 5.0 : 10.0;
      maxVent = totalLiveWeight * maxVentRate;
    }

    // التأكد دائماً أن التهوية القصوى لا تقل عن الدنيا
    maxVent = math.max(maxVent, minVent);

    // إذا كان الجو الخارجي أبرد بكثير من المطلوب -> تهوية دنيا
    if (outsideTemp <= idealTemp - 5) {
      return minVent;
    } 
    // إذا كان الجو الخارجي أحر من المطلوب -> تهوية نفقية أو أقصى تهوية للتبريد
    else if (outsideTemp >= idealTemp + 2) {
      return maxVent;
    } 
    // بينهما (التهوية الانتقالية Transition) نستخدم Interpolation خطي
    else {
      final ratio = (outsideTemp - (idealTemp - 5)) / 7.0; // 7 هو الفرق بين (ideal+2) و (ideal-5)
      return minVent + ratio * (maxVent - minVent);
    }
  }

  // ─── سرعة الهواء المثالية حسب العمر (م/ثانية) ───────────────────
  static double getIdealAirSpeed(int ageInDays) {
    if (ageInDays <= 7) {
      return 0.15; // تجنب التيارات
    }
    if (ageInDays <= 14) {
      return 0.50; // انتقال تدريجي
    }
    if (ageInDays <= 21) {
      return 1.00;
    }
    if (ageInDays <= 28) {
      return 2.00;
    }
    return 3.00;                      // أقصى تأثير للتبريد (Wind chill) للأعمار الكبيرة
  }

  // ══════════════════════════════════════════════
  // دوال الحساب الأساسية
  // ══════════════════════════════════════════════

  static double calcACHFromM3h(double m3h, double houseVolumeM3) {
    if (houseVolumeM3 <= 0) {
      return 0;
    }
    return m3h / houseVolumeM3;
  }

  static double calcAirSpeedFromM3h(double m3h, double widthM, double heightM) {
    final area = widthM * heightM;
    if (area <= 0) {
      return 0;
    }
    return m3h / 3600 / area;
  }

  static double calcTotalInletArea(int count, double widthM, double heightM) =>
      count * widthM * heightM;

  static double calcInletAirSpeed(double m3h, double inletAreaM2) {
    if (inletAreaM2 <= 0) {
      return 0;
    }
    return m3h / 3600 / inletAreaM2;
  }

  // ─── التدفئة (لصفحة الحسابات البسيطة للتدفئة) ────────────────
  static double calcHeatingBTU(double areaSqFt) {
    return areaSqFt * 50.0;
  }

  // ── الحرارة المحسوسة وإنتاج الطاقة (Heat Production) ──────────
  
  /// يحسب الحرارة المحسوسة (Effective Temp) بناءً على الحرارة الفعلية، الرطوبة، وسرعة الهواء
  static double getEffectiveTemp(double actualTemp, double humidity, double airSpeedMs, int ageInDays) {
    final rhEffect = (humidity - 50) / 10.0;
    double windChillFactor = 2.5; 
    if (ageInDays <= 7) {
      windChillFactor = 5.0; 
    } else if (ageInDays <= 14) {
      windChillFactor = 4.0;
    } else if (ageInDays <= 21) {
      windChillFactor = 3.0;
    }

    double windChill = 0.0;
    if (airSpeedMs > 0.3) {
      windChill = (airSpeedMs - 0.3) * windChillFactor;
    }
    
    return actualTemp + rhEffect - windChill;
  }

  /// حساب الحرارة التي ينتجها الطائر الواحد بالوات (Watts)
  /// مبني على قانون (CIGR) لطيور التسمين
  static double getBirdHeatProductionWatts(double weightKg) {
    if (weightKg <= 0) return 0;
    // 10.62 * weight^0.75 Watts per bird (approximated total heat production at thermoneutrality)
    return 10.62 * math.pow(weightKg, 0.75);
  }

  // ─── تحويل الوحدات ─────────────────────────────────────────────────
  static double cfmToM3PerHour(double cfm) => cfm * 1.69901;
  static double m3PerHourToCFM(double m3h) => m3h * 0.58858;

  // ══════════════════════════════════════════════
  // التحليل الذكي الشامل
  // ══════════════════════════════════════════════
  static VentilationAnalysisResult analyze({
    required int birdCount,
    required int age,
    required double avgWeightKg,
    required double houseLength,
    required double houseWidth,
    required double houseHeight,
    required double insideTemp,
    required double outsideTempDay,
    required double outsideTempNight,
    required double humidity,
    double? currentVentM3h,
    required int fanCount,
    required double fanCapacityM3h,
    required double fanEfficiency, // %
    required double dutyPercent,   // %
    double? dailyFeedKg,
    int? inletCount,
    double? inletWidth,
    double? inletHeight,
    double? coolingPadLength,
    double? coolingPadHeight,
    BreedType breed = BreedType.ross308,
  }) {
    final houseVolume     = houseLength * houseWidth * houseHeight;
    final floorArea       = houseLength * houseWidth;
    final crossSection    = houseWidth * houseHeight;
    final totalLiveWeight = birdCount * avgWeightKg;
    final idealTemp       = BreedGuide.of(breed).temperatureAt(age);
    final idealSpeed      = getIdealAirSpeed(age);

    // التهوية المطلوبة (الحد الأدنى والأقصى والنهار والليل)
    final requiredMin = totalLiveWeight * getMinVentPerKg(avgWeightKg);
    final dayRequiredVent = getRequiredVent(totalLiveWeight, avgWeightKg, outsideTempDay, idealTemp, idealSpeed, crossSection);
    final nightRequiredVent = getRequiredVent(totalLiveWeight, avgWeightKg, outsideTempNight, idealTemp, idealSpeed, crossSection);
    
    // المرجع للتقييم: نعتبر احتياج النهار هو المقياس القياسي الأقصى
    final requiredMax = math.max(dayRequiredVent, nightRequiredVent);
    
    // المراوح المطلوبة
    double fansRequiredMin = 0.0;
    double fansRequiredMax = 0.0;
    final effectiveFanCapacity = fanCapacityM3h * (fanEfficiency / 100.0);
    if (effectiveFanCapacity > 0) {
      fansRequiredMin = requiredMin / effectiveFanCapacity;
      fansRequiredMax = requiredMax / effectiveFanCapacity;
    }

    // التهوية الحالية لتقييم الـ status
    // استخدام outsideTempDay كمرجع للتقييم الأساسي إلا لو كنا ليلاً (غير متوفر كمدخل الآن) 
    // للتبسيط، سنقيس أداء التهوية الحالي مقابل ما تتطلبه درجة حرارة العنبر الحالية 
    final currentRequiredVent = getRequiredVent(totalLiveWeight, avgWeightKg, insideTemp, idealTemp, idealSpeed, crossSection);
    final reqPerKgMin = getMinVentPerKg(avgWeightKg);

    // التهوية الفعلية
    final fansActualM3h = fanCount * fanCapacityM3h * (fanEfficiency / 100.0) * (dutyPercent / 100.0);
    final actualM3h     = currentVentM3h != null && currentVentM3h > 0 ? currentVentM3h : fansActualM3h;
    final actualPerKg   = totalLiveWeight > 0 ? actualM3h / totalLiveWeight : 0.0;
    
    final airSpeed      = calcAirSpeedFromM3h(actualM3h, houseWidth, houseHeight);

    // ── حسابات الحرارة وإنتاج الطاقة ──────────────────────
    final birdHeatW = getBirdHeatProductionWatts(avgWeightKg);
    final totalHeatW = birdCount * birdHeatW;
    final totalHeatKcal = totalHeatW * 0.859845; // 1 Watt = 0.859845 Kcal/h

    // ── الحرارة المحسوسة للتهوية الحالية ────────────────────
    final effectiveTemp = getEffectiveTemp(insideTemp, humidity, airSpeed, age);
    final effTempDiff = effectiveTemp - idealTemp;
    
    // ── الحرارة المحسوسة للحدين الأدنى والأقصى ──────────────
    final airSpeedMin = calcAirSpeedFromM3h(requiredMin, houseWidth, houseHeight);
    final effectiveTempMin = getEffectiveTemp(insideTemp, humidity, airSpeedMin, age);
    
    final airSpeedMax = calcAirSpeedFromM3h(requiredMax, houseWidth, houseHeight);
    final effectiveTempMax = getEffectiveTemp(insideTemp, humidity, airSpeedMax, age);
    
    String effectiveTempStatus; Color effectiveTempColor;
    if (effTempDiff > 2.5) {
      effectiveTempStatus = 'إجهاد حراري محسوس';
      effectiveTempColor = Colors.red;
    } else if (effTempDiff < -2.5) {
      effectiveTempStatus = 'تيارات باردة مقلقة';
      effectiveTempColor = Colors.blue;
    } else {
      effectiveTempStatus = 'حرارة محسوسة ممتازة';
      effectiveTempColor = Colors.green;
    }

    final tempDiff  = insideTemp - idealTemp;
    final heatStress = tempDiff > 2.5;
    final coldStress = tempDiff < -2.5;
    
    String tempStatus; Color tempColor;
    if (tempDiff.abs() <= 2.0) { tempStatus = 'مثالية ✅'; tempColor = Colors.green; }
    else if (heatStress)       { tempStatus = '+${tempDiff.toStringAsFixed(1)}° إجهاد حراري 🌡️'; tempColor = Colors.red; }
    else                       { tempStatus = '${tempDiff.toStringAsFixed(1)}° برد زائد 🥶';       tempColor = Colors.blue; }

    String humidStatus; Color humidColor;
    if (humidity > 70)      { humidStatus = 'مرتفعة ⚠️';  humidColor = Colors.orange; }
    else if (humidity < 40) { humidStatus = 'منخفضة ⚠️';  humidColor = Colors.amber; }
    else                    { humidStatus = 'مناسبة ✅';   humidColor = Colors.green; }

    // خلايا التبريد
    double? coolingPadArea;
    String? coolingPadStatus; Color? coolingPadColor; String? coolingRecommendation;
    final problems = <String>[];
    final recs     = <String>[];

    if (coolingPadLength != null && coolingPadHeight != null && coolingPadLength > 0 && coolingPadHeight > 0) {
      coolingPadArea = coolingPadLength * coolingPadHeight;
      final maxVentilationCapacity = fanCount * fanCapacityM3h * (fanEfficiency / 100.0);
      final requiredArea = maxVentilationCapacity > 0 ? maxVentilationCapacity / 6000.0 : requiredMax / 6000.0;

      if (coolingPadArea >= requiredArea * 0.9) {
        coolingPadStatus = 'المساحة كافية ✅'; coolingPadColor = Colors.green;
      } else {
        coolingPadStatus = 'مساحة غير كافية ⚠️'; coolingPadColor = Colors.orange;
        problems.add('مساحة خلايا التبريد (${coolingPadArea.toStringAsFixed(1)} م²) أقل من المطلوب (${requiredArea.toStringAsFixed(1)} م²)');
      }

      if (humidity < 50) {
        coolingRecommendation = 'الرطوبة منخفضة: التبريد التبخيري سيكون فعالاً جداً، شغّل لفترات أطول.';
      } else if (humidity <= 75) {
        coolingRecommendation = 'شغّل المضخات لفترات قصيرة متقطعة (مثال: 15-30 ثانية تشغيل / 5 دقائق توقف)';
      } else {
        coolingRecommendation = 'الرطوبة عالية جداً! أوقف مضخات التبريد واعتمد على سرعة الهواء (Wind Chill).';
        problems.add('تشغيل خلايا التبريد الآن سيزيد من الإجهاد الحراري الرطب.');
      }
    }

    // الفتحات
    double? inletArea, inletSpeed;
    String? inletStatus; Color? inletColor;
    if (inletCount != null && inletWidth != null && inletHeight != null && inletCount > 0 && inletWidth > 0 && inletHeight > 0) {
      inletArea  = calcTotalInletArea(inletCount, inletWidth, inletHeight);
      inletSpeed = calcInletAirSpeed(actualM3h, inletArea);
      if (inletSpeed < 2.0) {
        inletStatus = 'السرعة بطيئة — الهواء سيسقط على الفرشة ⚠️'; inletColor = Colors.orange;
        problems.add('سرعة الهواء من الفتحات أقل من المطلوب. سيؤدي لسقوط هواء بارد على الطيور.');
      } else if (inletSpeed <= 5.0) {
        inletStatus = 'مثالي ✅'; inletColor = Colors.green;
      } else {
        inletStatus = 'سريع جداً — قد يسبب ضوضاء وتوزيع غير متجانس ❌'; inletColor = Colors.red;
      }
    }

    // تصنيف حالة التهوية 
    final ventEff = currentRequiredVent > 0 ? actualM3h / currentRequiredVent * 100 : 100.0;
    String ventStatus; String ventStatusLabel; Color ventStatusColor;
    
    if (actualM3h < currentRequiredVent * 0.85) {
      ventStatus = 'low';    ventStatusLabel = '❌ تهوية غير كافية للظروف الحالية';  ventStatusColor = Colors.red;
    } else if (actualM3h > currentRequiredVent * 1.25 && actualM3h > requiredMin * 1.5) {
      ventStatus = 'high';   ventStatusLabel = '⚠️ تهوية زائدة عن حاجة الطيور';     ventStatusColor = Colors.orange;
    } else {
      ventStatus = 'normal'; ventStatusLabel = '✅ تهوية مناسبة ومنضبطة';     ventStatusColor = Colors.green;
    }

    // سرعة الهواء
    String airSpeedStatus; Color airSpeedColor;
    if (airSpeed < idealSpeed * 0.6) {
      airSpeedStatus = 'منخفضة جداً ❌';  airSpeedColor = Colors.red;
    } else if (airSpeed <= idealSpeed * 1.25) {
      airSpeedStatus = 'مثالية ✅';        airSpeedColor = Colors.green;
    } else {
      airSpeedStatus = 'مرتفعة ⚠️';       airSpeedColor = Colors.orange;
      if (age <= 14) {
         problems.add('تيارات هواء مقلقة للأعمار الصغيرة: ${airSpeed.toStringAsFixed(2)} م/ث أعلى من (${idealSpeed.toStringAsFixed(2)} م/ث)');
      }
    }

    // تغيير الهواء (ACH) - التقييم الجديد بناءً على الجو الخارجي
    final ach     = calcACHFromM3h(actualM3h, houseVolume);
    String achStatus; Color achColor;
    if (outsideTempDay > idealTemp + 2) {
      // Hot weather evaluation
      if (ach >= 45) { achStatus = 'ممتاز للتبريد ✅'; achColor = Colors.green; }
      else { achStatus = 'بطيء للطقس الحار ❌'; achColor = Colors.red; }
    } else if (outsideTempDay <= idealTemp - 5) {
      // Cold weather evaluation
      if (ach < 3) { achStatus = 'تراكم غازات محتمل ❌'; achColor = Colors.red; }
      else if (ach <= 10) { achStatus = 'مناسب للتهوية الدنيا ✅'; achColor = Colors.green; }
      else { achStatus = 'سريع للطقس البارد ⚠️'; achColor = Colors.orange; }
    } else {
      // Transition weather
      if (ach >= 10 && ach <= 40) { achStatus = 'مناسب للانتقالية ✅'; achColor = Colors.green; }
      else { achStatus = 'تحقق من التهوية الانتقالية ⚠️'; achColor = Colors.orange; }
    }

    // كثافة التسكين (Stocking Density)
    final stockingDensity = floorArea > 0 ? totalLiveWeight / floorArea : 0.0;
    String densityStatus; Color densityColor;
    if (stockingDensity <= 28) {
      densityStatus = 'منخفضة/ممتازة ✅'; densityColor = Colors.green;
    } else if (stockingDensity <= 35) {
      densityStatus = 'معتدلة ✅'; densityColor = Colors.green;
    } else if (stockingDensity <= 39) {
      densityStatus = 'مرتفعة ⚠️'; densityColor = Colors.orange;
    } else {
      densityStatus = 'عالية جداً ❌'; densityColor = Colors.red;
      problems.add('كثافة التسكين مرتفعة جداً (${stockingDensity.toStringAsFixed(1)} كجم/م²). ستواجه مشاكل في التهوية وتراكم الرطوبة.');
    }

    // ربط بالعلف
    double? expectedFeedKg, feedPerformance;
    String? feedVentCorrelation; Color? feedCorrelationColor;
    if (dailyFeedKg != null && dailyFeedKg > 0) {
      final feedPerBirdG = BreedGuide.of(breed).dailyFeedAt(age);
      expectedFeedKg  = (birdCount * feedPerBirdG) / 1000.0;
      if (expectedFeedKg > 0) {
        feedPerformance = (dailyFeedKg / expectedFeedKg) * 100;
        if (ventStatus == 'low' && feedPerformance < 90) {
          feedVentCorrelation  = '🔴 التهوية الضعيفة (تراكم الأمونيا/ثاني أكسيد الكربون) تُثبط شهية الطيور.';
          feedCorrelationColor = Colors.red;
        } else if (effTempDiff < -2.5 && feedPerformance > 110) {
          feedVentCorrelation  = '🟠 الطيور تستهلك علفاً زائداً للتدفئة كطاقة مهدرة بسبب البرودة.';
          feedCorrelationColor = Colors.orange;
        } else if (effTempDiff > 2.5 && feedPerformance < 90) {
          feedVentCorrelation  = '🔴 الإجهاد الحراري يقلل بشكل مباشر من استهلاك العلف.';
          feedCorrelationColor = Colors.red;
        } else if (ventStatus == 'normal' && feedPerformance >= 90 && feedPerformance <= 110) {
          feedVentCorrelation  = '✅ التهوية المثالية تدعم استهلاكاً طبيعياً للعلف.';
          feedCorrelationColor = Colors.green;
        } else {
          feedVentCorrelation  = '💡 راجع التهوية مع العلف لتفسير أي انحراف مستمر.';
          feedCorrelationColor = Colors.amber;
        }
      }
    }

    double? heatingDeficit;
    if (coldStress) {
      heatingDeficit = houseVolume * (-tempDiff) * 0.34 / 3600;
    }

    // المشاكل والتوصيات الأساسية
    if (ventStatus == 'low') {
      problems.add('نقص تهوية: الحالي ${actualM3h.toStringAsFixed(0)} بينما المطلوب للحفاظ على البيئة هو ${currentRequiredVent.toStringAsFixed(0)}');
      recs.add('💨 قم بزيادة تشغيل المراوح (تعديل الـ Timer) للوصول للاحتياج الحالي.');
    } else if (ventStatus == 'high') {
      recs.add('⚙️ التهوية مرتفعة. قلل نسبة التشغيل تدريجياً لتقليل إهدار الطاقة طالما أن الحرارة ممتازة.');
    }

    if (heatStress) {
      problems.add('إجهاد حراري فعلي (${insideTemp.toStringAsFixed(1)}°C).');
      recs.add('🌡️ تأكد من تشغيل التهوية النفقية (Tunnel) واستخدم التبريد التبخيري مع مراقبة الرطوبة.');
    }
    
    // توصيات الحرارة المحسوسة المحددة (ما طلبه المستخدم)
    if (effTempDiff > 2.5) {
      recs.add('🔥 الطائر يشعر بحرارة عالية (${effectiveTemp.toStringAsFixed(1)}°C): لخفضها فوراً، قم بزيادة "سرعة الهواء" (مراوح أكثر) لرفع تأثير Wind Chill، واستخدم التبريد التبخيري لخفض Dry Bulb.');
    } else if (effTempDiff < -2.5) {
      recs.add('🥶 الطائر يشعر ببرودة زائدة (${effectiveTemp.toStringAsFixed(1)}°C): قلل التيارات الهوائية وأغلق الفتحات المقابلة للطيور.');
    }

    // Score
    double score = 100.0;
    final ventScore = ventStatus == 'normal' ? 35.0 : ventStatus == 'low' ? (ventEff.clamp(0, 85) / 85 * 25) : 25.0;
    final tempScore = effTempDiff.abs() <= 2.5 ? 25.0 : effTempDiff.abs() <= 4 ? 15.0 : 5.0;
    final speedScore = airSpeedColor == Colors.green ? 20.0 : airSpeedColor == Colors.orange ? 12.0 : 4.0;
    final humScore = humidColor == Colors.green ? 10.0 : humidColor == Colors.orange ? 6.0 : 2.0;
    
    double feedScore = 10.0;
    if (feedPerformance != null) {
      feedScore = (feedPerformance >= 90 && feedPerformance <= 110) ? 10.0 : feedPerformance >= 80 ? 6.0 : 2.0;
    }
    score = (ventScore + tempScore + speedScore + humScore + feedScore).clamp(0, 100);

    String status; Color statusColor;
    if (score >= 75)      { status = 'good';     statusColor = Colors.green; }
    else if (score >= 50) { status = 'warning';  statusColor = Colors.orange; }
    else                  { status = 'critical'; statusColor = Colors.red; }

    final ventMinChart = <FlSpot>[];
    final ventMaxChart = <FlSpot>[];
    final ventActualLine = <FlSpot>[];
    for (int d = 1; d <= 35; d++) {
      final wKg = BreedGuide.of(breed).bodyWeightAt(d) / 1000.0;
      final tw  = birdCount * wKg;
      final iT  = BreedGuide.of(breed).temperatureAt(d);
      final iS  = getIdealAirSpeed(d);
      
      ventMinChart.add(FlSpot(d.toDouble(), tw * getMinVentPerKg(wKg)));
      ventMaxChart.add(FlSpot(d.toDouble(), getRequiredVent(tw, wKg, outsideTempDay, iT, iS, crossSection)));
      ventActualLine.add(FlSpot(d.toDouble(), actualM3h));
    }

    return VentilationAnalysisResult(
      houseVolume: houseVolume,
      floorArea: floorArea,
      crossSectionArea: crossSection,
      totalLiveWeight: totalLiveWeight,
      requiredMinVent: requiredMin,
      requiredMaxVent: requiredMax,
      requiredVentPerKg: reqPerKgMin,
      fansRequiredMin: fansRequiredMin,
      fansRequiredMax: fansRequiredMax,
      dayRequiredVent: dayRequiredVent,
      nightRequiredVent: nightRequiredVent,
      actualVentilation: actualM3h,
      actualVentPerKg: actualPerKg,
      airSpeedMs: airSpeed,
      airSpeedStatus: airSpeedStatus,
      airSpeedColor: airSpeedColor,
      inletArea: inletArea,
      inletAirSpeed: inletSpeed,
      inletStatus: inletStatus,
      inletColor: inletColor,
      coolingPadArea: coolingPadArea,
      coolingPadStatus: coolingPadStatus,
      coolingPadColor: coolingPadColor,
      coolingRecommendation: coolingRecommendation,
      ach: ach,
      achStatus: achStatus,
      achColor: achColor,
      ventStatus: ventStatus,
      ventStatusLabel: ventStatusLabel,
      ventStatusColor: ventStatusColor,
      ventEfficiency: ventEff,
      score: score,
      status: status,
      statusColor: statusColor,
      idealTemp: idealTemp,
      effectiveTemp: effectiveTemp,
      tempDiff: tempDiff,
      heatStress: heatStress,
      coldStress: coldStress,
      tempStatus: tempStatus,
      tempColor: tempColor,
      effectiveTempStatus: effectiveTempStatus,
      effectiveTempColor: effectiveTempColor,
      humidStatus: humidStatus,
      humidColor: humidColor,
      stockingDensity: stockingDensity,
      densityStatus: densityStatus,
      totalHeatProductionW: totalHeatW,
      totalHeatProductionKcal: totalHeatKcal,
      airSpeedMin: airSpeedMin,
      effectiveTempMin: effectiveTempMin,
      airSpeedMax: airSpeedMax,
      effectiveTempMax: effectiveTempMax,
      densityColor: densityColor,
      expectedFeedKg: expectedFeedKg,
      actualFeedKg: dailyFeedKg,
      feedPerformance: feedPerformance,
      feedVentCorrelation: feedVentCorrelation,
      feedCorrelationColor: feedCorrelationColor,
      heatingDeficit: heatingDeficit,
      problems: problems,
      recommendations: recs,
      ventMinChart: ventMinChart,
      ventMaxChart: ventMaxChart,
      ventActualLine: ventActualLine,
      birdCount: birdCount,
      age: age,
      insideTemp: insideTemp,
      outsideTempDay: outsideTempDay,
      outsideTempNight: outsideTempNight,
      humidity: humidity,
      fanCount: fanCount,
      fanCapacityM3h: fanCapacityM3h,
      fanEfficiency: fanEfficiency,
      dutyPercent: dutyPercent,
    );
  }
}
