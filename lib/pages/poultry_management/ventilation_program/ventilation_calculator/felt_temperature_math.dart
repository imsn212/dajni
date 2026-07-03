// felt_temperature_math.dart
import 'thermal_math.dart';

/// حساب الحرارة المحسوسة (Felt Temperature) للطائر
class FeltTemperatureMath {
  /// حساب الحرارة المحسوسة بناءً على:
  /// - [insideTemp] الحرارة الداخلية الفعلية (أو المثالية كمرجع)
  /// - [humidity] الرطوبة النسبية
  /// - [airSpeed] سرعة الهواء بالمتر/ثانية
  /// - [birdAgeDays] عمر الطائر لمعرفة تأثير سرعة الهواء
  static double calcFeltTemperature(
    double insideTemp, 
    double humidity, 
    double airSpeed, 
    int birdAgeDays
  ) {
    // نعتمد على الدالة الموجودة في ThermalMath
    return ThermalMath.getEffectiveTemp(insideTemp, humidity, airSpeed, birdAgeDays);
  }
  
  /// تقييم الحرارة المحسوسة مقارنة بالحرارة المثالية
  static String evaluateFeltTemp(double feltTemp, double idealTemp) {
    // توحيد التقييم مع ThermalMath لتجنب التعارض
    return ThermalMath.evaluateEffectiveTemp(feltTemp, idealTemp);
  }
}
