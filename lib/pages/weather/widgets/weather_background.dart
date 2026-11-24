// lib/widgets/weather_background.dart

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class WeatherBackground extends StatelessWidget {
  final double temperatureC;
  final String conditionText;

  const WeatherBackground({
    super.key,
    required this.temperatureC,
    required this.conditionText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: _getBackgroundGradient(temperatureC, conditionText),
      ),
      child: const SizedBox.expand(),
    );
  }

  // ألوان ديناميكية محسّنة ومريحة للعين
  LinearGradient _getBackgroundGradient(double tempC, String condition) {
    // ألوان للمطر - تدرج أزرق هادئ
    if (condition.toLowerCase().contains('rain') ||
        condition.toLowerCase().contains('drizzle')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF1e3c72), // أزرق داكن مريح
          Color(0xFF2a5298), // أزرق متوسط
          Color(0xFF4a90e2), // أزرق فاتح
          Color(0xff6bb6ff), // أزرق سماوي
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    }
    
    // ألوان للثلج - تدرج رمادي أزرق ناعم
    if (condition.toLowerCase().contains('snow')) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF74b9ff), // أزرق فاتح
          Color(0xFFa29bfe), // بنفسجي فاتح
          Color(0xFFddd6fe), // بنفسجي أفتح
          Color(0xFFf1f2f6), // أبيض مزرق
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    }
    
    // ألوان للغيوم - تدرج رمادي دافئ
    if (condition.toLowerCase().contains('cloud') ||
        condition.toLowerCase().contains('overcast')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF636e72), // رمادي داكن مزرق
          Color(0xFF74b9ff), // أزرق فاتح
          Color(0xFFa29bfe), // بنفسجي فاتح
          Color(0xFFddd6fe), // بنفسجي أفتح
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    }
    
    // ألوان حسب درجة الحرارة
    if (tempC >= 35) {
      // حار جداً - تدرج برتقالي أحمر دافئ
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFfa7c30), // برتقالي دافئ
          Color(0xFFfc4a1a), // أحمر برتقالي
          Color(0xFFf7b733), // ذهبي برتقالي
          Color(0xFFfc4a1a), // أحمر برتقالي
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    } else if (tempC >= 30) {
      // حار - تدرج برتقالي ذهبي مريح
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFf7b733), // ذهبي
          Color(0xFFfc4a1a), // برتقالي أحمر
          Color(0xFFfa7c30), // برتقالي دافئ
          Color(0xFFffeaa7), // كريمي ذهبي
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    } else if (tempC >= 25) {
      // دافئ - تدرج ذهبي خوخي بدلاً من الأصفر
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFffeaa7), // كريمي ذهبي
          Color(0xFFfdcb6e), // خوخي ذهبي
          Color(0xFFf7b733), // ذهبي
          Color(0xFFfa7c30), // برتقالي دافئ
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    } else if (tempC >= 20) {
      // معتدل - تدرج تركوازي أخضر منعش
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF00b894), // أخضر تركوازي
          Color(0xFF00cec9), // تركوازي
          Color(0xFF74b9ff), // أزرق فاتح
          Color(0xFF81ecec), // تركوازي فاتح
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    } else if (tempC >= 15) {
      // بارد نسبياً - تدرج أزرق هادئ
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF74b9ff), // أزرق فاتح
          Color(0xFF0984e3), // أزرق متوسط
          Color(0xFF6c5ce7), // بنفسجي أزرق
          Color(0xFFa29bfe), // بنفسجي فاتح
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    } else if (tempC >= 10) {
      // بارد - تدرج أزرق بنفسجي
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF6c5ce7), // بنفسجي أزرق
          Color(0xFF0984e3), // أزرق متوسط
          Color(0xFF1e3c72), // أزرق داكن
          Color(0xFF2a5298), // أزرق أدكن
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    } else {
      // بارد جداً - تدرج أزرق رمادي دافئ
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF2d3436), // رمادي داكن دافئ
          Color(0xFF636e72), // رمادي أزرق
          Color(0xFF74b9ff), // أزرق فاتح
          Color(0xFFa29bfe), // بنفسجي فاتح
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      );
    }
  }

  // دالة للحصول على أيقونة الطقس المناسبة
  static FaIconData getWeatherIcon(String condition) {
    String lowerCondition = condition.toLowerCase();
    if (lowerCondition.contains('sun') ||
        lowerCondition.contains('clear') ||
        lowerCondition.contains('sunny')) {
      return FontAwesomeIcons.sun;
    } else if (lowerCondition.contains('partly cloudy') ||
        lowerCondition.contains('partly')) {
      return FontAwesomeIcons.cloudSun;
    } else if (lowerCondition.contains('cloud') ||
        lowerCondition.contains('overcast')) {
      return FontAwesomeIcons.cloud;
    } else if (lowerCondition.contains('rain') ||
        lowerCondition.contains('drizzle')) {
      return FontAwesomeIcons.cloudRain;
    } else if (lowerCondition.contains('thunder') ||
        lowerCondition.contains('storm')) {
      return FontAwesomeIcons.cloudBolt;
    } else if (lowerCondition.contains('snow')) {
      return FontAwesomeIcons.snowflake;
    } else if (lowerCondition.contains('mist') ||
        lowerCondition.contains('fog')) {
      return FontAwesomeIcons.smog;
    }
    return FontAwesomeIcons.cloud;
  }
}
