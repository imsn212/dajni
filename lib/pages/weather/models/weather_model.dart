// lib/pages/weather/models/weather_model.dart

class WeatherModel {
  // اسم المدينة أو الموقع - دي كانت ناقصة وعشان كده كان فيه خطأ
  final String location;
  
  // درجة الحرارة بالسيليزيوس والفهرنهايت
  final double temperatureC;
  final double temperatureF;
  
  // وصف حالة الطقس والأيقونة
  final String conditionText;
  final String conditionIcon;
  
  // أعلى وأقل درجة حرارة في اليوم
  final double maxTempC;
  final double minTempC;
  
  // نسبة الرطوبة
  final int humidity;
  
  // سرعة الرياح بالكيلومتر واللميل في الساعة
  final double windKph;
  final double windMph;
  final String windDir; // اتجاه الرياح
  
  // الضغط الجوي
  final double pressureMb;
  final double pressureIn;
  
  // كمية الأمطار
  final double precipMm;
  final double precipIn;
  
  // نسبة الغيوم
  final int cloud;
  
  // درجة الحرارة المحسوسة
  final double feelsLikeC;
  final double feelsLikeF;
  
  // مدى الرؤية
  final double visKm;
  final double visMiles;
  
  // مؤشر الأشعة فوق البنفسجية
  final double uvIndex;
  
  // سرعة هبات الرياح
  final double gustKph;
  final double gustMph;

  // الكونستركتور - بناء الكلاس مع تمرير جميع البيانات المطلوبة
  WeatherModel({
    required this.location,        // اسم المدينة (مطلوب)
    required this.temperatureC,    // درجة الحرارة بالسيليزيوس (مطلوب)
    required this.temperatureF,    // درجة الحرارة بالفهرنهايت (مطلوب)
    required this.conditionText,   // وصف حالة الطقس (مطلوب)
    required this.conditionIcon,   // أيقونة حالة الطقس (مطلوب)
    required this.maxTempC,        // أعلى درجة حرارة (مطلوب)
    required this.minTempC,        // أقل درجة حرارة (مطلوب)
    required this.humidity,        // نسبة الرطوبة (مطلوب)
    required this.windKph,         // سرعة الرياح بالكيلومتر (مطلوب)
    required this.windMph,         // سرعة الرياح بالميل (مطلوب)
    required this.windDir,         // اتجاه الرياح (مطلوب)
    required this.pressureMb,      // الضغط الجوي بالمليبار (مطلوب)
    required this.pressureIn,      // الضغط الجوي بالبوصة (مطلوب)
    required this.precipMm,        // كمية الأمطار بالمليمتر (مطلوب)
    required this.precipIn,        // كمية الأمطار بالبوصة (مطلوب)
    required this.cloud,           // نسبة الغيوم (مطلوب)
    required this.feelsLikeC,      // درجة الحرارة المحسوسة بالسيليزيوس (مطلوب)
    required this.feelsLikeF,      // درجة الحرارة المحسوسة بالفهرنهايت (مطلوب)
    required this.visKm,           // مدى الرؤية بالكيلومتر (مطلوب)
    required this.visMiles,        // مدى الرؤية بالميل (مطلوب)
    required this.uvIndex,         // مؤشر الأشعة فوق البنفسجية (مطلوب)
    required this.gustKph,         // سرعة هبات الرياح بالكيلومتر (مطلوب)
    required this.gustMph,         // سرعة هبات الرياح بالميل (مطلوب)
  });

  // Factory constructor لتحويل البيانات من JSON إلى WeatherModel
  // دي الدالة اللي بتاخد البيانات من API وتحولها لكلاس WeatherModel
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // استخراج بيانات الموقع من JSON
    final location = json['location'];
    // استخراج بيانات الطقس الحالية
    final current = json['current'];
    // استخراج بيانات التنبؤات
    final forecast = json['forecast'];
    // استخراج بيانات اليوم الأول من التنبؤات
    final forecastDay = forecast['forecastday'][0];
    // استخراج بيانات اليوم (أعلى وأقل درجة حرارة)
    final day = forecastDay['day'];

