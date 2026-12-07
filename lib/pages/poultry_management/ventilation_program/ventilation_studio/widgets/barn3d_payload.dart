// barn3d_payload.dart
// تجهيز بيانات JSON لمحاكاة العنبر ثلاثية الأبعاد (مع الزوايا وستارة التحضين والمناطق الميتة ونقطة السقوط)

import '../engine/barn_layout.dart';
import '../engine/climate_engine.dart';
import '../engine/scenario.dart';
import '../studio_controller.dart';
import 'palettes.dart';

class Barn3DPayload {
  Barn3DPayload._();

  static Map<String, dynamic> build({
    required BarnLayout layout,
    required SimulationResult result,
    required StudioLayer layer,
    required double targetTemp,
    required double idealSpeed,
    required int day,
    required bool showBirds,
  }) {
    final sc = result.scenario;
    final f = result.field;
    final l = result.lumped;
    final stops = HeatmapPalettes.stopsFor(
      layer,
      targetTemp: targetTemp,
      idealSpeed: idealSpeed,
    );

    final birdsXy = <double>[];
    if (showBirds) {
      for (final d in result.chicks.dots) {
        birdsXy.add(double.parse(d.x.toStringAsFixed(2)));
        birdsXy.add(double.parse(d.y.toStringAsFixed(2)));
      }
    }

    final heatActive = l.heatersKw > 0.05;
    final layerKey = switch (layer) {
      StudioLayer.temp => 't',
      StudioLayer.effective => 'te',
      StudioLayer.speed => 'speed',
      StudioLayer.humidity => 'rh',
      StudioLayer.deadZones => 'dead',
    };

    return {
      'barn': {
        'L': layout.length,
        'W': layout.width,
        'H': layout.height,
        'ridge': 1.2,
        'type': layout.barnType.name,
      },
      'brooding': {
        'active': layout.broodingActive,
        'x0': layout.domainX0,
        'x1': layout.domainX1,
      },
      'jet': {
        'throwM': double.parse(l.throwM.toStringAsFixed(2)),
        'dropPointM': double.parse(l.dropPointM.toStringAsFixed(2)),
        'status': l.jetStatus.name,
        'tunnel': sc.tunnelInletOpen || l.tunnelSpeed >= 1.0,
      },
      'windows': layout.windows.asMap().entries.map((e) {
        final w = e.value;
        final openPct = e.key < sc.windowOpen.length ? sc.windowOpen[e.key] : 0.0;
        final angleDeg = e.key < sc.windowAngleDeg.length ? sc.windowAngleDeg[e.key] : 0.0;
        return {
          'id': e.key,
          'side': w.side.name,
          'x0': w.x0,
          'w': w.width,
          'h': w.height,
          'sill': w.sill,
          'open': openPct,
          'angleDeg': angleDeg,
        };
      }).toList(),
      'fans': layout.fans.asMap().entries.map((e) {
        final fan = e.value;
        final on = e.key < sc.fanOn.length && sc.fanOn[e.key];
        final speedPct = e.key < sc.fanSpeedPct.length ? sc.fanSpeedPct[e.key] : 100.0;
        return {
          'id': e.key,
          'wall': fan.wall.name,
          'x': fan.x,
          'y': fan.y,
          'd': fan.diameterM,
          'on': on,
          'speedPct': speedPct,
        };
      }).toList(),
      'pads': layout.pads.map((p) {
        return {
          'wall': p.wall.name,
          'x0': p.x0,
          'x1': p.x1,
          'y0': p.y0,
          'y1': p.y1,
          'h': p.height,
          'on': sc.tunnelInletOpen && sc.padWaterOn,
        };
      }).toList(),
      'heaters': layout.heaters.asMap().entries.map((e) {
        final h = e.value;
        final on = heatActive &&
            (sc.heaterMode != HeaterMode.manual || e.key < sc.heatersOnCount);
        return {'x': h.x, 'y': h.y, 'on': on};
      }).toList(),
      'grid': {
        'nx': f.nx,
        'ny': f.ny,
        'x0': f.x0,
        'dx': f.dx,
        'dy': f.dy,
        't': f.t.map((v) => (v * 10).round()).toList(),
        'te': f.te.map((v) => (v * 10).round()).toList(),
        'rh': f.rh.map((v) => (v * 10).round()).toList(),
        'speed': f.vBird.map((v) => (v * 10).round()).toList(),
        'dead': List<int>.generate(
          f.deadZoneMask.length,
          (i) => f.deadZoneMask[i] == 1 ? 10 : (f.draftMask[i] == 1 ? 5 : 0),
        ),
        'vx': f.vx.map((v) => (v * 100).round()).toList(),
        'vy': f.vy.map((v) => (v * 100).round()).toList(),
      },
      'palette': stops
          .map((s) => {
                'v': s.value,
                'c': [s.color.r, s.color.g, s.color.b],
              })
          .toList(),
      'layer': layerKey,
      'birds': {
        'xy': birdsXy,
        'size': result.chicks.dotDiameterM,
        'color': day < 14 ? 0xFACC15 : 0xF8FAFC,
      },
    };
  }
}
