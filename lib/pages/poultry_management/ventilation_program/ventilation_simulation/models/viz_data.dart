// viz_data.dart — نماذج بيانات المحاكاة الهندسية
// كل النماذج في ملف واحد للبساطة
import 'dart:math';
import 'package:flutter/material.dart';

/// شريحة واحدة من العنبر (كل 5-10 متر)
class BarnSection {
  final int index;
  final double startMeter;   // بداية الشريحة بالمتر
  final double endMeter;     // نهاية الشريحة بالمتر
  double temperature = 30;   // درجة الحرارة °C
  double humidity = 55;      // الرطوبة %
  double airSpeed = 1.0;     // سرعة الهواء م/ث
  double pressure = -15;     // الضغط Pa
  double effectiveTemp = 30; // الحرارة المحسوسة °C
  double evapRate = 0;       // معدل التبخر لتر/ث
  bool isDeadZone = false;   // منطقة ركود هواء (< 0.15 م/ث)

  BarnSection({required this.index, required this.startMeter, required this.endMeter});

  double get midMeter => (startMeter + endMeter) / 2;
  double get depthRatio => midMeter; // يُقسم على طول العنبر لاحقاً
}


/// نوع المعدة
enum VizEquipType { exhaustFan, circulationFan, coolingPad, heater, window, inlet, sensor }

enum VizCoolingPadPlacement { bothSides, front, rightSide, leftSide }

/// معدة واحدة في العنبر
class VizEquipment {
  final VizEquipType type;
  final String label;
  /// موقع على المحور الأفقي (0=يسار, 1=يمين)
  final double xNorm;
  /// موقع على طول العنبر (0=باب, 1=شفاطات)
  final double yNorm;
  bool isRunning;
  /// نسبة الفتح (للشبابيك) 0-100
  double openPercent;
  /// قطر الشفاط (بوصة)
  double diameterInch;
  
  /// تايمر التشغيل والإيقاف بالدقائق (0 = يعمل باستمرار)
  double timerOnMinutes;
  double timerOffMinutes;
  
  /// هل التايمر حالياً في دورة التشغيل؟
  bool _isTimerActiveNow = true;

  double get dutyPercent {
    if (timerOnMinutes <= 0 && timerOffMinutes <= 0) return 100.0;
    if (timerOnMinutes <= 0) return 0.0;
    return (timerOnMinutes / (timerOnMinutes + timerOffMinutes)) * 100.0;
  }

  /// هل الشفاط يدور فعلياً الآن؟ (بناءً على حالة isRunning والتايمر)
  bool get isActuallySpinning {
    if (!isRunning) return false;
    if (timerOnMinutes <= 0 && timerOffMinutes <= 0) return true;
    return _isTimerActiveNow;
  }
  /// السعة م³/ساعة (محسوبة من القطر)
  double get capacityCMH {
    if (type != VizEquipType.exhaustFan) return 0;
    // حساب تقريبي: CFM = 0.785 * D² * V (حيث V سرعة متوسطة 750 قدم/دقيقة)
    final dFeet = diameterInch / 12.0;
    final cfm = 0.785 * dFeet * dFeet * 750;
    return cfm * 1.699; // تحويل CFM إلى م³/ساعة
  }

  VizEquipment({
    required this.type,
    required this.label,
    required this.xNorm,
    required this.yNorm,
    this.isRunning = true,
    this.openPercent = 100,
    this.diameterInch = 50,
    this.timerOnMinutes = 0,
    this.timerOffMinutes = 0,
  });
  
  // إضافة دالة مساعدة لتحديث حالة التايمر داخلياً
  bool updateTimerState(bool state) {
    if (_isTimerActiveNow != state) {
      _isTimerActiveNow = state;
      return true; // changed
    }
    return false; // not changed
  }
}

/// إعدادات المحاكاة
class VizConfig {
  final double barnLength;
  final double barnWidth;
  final double barnHeight;
  final double idealTemp;
  final double outsideTemp;
  final double? actualInsideTemp;
  final double outsideHumidity;
  final double insideHumidity;
  final int birdCount;
  final int dayNumber;
  final double coolingPadDepth; // عمق خلايا التبريد بالمتر من بداية العنبر
  final VizCoolingPadPlacement coolingPadPlacement; // موقع خلايا التبريد
  final List<VizEquipment> equipment;
  final double curtainOpenPercent; // نسبة فتح الستارة

  VizConfig({
    required this.barnLength,
    required this.barnWidth,
    required this.barnHeight,
    this.idealTemp = 30,
    this.outsideTemp = 35,
    this.actualInsideTemp,
    this.outsideHumidity = 40,
    this.insideHumidity = 60,
    this.birdCount = 5000,
    this.dayNumber = 1,
    this.coolingPadDepth = 10,
    this.coolingPadPlacement = VizCoolingPadPlacement.bothSides,
    this.curtainOpenPercent = 100,
    required this.equipment,
  });

  double get crossSectionArea => barnWidth * barnHeight;

  List<VizEquipment> get fans =>
    equipment.where((e) => e.type == VizEquipType.exhaustFan).toList();
  List<VizEquipment> get windows =>
    equipment.where((e) => e.type == VizEquipType.window).toList();
  List<VizEquipment> get heaters =>
    equipment.where((e) => e.type == VizEquipType.heater).toList();
  bool get hasCoolingPad =>
    equipment.any((e) => e.type == VizEquipType.coolingPad);

  int get runningFanCount => fans.where((f) => f.isRunning).length;
  double get totalFanCapacity =>
    fans.where((f) => f.isRunning).fold(0.0, (s, f) => s + f.capacityCMH * (f.dutyPercent / 100.0));
  
  // السعة اللحظية الفعلية حسب الشفاطات التي تدور الآن
  double get currentInstantFanCapacity =>
    fans.where((f) => f.isActuallySpinning).fold(0.0, (s, f) => s + f.capacityCMH);
    
  double get avgAirSpeed => totalFanCapacity / 3600 / crossSectionArea;
}

/// نوع الخريطة الحرارية
enum VizHeatmapType { temperature, humidity, airSpeed, pressure }

/// جسيم هواء
class VizParticle {
  double x, y;       // موقع طبيعي (0-1)
  double vx, vy;     // سرعة
  double temp;        // حرارة
  double age;         // عمر
  double maxAge;      // عمر أقصى
  double size;        // حجم
  bool active;

  VizParticle()
    : x = 0, y = 0, vx = 0, vy = 0, temp = 30,
      age = 0, maxAge = 5, size = 2, active = false;

  void reset(Random rng, double barnW, {double? insideTemp}) {
    x = 0.05 + rng.nextDouble() * 0.9; // عبر عرض العنبر
    y = 0.02; // من بداية العنبر (الباب)
    vx = (rng.nextDouble() - 0.5) * 0.02;
    vy = 0.05 + rng.nextDouble() * 0.1; // نحو الشفاطات
    
    double baseTemp = insideTemp ?? 30.0;
    temp = baseTemp - 2 + rng.nextDouble() * 4;
    
    age = 0;
    maxAge = 3 + rng.nextDouble() * 4;
    size = 1.5 + rng.nextDouble() * 2;
    active = true;
  }
}
