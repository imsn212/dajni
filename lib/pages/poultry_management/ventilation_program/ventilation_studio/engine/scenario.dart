// scenario.dart
// نموذج سيناريو التشغيل القابل للتعديل والحفظ والمقارنة (مع زوايا الشبابيك وسرعات الشفاطات)

import 'dart:math' as math;

enum HeaterMode { off, manual, thermostat }

class VentScenario {
  final List<bool> fanOn;
  final List<double> fanSpeedPct; // 0..100 لكل شفاط (دعم VFD)
  final bool timerEnabled;
  final double timerOnSec;
  final double timerCycleSec;
  final List<double> windowOpen; // 0..100 (متزامن مع windowAngleDeg)
  final List<double> windowAngleDeg; // 0..90 درجة لكل شباك
  final bool tunnelInletOpen;
  final bool padWaterOn;
  final HeaterMode heaterMode;
  final int heatersOnCount;
  final double heaterSetpoint;
  final bool circFansOn;
  final double windSpeed;
  final bool windPerpendicular;
  final String modeLabel;
  final List<String> rationale;

  VentScenario({
    required this.fanOn,
    List<double>? fanSpeedPct,
    required this.timerEnabled,
    required this.timerOnSec,
    required this.timerCycleSec,
    required List<double> windowOpen,
    List<double>? windowAngleDeg,
    required this.tunnelInletOpen,
    required this.padWaterOn,
    required this.heaterMode,
    required this.heatersOnCount,
    required this.heaterSetpoint,
    required this.circFansOn,
    this.windSpeed = 2.0,
    this.windPerpendicular = true,
    this.modeLabel = '',
    this.rationale = const [],
  })  : fanSpeedPct = fanSpeedPct != null
            ? List<double>.generate(
                fanOn.length,
                (i) => i < fanSpeedPct.length ? fanSpeedPct[i].clamp(0.0, 100.0) : 100.0,
              )
            : List<double>.filled(fanOn.length, 100.0),
        windowAngleDeg = windowAngleDeg != null
            ? List<double>.generate(
                math.max(windowOpen.length, windowAngleDeg.length),
                (i) => i < windowAngleDeg.length ? windowAngleDeg[i].clamp(0.0, 90.0) : 0.0,
              )
            : windowOpen.map(openPercentToAngle).toList(),
        windowOpen = windowAngleDeg != null
            ? List<double>.generate(
                math.max(windowOpen.length, windowAngleDeg.length),
                (i) => i < windowAngleDeg.length ? angleToOpenPercent(windowAngleDeg[i]) : 0.0,
              )
            : List<double>.from(windowOpen);

  static double angleToOpenPercent(double deg) {
    final rad = deg.clamp(0.0, 90.0) * math.pi / 180.0;
    return (math.sin(rad) * 100.0).clamp(0.0, 100.0);
  }

  static double openPercentToAngle(double pct) {
    final ratio = (pct / 100.0).clamp(0.0, 1.0);
    return (math.asin(ratio) * 180.0 / math.pi).clamp(0.0, 90.0);
  }

  int get runningFanCount => fanOn.where((e) => e).length;

  /// نسبة تشغيل الشفاط الأخير الذي يعمل على التايمر (0..1)
  double get lastFanDuty {
    if (!timerEnabled || timerCycleSec <= 0) return 1.0;
    return (timerOnSec / timerCycleSec).clamp(0.05, 1.0);
  }

  /// نسبة تشغيل مكافئة للشفاطات (لحساب average duty المستخدم في CycleDayTemp)
  double get effectiveDutyPercent {
    final n = runningFanCount;
    if (n <= 0) return 0.0;
    if (!timerEnabled) return 100.0;
    return (lastFanDuty * 100.0).clamp(5.0, 100.0);
  }

