// studio_storage.dart
// حفظ واسترجاع إعدادات التشغيل الفعلية لكل فترة (نهار/ليل) عبر SharedPreferences

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'engine/scenario.dart';

class StudioStorage {
  StudioStorage._();

  static String _key({
    required int cycleId,
    required int day,
    required int barnId,
    required bool isDayPeriod,
  }) {
    final period = isDayPeriod ? 'day' : 'night';
    return 'vent_actual_${cycleId}_${day}_${barnId}_$period';
  }

  static Future<VentScenario?> load({
    required int cycleId,
    required int day,
    required int barnId,
    required bool isDayPeriod,
    required int fanCount,
    required int windowCount,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(
      cycleId: cycleId,
      day: day,
      barnId: barnId,
      isDayPeriod: isDayPeriod,
    ));
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return VentScenario.fromJson(
        map,
        fanCount: fanCount,
        windowCount: windowCount,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> save({
    required int cycleId,
    required int day,
    required int barnId,
    required bool isDayPeriod,
    required VentScenario scenario,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(
        cycleId: cycleId,
        day: day,
        barnId: barnId,
        isDayPeriod: isDayPeriod,
      ),
      jsonEncode(scenario.toJson()),
    );
  }
}
