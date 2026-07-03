import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart'; // ✅ استيراد enum
import 'package:dajn/pages/cycleshome/feasibility/widgets/cost_input_section.dart'; // ✅ استيراد FeedUnitType

class FeasibilityCalculator {
  static double calculateTotalCost({
    required double chicksCount,
    required double chickPrice,
    required double labor,
    required double feedAmount,
    required double feedPrice,
    required FeedUnitType feedUnitType, // ✅ إضافة نوع وحدة العلف
    // ✅ قيم التكاليف وأنواع الإدخال
    required double heatingValue,
    required CostInputType heatingInputType,
    required double electricityValue,
    required CostInputType electricityInputType,
    required double medicineValue,
    required CostInputType medicineInputType,
    required double woodValue,
    required CostInputType woodInputType,
    required double maintenanceValue,
    required CostInputType maintenanceInputType,
  }) {
    final chickTotalCost = chicksCount * chickPrice;
    final feedCost = calculateFeedCost(feedAmount: feedAmount, feedPrice: feedPrice, feedUnitType: feedUnitType); // ✅ استخدام دالة حساب العلف الجديدة

    // ✅ حساب تكلفة التدفئة بناءً على نوع الإدخال
    final heatingCost = heatingInputType == CostInputType.perChick
        ? heatingValue * chicksCount
        : heatingValue;

    // ✅ حساب تكلفة الكهرباء بناءً على نوع الإدخال
    final electricityCost = electricityInputType == CostInputType.perChick
        ? electricityValue * chicksCount
        : electricityValue;

    // ✅ حساب تكلفة الأدوية بناءً على نوع الإدخال
    final medicineCost = medicineInputType == CostInputType.perChick
        ? medicineValue * chicksCount
        : medicineValue;

    // ✅ حساب تكلفة النشارة بناءً على نوع الإدخال
    final woodCost = woodInputType == CostInputType.perChick
        ? woodValue * chicksCount
        : woodValue;

    // ✅ حساب تكلفة الصيانة بناءً على نوع الإدخال
    final maintenanceCost = maintenanceInputType == CostInputType.perChick
        ? maintenanceValue * chicksCount
        : maintenanceValue;

    return chickTotalCost +
        labor +
        feedCost +
        heatingCost +
        electricityCost +
        medicineCost +
        woodCost +
        maintenanceCost;
  }

  // ✅ دالة جديدة لحساب تكلفة العلف بناءً على الوحدة
  static double calculateFeedCost({
    required double feedAmount,
    required double feedPrice,
    required FeedUnitType feedUnitType,
  }) {
    if (feedUnitType == FeedUnitType.ton) {
      // إذا كان المستخدم قد أدخل الكمية بالطن والسعر بالطن،
      // فإن التكلفة الإجمالية هي الكمية بالطن * سعر الطن.
      return feedAmount * feedPrice;
    } else {
      // إذا كان المستخدم قد أدخل الكمية بالكيلو والسعر بالكيلو،
      // فإن التكلفة الإجمالية هي الكمية بالكيلو * سعر الكيلو.
      return feedAmount * feedPrice;
    }
  }

  static double calculateRevenue({
    required double weight,
    required double pricePerKilo,
  }) {
    return weight * pricePerKilo;
  }

  static double calculateNetProfit({
    required double totalCost,
    required double totalRevenue,
  }) {
    return totalRevenue - totalCost;
  }
}