  VentScenario copyWith({
    List<bool>? fanOn,
    List<double>? fanSpeedPct,
    bool? timerEnabled,
    double? timerOnSec,
    double? timerCycleSec,
    List<double>? windowOpen,
    List<double>? windowAngleDeg,
    bool? tunnelInletOpen,
    bool? padWaterOn,
    HeaterMode? heaterMode,
    int? heatersOnCount,
    double? heaterSetpoint,
    bool? circFansOn,
    double? windSpeed,
    bool? windPerpendicular,
    String? modeLabel,
    List<String>? rationale,
  }) {
    final nextFans = fanOn ?? List<bool>.from(this.fanOn);
    final nextSpeeds = fanSpeedPct ?? List<double>.from(this.fanSpeedPct);
    final List<double> nextAngles;
    final List<double> nextOpen;
    if (windowAngleDeg != null) {
      nextAngles = windowAngleDeg.map((a) => a.clamp(0.0, 90.0)).toList();
      nextOpen = nextAngles.map(angleToOpenPercent).toList();
    } else if (windowOpen != null) {
      nextOpen = windowOpen.map((p) => p.clamp(0.0, 100.0)).toList();
      nextAngles = nextOpen.map(openPercentToAngle).toList();
    } else {
      nextAngles = List<double>.from(this.windowAngleDeg);
      nextOpen = List<double>.from(this.windowOpen);
    }

    return VentScenario(
      fanOn: nextFans,
      fanSpeedPct: nextSpeeds,
      timerEnabled: timerEnabled ?? this.timerEnabled,
      timerOnSec: timerOnSec ?? this.timerOnSec,
      timerCycleSec: timerCycleSec ?? this.timerCycleSec,
      windowOpen: nextOpen,
      windowAngleDeg: nextAngles,
      tunnelInletOpen: tunnelInletOpen ?? this.tunnelInletOpen,
      padWaterOn: padWaterOn ?? this.padWaterOn,
      heaterMode: heaterMode ?? this.heaterMode,
      heatersOnCount: heatersOnCount ?? this.heatersOnCount,
      heaterSetpoint: heaterSetpoint ?? this.heaterSetpoint,
      circFansOn: circFansOn ?? this.circFansOn,
      windSpeed: windSpeed ?? this.windSpeed,
      windPerpendicular: windPerpendicular ?? this.windPerpendicular,
      modeLabel: modeLabel ?? this.modeLabel,
      rationale: rationale ?? List<String>.from(this.rationale),
    );
  }

  Map<String, dynamic> toJson() => {
        'fanOn': fanOn,
        'fanSpeedPct': fanSpeedPct,
        'timerEnabled': timerEnabled,
        'timerOnSec': timerOnSec,
        'timerCycleSec': timerCycleSec,
        'windowOpen': windowOpen,
        'windowAngleDeg': windowAngleDeg,
        'tunnelInletOpen': tunnelInletOpen,
        'padWaterOn': padWaterOn,
        'heaterMode': heaterMode.index,
        'heatersOnCount': heatersOnCount,
        'heaterSetpoint': heaterSetpoint,
        'circFansOn': circFansOn,
        'windSpeed': windSpeed,
        'windPerpendicular': windPerpendicular,
        'modeLabel': modeLabel,
      };

  factory VentScenario.fromJson(
    Map<String, dynamic> json, {
    required int fanCount,
    required int windowCount,
  }) {
    final rawFans = (json['fanOn'] as List?)?.map((e) => e == true).toList() ?? [];
    final fans = List<bool>.generate(
      fanCount,
      (i) => i < rawFans.length ? rawFans[i] : false,
    );
    final rawSpeeds = (json['fanSpeedPct'] as List?)
            ?.map((e) => (e as num).toDouble().clamp(0.0, 100.0))
            .toList() ??
        [];
    final speeds = List<double>.generate(
      fanCount,
      (i) => i < rawSpeeds.length ? rawSpeeds[i] : 100.0,
    );

    final rawAngles = (json['windowAngleDeg'] as List?)
        ?.map((e) => (e as num).toDouble().clamp(0.0, 90.0))
        .toList();
    final rawWins = (json['windowOpen'] as List?)
            ?.map((e) => (e as num).toDouble().clamp(0.0, 100.0))
            .toList() ??
        [];
    final angles = rawAngles != null
        ? List<double>.generate(
            windowCount,
            (i) => i < rawAngles.length ? rawAngles[i] : 0.0,
          )
        : List<double>.generate(
            windowCount,
            (i) => i < rawWins.length ? openPercentToAngle(rawWins[i]) : 0.0,
          );
    final wins = angles.map(angleToOpenPercent).toList();

    final hmIdx = (json['heaterMode'] as num?)?.toInt() ?? 2;
    return VentScenario(
      fanOn: fans,
      fanSpeedPct: speeds,
      timerEnabled: json['timerEnabled'] == true,
      timerOnSec: (json['timerOnSec'] as num?)?.toDouble() ?? 60.0,
      timerCycleSec: (json['timerCycleSec'] as num?)?.toDouble() ?? 300.0,
      windowOpen: wins,
      windowAngleDeg: angles,
      tunnelInletOpen: json['tunnelInletOpen'] == true,
      padWaterOn: json['padWaterOn'] == true,
      heaterMode: HeaterMode.values[hmIdx.clamp(0, HeaterMode.values.length - 1)],
      heatersOnCount: (json['heatersOnCount'] as num?)?.toInt() ?? 0,
      heaterSetpoint: (json['heaterSetpoint'] as num?)?.toDouble() ?? 30.0,
      circFansOn: json['circFansOn'] == true,
      windSpeed: (json['windSpeed'] as num?)?.toDouble() ?? 2.0,
      windPerpendicular: json['windPerpendicular'] != false,
      modeLabel: (json['modeLabel'] as String?) ?? '',
    );
  }
}