    return WeatherModel(
      // اسم المدينة - دي كانت ناقصة وكانت سبب الخطأ الأول
      location: location['name'] ?? '',
      
      // درجة الحرارة الحالية
      temperatureC: (current['temp_c'] ?? 0).toDouble(),
      temperatureF: (current['temp_f'] ?? 0).toDouble(),
      
      // حالة الطقس ووصفها
      conditionText: current['condition']['text'] ?? '',
      conditionIcon: current['condition']['icon'] ?? '',
      
      // أعلى وأقل درجة حرارة من بيانات التنبؤ
      maxTempC: (day['maxtemp_c'] ?? 0).toDouble(),
      minTempC: (day['mintemp_c'] ?? 0).toDouble(),
      
      // باقي بيانات الطقس
      humidity: current['humidity'] ?? 0,
      windKph: (current['wind_kph'] ?? 0).toDouble(),
      windMph: (current['wind_mph'] ?? 0).toDouble(),
      windDir: current['wind_dir'] ?? '',
      pressureMb: (current['pressure_mb'] ?? 0).toDouble(),
      pressureIn: (current['pressure_in'] ?? 0).toDouble(),
      precipMm: (current['precip_mm'] ?? 0).toDouble(),
      precipIn: (current['precip_in'] ?? 0).toDouble(),
      cloud: current['cloud'] ?? 0,
      feelsLikeC: (current['feelslike_c'] ?? 0).toDouble(),
      feelsLikeF: (current['feelslike_f'] ?? 0).toDouble(),
      visKm: (current['vis_km'] ?? 0).toDouble(),
      visMiles: (current['vis_miles'] ?? 0).toDouble(),
      uvIndex: (current['uv'] ?? 0).toDouble(),
      gustKph: (current['gust_kph'] ?? 0).toDouble(),
      gustMph: (current['gust_mph'] ?? 0).toDouble(),
    );
  }

  // تحويل WeatherModel إلى JSON - دي كانت ناقصة وكانت سبب الخطأ الثاني
  // الدالة دي بتحول الكلاس بتاعنا لـ JSON علشان نقدر نحفظه في التخزين المحلي
  Map<String, dynamic> toJson() {
    return {
      // بيانات الموقع
      'location': {
        'name': location, // اسم المدينة
      },
      
      // بيانات الطقس الحالية
      'current': {
        'temp_c': temperatureC,           // درجة الحرارة بالسيليزيوس
        'temp_f': temperatureF,           // درجة الحرارة بالفهرنهايت
        'condition': {
          'text': conditionText,          // وصف حالة الطقس
          'icon': conditionIcon,          // أيقونة حالة الطقس
        },
        'humidity': humidity,             // نسبة الرطوبة
        'wind_kph': windKph,             // سرعة الرياح بالكيلومتر
        'wind_mph': windMph,             // سرعة الرياح بالميل
        'wind_dir': windDir,             // اتجاه الرياح
        'pressure_mb': pressureMb,       // الضغط الجوي بالمليبار
        'pressure_in': pressureIn,       // الضغط الجوي بالبوصة
        'precip_mm': precipMm,           // كمية الأمطار بالمليمتر
        'precip_in': precipIn,           // كمية الأمطار بالبوصة
        'cloud': cloud,                  // نسبة الغيوم
        'feelslike_c': feelsLikeC,      // درجة الحرارة المحسوسة بالسيليزيوس
        'feelslike_f': feelsLikeF,      // درجة الحرارة المحسوسة بالفهرنهايت
        'vis_km': visKm,                 // مدى الرؤية بالكيلومتر
        'vis_miles': visMiles,           // مدى الرؤية بالميل
        'uv': uvIndex,                   // مؤشر الأشعة فوق البنفسجية
        'gust_kph': gustKph,            // سرعة هبات الرياح بالكيلومتر
        'gust_mph': gustMph,            // سرعة هبات الرياح بالميل
      },
      
      // بيانات التنبؤات (أعلى وأقل درجة حرارة)
      'forecast': {
        'forecastday': [
          {
            'day': {
              'maxtemp_c': maxTempC,      // أعلى درجة حرارة
              'mintemp_c': minTempC,      // أقل درجة حرارة
            }
          }
        ]
      }
    };
  }

  // دالة toString للمساعدة في الـ debugging
  // بتخلي عرض الكلاس أوضح لما نطبعه في الكونسول
  @override
  String toString() {
    return 'WeatherModel(location: $location, temp: ${temperatureC}°C, condition: $conditionText)';
  }

  // دالة copyWith لإنشاء نسخة جديدة من الكلاس مع تغيير بعض القيم
  // مفيدة لو عايزين نعدل في بعض البيانات بس من غير ما نعيد إنشاء الكلاس كله
  WeatherModel copyWith({
    String? location,          // لو عايزين نغير اسم المدينة
    double? temperatureC,      // لو عايزين نغير درجة الحرارة
    double? temperatureF,      
    String? conditionText,     // لو عايزين نغير وصف الطقس
    String? conditionIcon,     
    double? maxTempC,          // لو عايزين نغير أعلى درجة حرارة
    double? minTempC,          // لو عايزين نغير أقل درجة حرارة
    int? humidity,             // لو عايزين نغير نسبة الرطوبة
    double? windKph,           
    double? windMph,           
    String? windDir,           
    double? pressureMb,        
    double? pressureIn,        
    double? precipMm,          
    double? precipIn,          
    int? cloud,                
    double? feelsLikeC,        
    double? feelsLikeF,        
    double? visKm,             
    double? visMiles,          
    double? uvIndex,           
    double? gustKph,           
    double? gustMph,           
  }) {
    return WeatherModel(
      // لو تم تمرير قيمة جديدة نستخدمها، وإلا نستخدم القيمة الحالية
      location: location ?? this.location,
      temperatureC: temperatureC ?? this.temperatureC,
      temperatureF: temperatureF ?? this.temperatureF,
      conditionText: conditionText ?? this.conditionText,
      conditionIcon: conditionIcon ?? this.conditionIcon,
      maxTempC: maxTempC ?? this.maxTempC,
      minTempC: minTempC ?? this.minTempC,
      humidity: humidity ?? this.humidity,
      windKph: windKph ?? this.windKph,
      windMph: windMph ?? this.windMph,
      windDir: windDir ?? this.windDir,
      pressureMb: pressureMb ?? this.pressureMb,
      pressureIn: pressureIn ?? this.pressureIn,
      precipMm: precipMm ?? this.precipMm,
      precipIn: precipIn ?? this.precipIn,
      cloud: cloud ?? this.cloud,
      feelsLikeC: feelsLikeC ?? this.feelsLikeC,
      feelsLikeF: feelsLikeF ?? this.feelsLikeF,
      visKm: visKm ?? this.visKm,
      visMiles: visMiles ?? this.visMiles,
      uvIndex: uvIndex ?? this.uvIndex,
      gustKph: gustKph ?? this.gustKph,
      gustMph: gustMph ?? this.gustMph,
    );
  }
}
