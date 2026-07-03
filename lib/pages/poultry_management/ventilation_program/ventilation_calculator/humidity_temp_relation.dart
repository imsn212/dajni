// humidity_temp_relation.dart

/// علاقة الرطوبة بالحرارة وتأثيرها على الطيور
class HumidityTempRelation {
  /// حساب الحرارة المثالية المعدلة بناءً على نسبة الرطوبة
  /// القاعدة: كل 10% نقصان في الرطوبة عن 50% يزيد الحرارة المطلوبة بمقدار 1 درجة مئوية
  /// وكل 10% زيادة في الرطوبة عن 50% يقلل الحرارة المطلوبة بمقدار 1 درجة مئوية
  static double getModifiedIdealTemp(double baseIdealTemp, double currentHumidity) {
    // الفرق بين الرطوبة الحالية والرطوبة القياسية (50%)
    double humidityDiff = currentHumidity - 50.0;
    
    // التعديل: زيادة الرطوبة تعني خفض الحرارة والعكس
    double tempModifier = -(humidityDiff / 10.0);
    
    return baseIdealTemp + tempModifier;
  }

  /// الحصول على جدول الحرارة المثالية عند مستويات رطوبة مختلفة
  static Map<int, double> getTempHumidityTable(double baseIdealTemp) {
    return {
      30: getModifiedIdealTemp(baseIdealTemp, 30.0),
      40: getModifiedIdealTemp(baseIdealTemp, 40.0),
      50: getModifiedIdealTemp(baseIdealTemp, 50.0), // الأساس
      60: getModifiedIdealTemp(baseIdealTemp, 60.0),
      70: getModifiedIdealTemp(baseIdealTemp, 70.0),
      80: getModifiedIdealTemp(baseIdealTemp, 80.0),
    };
  }
}
