// climate_engine.dart
// الواجهة الموحدة لمحرك الفيزياء والمحاكاة والمقارنة

import 'dart:typed_data';
import '../../ventilation_calculator/thermal_math.dart';
import 'barn_layout.dart';
import 'bird_model.dart';
import 'chick_distribution.dart';
import 'diurnal_weather.dart';
import 'field_solver.dart';
import 'lumped_solver.dart';
import 'scenario.dart';
import 'standard_planner.dart';

enum CompareStatus { good, warn, bad }

class CompareItem {
  final String label;
  final String unit;
  final String stdValue;
  final String actValue;
  final String delta;
  final CompareStatus status;

  const CompareItem({
    required this.label,
    required this.unit,
    required this.stdValue,
    required this.actValue,
    required this.delta,
    required this.status,
  });
}

class SimulationResult {
  final WeatherHour weather;
  final VentScenario scenario;
  final LumpedResult lumped;
  final ClimateField field;
  final ChickDistributionResult chicks;
  final List<String> insights;

  const SimulationResult({
    required this.weather,
    required this.scenario,
    required this.lumped,
    required this.field,
    required this.chicks,
    required this.insights,
  });
}

class ClimateEngine {
  ClimateEngine._();

  /// تشغيل المحاكاة الكاملة (اقتران جولتين بين الحقل وتوزيع الطيور)
  static SimulationResult simulate({
    required BarnLayout layout,
    required BirdState birds,
    required WeatherHour weather,
    required VentScenario scenario,
    double? tMax,
    double? tMin,
    double? rhMean,
  }) {
    final lumped = LumpedSolver.solve(layout, birds, weather, scenario);
    final isMin = lumped.modeLabel.contains('دنيا');

    final field1 = FieldSolver.solve(
      layout: layout,
      birds: birds,
      weather: weather,
      scenario: scenario,
      lumped: lumped,
    );
    final chicks1 = ChickDistributor.distribute(
      layout: layout,
      birds: birds,
      field: field1,
      isMinimumMode: isMin,
    );

    final field2 = FieldSolver.solve(
      layout: layout,
      birds: birds,
      weather: weather,
      scenario: scenario,
      lumped: lumped,
      birdDensityFrac: Float64List.fromList(chicks1.densityFraction),
    );
    final chicks2 = ChickDistributor.distribute(
      layout: layout,
      birds: birds,
      field: field2,
      isMinimumMode: isMin,
    );

    final insights = _buildInsights(
      layout: layout,
      birds: birds,
      weather: weather,
      lumped: lumped,
      field: field2,
      chicks: chicks2,
      tMax: tMax,
      tMin: tMin,
      rhMean: rhMean,
    );

    return SimulationResult(
      weather: weather,
      scenario: scenario,
      lumped: lumped,
      field: field2,
      chicks: chicks2,
      insights: insights,
    );
  }

