// materials.dart
// خصائص مواد البناء والعزل ومعاملات الانتقال الحراري والتسريب

import '../../models/barn_data.dart';

/// الثوابت الفيزيائية الأساسية للهواء والحرارة
class PhysicsConstants {
  PhysicsConstants._();

  /// الضغط الجوي القياسي (Pa)
  static const double atmosphericPressurePa = 101325.0;

  /// الحرارة النوعية للهواء الجاف (J/kg·K)
  static const double cpAir = 1006.0;

  /// الحرارة الكامنة لتبخر الماء (J/kg)
  static const double hfgWater = 2.45e6;

  /// عجلة الجاذبية الأرضية (m/s²)
  static const double gravity = 9.81;

  /// معامل التصريف للفتحات (Cd)
  static const double dischargeCoeff = 0.6;

  /// معامل تحويل BTU/h إلى وات (W)
  static const double btuPerHourToWatt = 0.29307;

  /// كثافة الهواء عند درجة حرارة T (°C)
  static double airDensity(double tempC) {
    return atmosphericPressurePa / (287.05 * (tempC + 273.15));
  }
}

/// خصائص مادة السقف
class RoofSpec {
  final double uValue;
  final double solarAbsorptance;
  final String labelAr;

  const RoofSpec({
    required this.uValue,
    required this.solarAbsorptance,
    required this.labelAr,
  });
}

/// خصائص مادة الجدار
class WallSpec {
  final double uValue;
  final String labelAr;

  const WallSpec({
    required this.uValue,
    required this.labelAr,
  });
}

/// جدول مواد السقف والجدران ومعاملات التسريب
class BarnMaterials {
  BarnMaterials._();

  static RoofSpec roofSpec(RoofMaterial material, InsulationLevel fallback) {
    switch (material) {
      case RoofMaterial.legacy:
        final double u = switch (fallback) {
          InsulationLevel.excellent => 0.4,
          InsulationLevel.average => 1.0,
          InsulationLevel.weak => 4.0,
        };
        return RoofSpec(
          uValue: u,
          solarAbsorptance: 0.55,
          labelAr: 'حسب مستوى العزل (${insulationLabel(fallback)})',
        );
      case RoofMaterial.metalNoInsulation:
        return const RoofSpec(
          uValue: 6.5,
          solarAbsorptance: 0.55,
          labelAr: 'صاج بدون عزل',
        );
      case RoofMaterial.metalWithFoil:
        return const RoofSpec(
          uValue: 3.0,
          solarAbsorptance: 0.50,
          labelAr: 'صاج مع رول عازل (فويل)',
        );
      case RoofMaterial.asbestosCement:
        return const RoofSpec(
          uValue: 5.5,
          solarAbsorptance: 0.65,
          labelAr: 'إسبستوس / ألياف أسمنتية',
        );
      case RoofMaterial.sandwich5cm:
        return const RoofSpec(
          uValue: 0.45,
          solarAbsorptance: 0.40,
          labelAr: 'ساندوتش بانل 5 سم',
        );
      case RoofMaterial.sandwich10cm:
        return const RoofSpec(
          uValue: 0.23,
          solarAbsorptance: 0.40,
          labelAr: 'ساندوتش بانل 10 سم',
        );
      case RoofMaterial.metalFiberglass10cm:
        return const RoofSpec(
          uValue: 0.40,
          solarAbsorptance: 0.50,
          labelAr: 'صاج + صوف زجاجي 10 سم',
        );
      case RoofMaterial.puSpray5cm:
        return const RoofSpec(
          uValue: 0.50,
          solarAbsorptance: 0.60,
          labelAr: 'فوم بولي يوريثان مرشوش 5 سم',
        );
      case RoofMaterial.concreteSlab:
        return const RoofSpec(
          uValue: 2.8,
          solarAbsorptance: 0.70,
          labelAr: 'خرسانة مسلحة',
        );
      case RoofMaterial.woodReedStraw:
        return const RoofSpec(
          uValue: 1.8,
          solarAbsorptance: 0.60,
          labelAr: 'خشب / بوص / قش',
        );
    }
  }

  static WallSpec wallSpec(WallMaterial material, InsulationLevel fallback) {
    switch (material) {
      case WallMaterial.legacy:
        final double u = switch (fallback) {
          InsulationLevel.excellent => 0.5,
          InsulationLevel.average => 1.2,
          InsulationLevel.weak => 2.5,
        };
        return WallSpec(
          uValue: u,
          labelAr: 'حسب مستوى العزل (${insulationLabel(fallback)})',
        );
      case WallMaterial.brick12:
        return const WallSpec(uValue: 2.9, labelAr: 'طوب أحمر 12 سم');
      case WallMaterial.brick25:
        return const WallSpec(uValue: 2.0, labelAr: 'طوب أحمر 25 سم');
      case WallMaterial.brickFoam5cm:
        return const WallSpec(uValue: 0.55, labelAr: 'طوب + عزل فوم 5 سم');
      case WallMaterial.concreteBlock20:
        return const WallSpec(uValue: 2.3, labelAr: 'بلوك أسمنتي 20 سم');
      case WallMaterial.sandwich5cm:
        return const WallSpec(uValue: 0.45, labelAr: 'ساندوتش بانل 5 سم');
      case WallMaterial.sandwich10cm:
        return const WallSpec(uValue: 0.23, labelAr: 'ساندوتش بانل 10 سم');
      case WallMaterial.metalSheet:
        return const WallSpec(uValue: 6.0, labelAr: 'صاج');
      case WallMaterial.plasticCurtain:
        return const WallSpec(uValue: 5.8, labelAr: 'ستائر بلاستيك (مفتوح)');
    }
  }

  static String insulationLabel(InsulationLevel level) => switch (level) {
    InsulationLevel.excellent => 'ممتاز',
    InsulationLevel.average => 'متوسط',
    InsulationLevel.weak => 'ضعيف',
  };

  /// معامل مساحة التسريب (م² تسريب لكل م² من الغلاف)
  static double leakageAreaFactor(InsulationLevel level, BarnType barnType) {
    final base = switch (level) {
      InsulationLevel.excellent => 0.0002,
      InsulationLevel.average => 0.0005,
      InsulationLevel.weak => 0.001,
    };
    return barnType == BarnType.open ? base * 3.0 : base;
  }
}
