import 'package:dio/dio.dart';
import 'package:dajn/pages/weather/models/weather_model.dart';


class WeatherService {
  final Dio _dio = Dio();

  // ✅ استخدم مفتاح API الخاص بك هنا
  final String _apiKey = '810f0627dd994401ae4165325250308';

  // ✅ ميثود لجلب الطقس
  Future<WeatherModel?> fetchWeather(String location) async {
    try {
      final response = await _dio.get(
        'https://api.weatherapi.com/v1/forecast.json',
        queryParameters: {
          'key': _apiKey,
          'q': location,
          'lang': 'ar',
          'days': 3,        // 👈 عدد الأيام المراد توقعها
          'aqi': 'no',
          'alerts': 'no',
        },
      );

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(response.data);
      } else {
        print('فشل في جلب البيانات: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('خطأ أثناء جلب الطقس: $e');
      return null;
    }
  }
}