  static List<String> _buildInsights({
    required BarnLayout layout,
    required BirdState birds,
    required WeatherHour weather,
    required LumpedResult lumped,
    required ClimateField field,
    required ChickDistributionResult chicks,
    double? tMax,
    double? tMin,
    double? rhMean,
  }) {
    final list = <String>[];

    // 0. عجز التدفئة إن وجد
    if (lumped.heatingDeficitKw > 0.5) {
      list.add(
        '⚠️ عجز تدفئة: المطلوب ${lumped.requiredHeatKw.toStringAsFixed(1)} kW والمتاح ${lumped.heatersKw.toStringAsFixed(1)} kW (عجز ${lumped.heatingDeficitKw.toStringAsFixed(1)} kW).',
      );
    }

    // 1. حساسية الطاقة لكل درجة خارجية
    list.add(
      'كل 1°C تغير في الجو الخارجي يحتاج ${lumped.kWPerDegree.toStringAsFixed(2)} كيلوواط (${(lumped.kWPerDegree / 12.8).toStringAsFixed(2)} كجم غاز/ساعة).',
    );

    // 2. انخفاض الليل
    if (tMax != null && tMin != null) {
      final drop = (tMax - tMin).clamp(0.0, 40.0);
      final wDay = DiurnalWeather.atHour(
        hour: 14,
        tMax: tMax,
        tMin: tMin,
        rhMean: rhMean ?? weather.rhOut,
        wind: weather.wind,
      );
      final wNight = DiurnalWeather.atHour(
        hour: 5,
        tMax: tMax,
        tMin: tMin,
        rhMean: rhMean ?? weather.rhOut,
        wind: weather.wind,
      );
      final pDay = StandardPlanner.plan(layout, birds, wDay).scenario;
      final pNight = StandardPlanner.plan(layout, birds, wNight).scenario;
      list.add(
        'انخفاض الليل = ${drop.toStringAsFixed(1)}°C (الصغرى عند 05:00): القياسي يتغير من ${pDay.runningFanCount} شفاط نهاراً (14:00) إلى ${pNight.runningFanCount} شفاط ليلاً (05:00).',
      );
    }

    // 3. تأثير سرعة الهواء (Wind Chill)
    final teZero = ThermalMath.getEffectiveTemp(
      chicks.birdAvgTemp,
      chicks.birdAvgRh,
      0.0,
      birds.day,
    );
    final windChillDrop = (teZero - chicks.birdAvgEffectiveTemp).clamp(0.0, 20.0);
    if (windChillDrop > 0.1) {
      list.add(
        'سرعة الهواء عند الطائر (${chicks.birdAvgAirSpeed.toStringAsFixed(2)} م/ث) تخفّض الحرارة المحسوسة بمقدار ${windChillDrop.toStringAsFixed(1)}°C.',
      );
    }

    // 4. زمن تبديل الهواء و ACH والمناطق الميتة
    list.add(
      'تبديل الهواء يستغرق ${lumped.exchangeMinutes.toStringAsFixed(1)} دقيقة (ACH = ${lumped.ach.toStringAsFixed(1)} مرة/ساعة) • المناطق الميتة ${field.deadZonePercent.toStringAsFixed(0)}%.',
    );

    // 5. الرطوبة الخارجية -> الداخلية
    list.add(
      'الرطوبة الخارجية ${weather.rhOut.toStringAsFixed(0)}% تتحول داخل العنبر إلى ${chicks.birdAvgRh.toStringAsFixed(0)}%${lumped.condensation ? " (تحذير: تكثيف ماء!)" : ""}.',
    );

    // 6. تأثير مادة السقف
    final roofLossKw = layout.roofSpec.uValue *
        layout.roofArea *
        layout.domainFraction *
        (lumped.ti - weather.tOut) /
        1000.0;
    final roofSign = roofLossKw >= 0 ? 'فقد حراري' : 'كسب حراري';
    list.add(
      'السقف (${layout.roofSpec.labelAr}, U=${layout.roofSpec.uValue}): $roofSign ${roofLossKw.abs().toStringAsFixed(1)} كيلوواط${lumped.solarKw > 0.2 ? " + شمس ${lumped.solarKw.toStringAsFixed(1)} كيلوواط" : ""}.',
    );

    // 7. رقم أرخميدس والضغط ونقطة السقوط
    final jetVerdict = switch (lumped.jetStatus) {
      JetStatus.ideal => 'اختلاط مثالي عند السقف (سقوط لطيف عند ${lumped.dropPointM.toStringAsFixed(1)} م)',
      JetStatus.earlyDrop => 'سقوط مبكر للتيار البارد على الطيور عند ${lumped.dropPointM.toStringAsFixed(1)} م',
      JetStatus.overshoot => 'اندفاع زائد يصطدم عند ${lumped.dropPointM.toStringAsFixed(1)} م',
      JetStatus.stagnant => 'تيار راكد — فتحات مغلقة أو شفاطات متوقفة',
    };
    list.add(
      'الضغط ${lumped.deltaP.toStringAsFixed(1)} Pa | سرعة الدخول ${lumped.vJet.toStringAsFixed(1)} م/ث | Ar=${lumped.archimedesNumber.toStringAsFixed(3)} — $jetVerdict.',
    );

    // 8. انحراف الوزن عن الدليل
    if (birds.isManualWeight) {
      final diffG = (birds.weightKg - birds.guideWeightKg) * 1000.0;
      final pct = (diffG / (birds.guideWeightKg * 1000.0)) * 100.0;
      final sign = diffG >= 0 ? '+' : '';
      list.add(
        'الوزن المدخل (${(birds.weightKg * 1000).toStringAsFixed(0)} جم) $sign${diffG.toStringAsFixed(0)} جم ($sign${pct.toStringAsFixed(1)}%) عن دليل السلالة.',
      );
    }

    // 9. تأثير تقديري على سحب العلف
    if (chicks.birdAvgEffectiveTemp > birds.targetTemp + 2.0) {
      final over = chicks.birdAvgEffectiveTemp - (birds.targetTemp + 2.0);
      final dropPct = (over * 1.5).clamp(0.0, 35.0);
      list.add(
        'تأثير تقديري على العلف: انخفاض متوقع ~${dropPct.toStringAsFixed(1)}% بسبب ارتفاع الحرارة المحسوسة.',
      );
    }

    return list;
  }

