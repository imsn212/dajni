import 'package:flutter/material.dart';
import 'package:dajn/pages/cycleshome/feasibility/utils/feasibility_calculator.dart';
import 'package:dajn/pages/cycleshome/feasibility/result_page.dart';
import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart'; 
import 'package:dajn/pages/cycleshome/feasibility/widgets/cost_input_section.dart'; 
import 'package:google_fonts/google_fonts.dart';

class CalculateButton extends StatelessWidget {
  final TextEditingController chicksController;
  final TextEditingController chickPriceController;
  final TextEditingController laborController;

  // العلف
  final TextEditingController feedAmountController;
  final TextEditingController feedPriceController;
  final FeedUnitType feedUnitType;
  // ✅ المتغير الجديد لاسم شركة العلف
  final String? selectedFeedCompany;

  // البنود الأخرى
  final TextEditingController heatingController;
  final CostInputType heatingInputType;
  final TextEditingController electricityController;
  final CostInputType electricityInputType;
  final TextEditingController medicineController;
  final CostInputType medicineInputType;
  final TextEditingController woodController;
  final CostInputType woodInputType;
  final TextEditingController maintenanceController;
  final CostInputType maintenanceInputType;

  final TextEditingController weightController;
  final TextEditingController pricePerKiloController;

  // اسم الشركة
  final String? selectedCompany;

