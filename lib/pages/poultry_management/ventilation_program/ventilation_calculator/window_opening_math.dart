// window_opening_math.dart
import 'dart:math';
import 'inlet_math.dart';

/// حسابات خاصة بفتحات الشبابيك (Inlets) في العنبر
class WindowOpeningMath {
  /// حساب مساحة الشباك الفعلية بناءً على الأبعاد المدخلة من المستخدم
  /// العرض [width] والطول [height] بالمتر
  static double calcWindowArea(double width, double height) {
    if (width <= 0 || height <= 0) return 0.0;
    return width * height;
  }

  /// حساب المساحة المفتوحة الفعلية للشباك بناءً على نسبة الفتح
  static double calcOpenArea(double totalArea, double openPercent) {
    return totalArea * (openPercent / 100.0);
  }

  /// حساب سرعة الهواء الداخلة من الشباك (متر/ثانية)
  /// تعتمد على حجم الهواء المسحوب (m3/h) والمساحة المفتوحة الكلية (m2)
  /// مفوضة إلى InletMath لتجنب التكرار
  static double calcInletAirSpeed(double totalAirflowM3H, double totalOpenAreaM2) {
    return InletMath.inletAirSpeed(totalAirflowM3H, totalOpenAreaM2);
  }
  
  /// حساب عدد الشبابيك المثالي لفتحه بناءً على التهوية المطلوبة
  /// يعتمد على المساحة المثالية للفتحات من InletMath
  static int calcIdealWindowsCount(double requiredAirflow, double targetInletSpeed, double windowArea) {
    if (windowArea <= 0) return 0;
    double idealArea = InletMath.idealInletArea(requiredAirflow, targetSpeedMs: targetInletSpeed);
    return (idealArea / windowArea).ceil();
  }
}