  /// مقارنة تفصيلية بين القياسي والفعلي
  static List<CompareItem> compare({
    required BirdState birds,
    required SimulationResult std,
    required SimulationResult act,
  }) {
    CompareStatus tempStatus(double te) {
      final d = (te - birds.targetTemp).abs();
      if (d <= 1.5) return CompareStatus.good;
      if (d <= 3.0) return CompareStatus.warn;
      return CompareStatus.bad;
    }

    CompareStatus rhStatus(double rh) {
      if (rh >= 50 && rh <= 70) return CompareStatus.good;
      if (rh >= 40 && rh <= 80) return CompareStatus.warn;
      return CompareStatus.bad;
    }

    CompareStatus co2Status(double co2) {
      if (co2 < 2500) return CompareStatus.good;
      if (co2 < 3000) return CompareStatus.warn;
      return CompareStatus.bad;
    }

    CompareStatus nh3Status(double nh3) {
      if (nh3 < 10) return CompareStatus.good;
      if (nh3 < 20) return CompareStatus.warn;
      return CompareStatus.bad;
    }

    String fmtDelta(double a, double s, int dec) {
      final d = a - s;
      final sign = d > 0 ? '+' : '';
      return '$sign${d.toStringAsFixed(dec)}';
    }

    return [
      CompareItem(
        label: 'متوسط حرارة الطيور',
        unit: '°C',
        stdValue: std.chicks.birdAvgTemp.toStringAsFixed(1),
        actValue: act.chicks.birdAvgTemp.toStringAsFixed(1),
        delta: fmtDelta(act.chicks.birdAvgTemp, std.chicks.birdAvgTemp, 1),
        status: tempStatus(act.chicks.birdAvgTemp),
      ),
      CompareItem(
        label: 'الحرارة المحسوسة',
        unit: '°C',
        stdValue: std.chicks.birdAvgEffectiveTemp.toStringAsFixed(1),
        actValue: act.chicks.birdAvgEffectiveTemp.toStringAsFixed(1),
        delta: fmtDelta(act.chicks.birdAvgEffectiveTemp, std.chicks.birdAvgEffectiveTemp, 1),
        status: tempStatus(act.chicks.birdAvgEffectiveTemp),
      ),
      CompareItem(
        label: 'الرطوبة عند الطيور',
        unit: '%',
        stdValue: std.chicks.birdAvgRh.toStringAsFixed(0),
        actValue: act.chicks.birdAvgRh.toStringAsFixed(0),
        delta: fmtDelta(act.chicks.birdAvgRh, std.chicks.birdAvgRh, 0),
        status: rhStatus(act.chicks.birdAvgRh),
      ),
      CompareItem(
        label: 'سرعة الهواء (طيور)',
        unit: 'م/ث',
        stdValue: std.chicks.birdAvgAirSpeed.toStringAsFixed(2),
        actValue: act.chicks.birdAvgAirSpeed.toStringAsFixed(2),
        delta: fmtDelta(act.chicks.birdAvgAirSpeed, std.chicks.birdAvgAirSpeed, 2),
        status: (act.chicks.birdAvgAirSpeed - std.chicks.birdAvgAirSpeed).abs() <= 0.4
            ? CompareStatus.good
            : CompareStatus.warn,
      ),
      CompareItem(
        label: 'معدل تغيير الهواء (ACH)',
        unit: 'مرة/س',
        stdValue: std.lumped.ach.toStringAsFixed(1),
        actValue: act.lumped.ach.toStringAsFixed(1),
        delta: fmtDelta(act.lumped.ach, std.lumped.ach, 1),
        status: act.lumped.ach >= std.lumped.ach * 0.8 ? CompareStatus.good : CompareStatus.warn,
      ),
      CompareItem(
        label: 'زمن تبديل الهواء',
        unit: 'دقيقة',
        stdValue: std.lumped.exchangeMinutes.toStringAsFixed(1),
        actValue: act.lumped.exchangeMinutes.toStringAsFixed(1),
        delta: fmtDelta(act.lumped.exchangeMinutes, std.lumped.exchangeMinutes, 1),
        status: act.lumped.exchangeMinutes <= std.lumped.exchangeMinutes * 1.3
            ? CompareStatus.good
            : CompareStatus.warn,
      ),
      CompareItem(
        label: 'المناطق الميتة',
        unit: '%',
        stdValue: std.field.deadZonePercent.toStringAsFixed(0),
        actValue: act.field.deadZonePercent.toStringAsFixed(0),
        delta: fmtDelta(act.field.deadZonePercent, std.field.deadZonePercent, 0),
        status: act.field.deadZonePercent < 10
            ? CompareStatus.good
            : (act.field.deadZonePercent < 20 ? CompareStatus.warn : CompareStatus.bad),
      ),
      CompareItem(
        label: 'زاوية / فتحة الشباك',
        unit: '° / سم',
        stdValue: '${std.lumped.avgWindowAngleDeg.toStringAsFixed(0)}° / ${std.lumped.avgWindowOpenCm.toStringAsFixed(1)}',
        actValue: '${act.lumped.avgWindowAngleDeg.toStringAsFixed(0)}° / ${act.lumped.avgWindowOpenCm.toStringAsFixed(1)}',
        delta: fmtDelta(act.lumped.avgWindowAngleDeg, std.lumped.avgWindowAngleDeg, 0),
        status: CompareStatus.good,
      ),
      CompareItem(
        label: 'الضغط الساكن',
        unit: 'Pa',
        stdValue: std.lumped.deltaP.toStringAsFixed(1),
        actValue: act.lumped.deltaP.toStringAsFixed(1),
        delta: fmtDelta(act.lumped.deltaP, std.lumped.deltaP, 1),
        status: (act.lumped.deltaP >= 15 && act.lumped.deltaP <= 32)
            ? CompareStatus.good
            : CompareStatus.warn,
      ),
      CompareItem(
        label: 'نقطة السقوط',
        unit: 'م',
        stdValue: std.lumped.dropPointM.toStringAsFixed(1),
        actValue: act.lumped.dropPointM.toStringAsFixed(1),
        delta: fmtDelta(act.lumped.dropPointM, std.lumped.dropPointM, 1),
        status: act.lumped.jetStatus == JetStatus.ideal ? CompareStatus.good : CompareStatus.warn,
      ),
      CompareItem(
        label: 'التدفئة المطلوبة / الفعلية',
        unit: 'kW',
        stdValue: '${std.lumped.requiredHeatKw.toStringAsFixed(1)} / ${std.lumped.heatersKw.toStringAsFixed(1)}',
        actValue: '${act.lumped.requiredHeatKw.toStringAsFixed(1)} / ${act.lumped.heatersKw.toStringAsFixed(1)}',
        delta: fmtDelta(act.lumped.heatersKw, std.lumped.heatersKw, 1),
        status: act.lumped.heatingDeficitKw > 0.5 ? CompareStatus.bad : CompareStatus.good,
      ),
      CompareItem(
        label: 'تركيز CO₂',
        unit: 'ppm',
        stdValue: std.lumped.co2Ppm.toStringAsFixed(0),
        actValue: act.lumped.co2Ppm.toStringAsFixed(0),
        delta: fmtDelta(act.lumped.co2Ppm, std.lumped.co2Ppm, 0),
        status: co2Status(act.lumped.co2Ppm),
      ),
      CompareItem(
        label: 'الأمونيا (تقديري)',
        unit: 'ppm',
        stdValue: std.lumped.nh3Ppm.toStringAsFixed(1),
        actValue: act.lumped.nh3Ppm.toStringAsFixed(1),
        delta: fmtDelta(act.lumped.nh3Ppm, std.lumped.nh3Ppm, 1),
        status: nh3Status(act.lumped.nh3Ppm),
      ),
      CompareItem(
        label: 'نسبة الراحة الحرارية',
        unit: '%',
        stdValue: std.chicks.comfortPercent.toStringAsFixed(0),
        actValue: act.chicks.comfortPercent.toStringAsFixed(0),
        delta: fmtDelta(act.chicks.comfortPercent, std.chicks.comfortPercent, 0),
        status: act.chicks.comfortPercent >= 75
            ? CompareStatus.good
            : (act.chicks.comfortPercent >= 50 ? CompareStatus.warn : CompareStatus.bad),
      ),
      CompareItem(
        label: 'تجانس التوزيع',
        unit: '%',
        stdValue: std.chicks.uniformityPercent.toStringAsFixed(0),
        actValue: act.chicks.uniformityPercent.toStringAsFixed(0),
        delta: fmtDelta(act.chicks.uniformityPercent, std.chicks.uniformityPercent, 0),
        status: act.chicks.uniformityPercent >= 75
            ? CompareStatus.good
            : (act.chicks.uniformityPercent >= 55 ? CompareStatus.warn : CompareStatus.bad),
      ),
    ];
  }
}
