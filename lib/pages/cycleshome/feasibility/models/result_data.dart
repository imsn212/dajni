
import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/cost_input_section.dart';

class ResultData {
  final double totalCost;
  final double totalRevenue;
  final double netProfit;
  final double chickensCost;
  final double laborCost;
  final double feedCost;
  final double heatingCost;
  final double electricityCost;
  final double medicineCost;
  final double woodCost;
  final double maintenanceCost;
  final double heatingPerChick;
  final double electricityPerChick;
  final double medicinePerChick;
  final double woodPerChick;
  final double maintenancePerChick;
  final CostInputType heatingInputType;
  final CostInputType electricityInputType;
  final CostInputType medicineInputType;
  final CostInputType woodInputType;
  final CostInputType maintenanceInputType;
  final int chickensCount;
  final double chickenPrice;
  final int laborersCount;
  final double laborerSalary;
  final double feedQuantity;
  final double feedPrice;
  final String chickensCompany;
  final double averageCostPerChick;
  final FeedUnitType feedUnitType;
  final String feedCompany;

  const ResultData({
    required this.totalCost,
    required this.totalRevenue,
    required this.netProfit,
    required this.chickensCost,
    required this.laborCost,
    required this.feedCost,
    required this.heatingCost,
    required this.electricityCost,
    required this.medicineCost,
    required this.woodCost,
    required this.maintenanceCost,
    required this.heatingPerChick,
    required this.electricityPerChick,
    required this.medicinePerChick,
    required this.woodPerChick,
    required this.maintenancePerChick,
    required this.heatingInputType,
    required this.electricityInputType,
    required this.medicineInputType,
    required this.woodInputType,
    required this.maintenanceInputType,
    required this.chickensCount,
    required this.chickenPrice,
    required this.laborersCount,
    required this.laborerSalary,
    required this.feedQuantity,
    required this.feedPrice,
    required this.chickensCompany,
    required this.averageCostPerChick,
    required this.feedUnitType,
    required this.feedCompany,
  });
}
