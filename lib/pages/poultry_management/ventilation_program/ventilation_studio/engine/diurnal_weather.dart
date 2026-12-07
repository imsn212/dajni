// diurnal_weather.dart
// نموذج الطقس الساعي على مدار 24 ساعة (الحرارة، الرطوبة، الإشعاع الشمسي، الرياح)

import 'dart:math' as math;
import 'psychrometrics.dart';

/// حالة الطقس الخارجي لساعة معينة
class WeatherHour {
  final int hour;
  final double tOut;
  final double rhOut;
  final double wOut;
  final double solar;
  final double wind;

  const WeatherHour({
    required this.hour,
    required this.tOut,
    required this.rhOut,
    required this.wOut,
    required this.solar,
    required this.wind,
  });
}

class DiurnalWeather {
  DiurnalWeather._();

  /// منحنى تغير الحرارة اليومي (0 عند الساعة 6 صباحاً، 1 عند الساعة 14)
  static double shape(double hour) {
    final h = ((hour % 24.0) + 24.0) % 24.0;
    if (h >= 6.0 && h <= 14.0) {
      return (1.0 - math.cos(math.pi * (h - 6.0) / 8.0)) / 2.0;
    }
    final hh = h < 6.0 ? h + 24.0 : h;
    return 1.0 - (1.0 - math.cos(math.pi * (hh - 14.0) / 16.0)) / 2.0;
  }

  /// الإشعاع الشمسي (W/m²) عند الساعة hour
  static double solarAt(double hour) {
    final h = ((hour % 24.0) + 24.0) % 24.0;
    if (h > 6.0 && h < 18.0) {
      return 850.0 * math.sin(math.pi * (h - 6.0) / 12.0);
    }
    return 0.0;
  }

  /// حساب طقس ساعة محددة من العظمى والصغرى ومتوسط الرطوبة اليومي
  static WeatherHour atHour({
    required int hour,
    required double tMax,
    required double tMin,
    required double rhMean,
    double wind = 2.0,
  }) {
    final effectiveMin = tMin > tMax ? tMax : tMin;
    final tOut = effectiveMin + (tMax - effectiveMin) * shape(hour.toDouble());
    final tMean = (tMax + effectiveMin) / 2.0;
    final wConst = Psychrometrics.humidityRatio(tMean, rhMean);
    final rhOut = Psychrometrics.relativeHumidity(wConst, tOut).clamp(15.0, 100.0);
    return WeatherHour(
      hour: hour.clamp(0, 23),
      tOut: tOut,
      rhOut: rhOut,
      wOut: wConst,
      solar: solarAt(hour.toDouble()),
      wind: wind,
    );
  }

  /// توليد جدول 24 ساعة كاملة
  static List<WeatherHour> build24Hours({
    required double tMax,
    required double tMin,
    required double rhMean,
    double wind = 2.0,
  }) {
    return List.generate(
      24,
      (h) => atHour(hour: h, tMax: tMax, tMin: tMin, rhMean: rhMean, wind: wind),
    );
  }

  /// تقدير العظمى والصغرى من قراءة واحدة في ساعة محددة ومدى يومي
  static (double tMax, double tMin) estimateFromReading(
    double t,
    double hour,
    double range,
  ) {
    final tMin = t - range * shape(hour);
    final tMax = tMin + range;
    return (tMax, tMin);
  }
}