  const CalculateButton({
    super.key,
    required this.chicksController,
    required this.chickPriceController,
    required this.laborController,
    required this.feedAmountController,
    required this.feedPriceController,
    required this.feedUnitType,
    // ✅ إضافة selectedFeedCompany
    required this.selectedFeedCompany,
    required this.heatingController,
    required this.heatingInputType,
    required this.electricityController,
    required this.electricityInputType,
    required this.medicineController,
    required this.medicineInputType,
    required this.woodController,
    required this.woodInputType,
    required this.maintenanceController,
    required this.maintenanceInputType,
    required this.weightController,
    required this.pricePerKiloController,
    required this.selectedCompany,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        final double chicksCount = double.tryParse(chicksController.text) ?? 0;
        final double chickPrice = double.tryParse(chickPriceController.text) ?? 0;
        final double labor = double.tryParse(laborController.text) ?? 0;

        double feedAmount = double.tryParse(feedAmountController.text) ?? 0;
        double feedPrice = double.tryParse(feedPriceController.text) ?? 0;

        final double heatingValue = double.tryParse(heatingController.text) ?? 0;
        final double electricityValue = double.tryParse(electricityController.text) ?? 0;
        final double medicineValue = double.tryParse(medicineController.text) ?? 0;
        final double woodValue = double.tryParse(woodController.text) ?? 0;
        final double maintenanceValue = double.tryParse(maintenanceController.text) ?? 0;

        final double chickTotalCost = chicksCount * chickPrice;
        final double laborCost = labor;
        final double heatingTotalCost = heatingInputType == CostInputType.perChick
            ? heatingValue * chicksCount
            : heatingValue;
        final double electricityTotalCost = electricityInputType == CostInputType.perChick
            ? electricityValue * chicksCount
            : electricityValue;
        final double medicineTotalCost = medicineInputType == CostInputType.perChick
            ? medicineValue * chicksCount
            : medicineValue;
        final double woodTotalCost = woodInputType == CostInputType.perChick
            ? woodValue * chicksCount
            : woodValue;
        final double maintenanceTotalCost = maintenanceInputType == CostInputType.perChick
            ? maintenanceValue * chicksCount
            : maintenanceValue;

        final double totalCost = FeasibilityCalculator.calculateTotalCost(
          chicksCount: chicksCount,
          chickPrice: chickPrice,
          labor: labor,
          feedAmount: feedAmount,
          feedPrice: feedPrice,
          feedUnitType: feedUnitType,
          heatingValue: heatingValue,
          heatingInputType: heatingInputType,
          electricityValue: electricityValue,
          electricityInputType: electricityInputType,
          medicineValue: medicineValue,
          medicineInputType: medicineInputType,
          woodValue: woodValue,
          woodInputType: woodInputType,
          maintenanceValue: maintenanceValue,
          maintenanceInputType: maintenanceInputType,
        );

        final double feedTotalCost = FeasibilityCalculator.calculateFeedCost(
          feedAmount: feedAmount,
          feedPrice: feedPrice,
          feedUnitType: feedUnitType,
        );

        final double totalRevenue = FeasibilityCalculator.calculateRevenue(
          weight: double.tryParse(weightController.text) ?? 0,
          pricePerKilo: double.tryParse(pricePerKiloController.text) ?? 0,
        );

        final double netProfit = FeasibilityCalculator.calculateNetProfit(
          totalCost: totalCost,
          totalRevenue: totalRevenue,
        );

        // تكلفة لكل كتكوت
        final double heatingPerChickCalculated = heatingInputType == CostInputType.total && chicksCount > 0
            ? heatingValue / chicksCount
            : heatingValue;

        final double electricityPerChickCalculated = electricityInputType == CostInputType.total && chicksCount > 0
            ? electricityValue / chicksCount
            : electricityValue;

        final double medicinePerChickCalculated = medicineInputType == CostInputType.total && chicksCount > 0
            ? medicineValue / chicksCount
            : medicineValue;

        final double woodPerChickCalculated = woodInputType == CostInputType.total && chicksCount > 0
            ? woodValue / chicksCount
            : woodValue;

        final double maintenancePerChickCalculated = maintenanceInputType == CostInputType.total && chicksCount > 0
            ? maintenanceValue / chicksCount
            : maintenanceValue;

        // متوسط التكلفة لكل كتكوت
        final double averageCostPerChick = chicksCount > 0
            ? (chickTotalCost +
                feedTotalCost +
                laborCost +
                heatingTotalCost +
                electricityTotalCost +
                medicineTotalCost +
                woodTotalCost +
                maintenanceTotalCost) / chicksCount
            : 0;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultPage(
              totalCost: totalCost,
              totalRevenue: totalRevenue,
              netProfit: netProfit,
              heatingPerChick: heatingPerChickCalculated,
              electricityPerChick: electricityPerChickCalculated,
              medicinePerChick: medicinePerChickCalculated,
              woodPerChick: woodPerChickCalculated,
              maintenancePerChick: maintenancePerChickCalculated,
              chickensCost: chickTotalCost,
              laborCost: laborCost,
              feedCost: feedTotalCost,
              heatingCost: heatingTotalCost,
              electricityCost: electricityTotalCost,
              medicineCost: medicineTotalCost,
              woodCost: woodTotalCost,
              maintenanceCost: maintenanceTotalCost,
              heatingInputType: heatingInputType,
              electricityInputType: electricityInputType,
              medicineInputType: medicineInputType,
              woodInputType: woodInputType,
              maintenanceInputType: maintenanceInputType,
              chickensCount: chicksCount.toInt(),
              chickenPrice: chickPrice,
              laborersCount: 1,
              laborerSalary: labor,
              feedQuantity: feedAmount,
              feedPrice: feedPrice,
              chickensCompany: selectedCompany ?? 'غير محدد',
              averageCostPerChick: averageCostPerChick, 
              chickenCompany: '', 
              feedUnitType: feedUnitType,
              // ✅ تمرير اسم شركة العلف هنا
              feedCompany: selectedFeedCompany ?? 'غير محدد',
            ),
          ),
        );
      },
      icon: const Icon(Icons.calculate, size: 28),
      label: Text(
        'احسب النتائج',
        style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: Colors.teal.shade600,
        foregroundColor: Colors.white,
        elevation: 10,
        shadowColor: Colors.teal.shade200,
      ),
    );
  }
}
