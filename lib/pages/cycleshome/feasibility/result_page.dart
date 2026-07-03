import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dajn/pages/cycleshome/feasibility/cost_chart_page.dart';
import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/cost_input_section.dart'; // استيراد CostInputType و FeedUnitType
import 'package:fl_chart/fl_chart.dart'; // سأفترض وجودها في pubspec.yaml
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // سأفترض وجودها
import 'package:glassmorphism/glassmorphism.dart'; // سأفترض وجودها

// استيراد الودجات الجديدة
import 'package:dajn/pages/cycleshome/feasibility/widgets/summary_result_widget.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/detailed_costs_result_widget.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/chart_button_result_widget.dart';

class ResultPage extends StatelessWidget {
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

  // Parameters for detailed costs
  final int chickensCount;
  final double chickenPrice;
  final int laborersCount;
  final double laborerSalary;
  final double feedQuantity;
  final double feedPrice;
  final String chickensCompany;
  final String feedCompany;
  final FeedUnitType feedUnitType;
  final double averageCostPerChick;

  const ResultPage({
    super.key,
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
    required this.feedCompany,
    required this.feedUnitType,
    required this.averageCostPerChick, required String chickenCompany,
  });

  @override
  Widget build(BuildContext context) {
    // Determine if the profit is positive or negative for icon color

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'نتائج دراسة الجدوى',
          style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // تم تعديل هذا السطر لإزالة سهم الرجوع
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // استخدام SummaryWidget بدلاً من الكود القديم
            SummaryWidget(
              totalRevenue: totalRevenue,
              totalCost: totalCost,
              netProfit: netProfit,
            ),
            const SizedBox(height: 32),
            Text(
              'التكاليف التفصيلية',
              style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // استخدام DetailedCostsWidget بدلاً من الكود القديم
            DetailedCostsWidget(
              chickensCost: chickensCost,
              laborCost: laborCost,
              feedCost: feedCost,
              heatingCost: heatingCost,
              electricityCost: electricityCost,
              medicineCost: medicineCost,
              woodCost: woodCost,
              maintenanceCost: maintenanceCost,
              heatingPerChick: heatingPerChick,
              electricityPerChick: electricityPerChick,
              medicinePerChick: medicinePerChick,
              woodPerChick: woodPerChick,
              maintenancePerChick: maintenancePerChick,
              heatingInputType: heatingInputType,
              electricityInputType: electricityInputType,
              medicineInputType: medicineInputType,
              woodInputType: woodInputType,
              maintenanceInputType: maintenanceInputType,
              chickensCount: chickensCount,
              chickenPrice: chickenPrice,
              laborersCount: laborersCount,
              laborerSalary: laborerSalary,
              feedQuantity: feedQuantity,
              feedPrice: feedPrice,
              chickensCompany: chickensCompany,
              feedCompany: feedCompany,
              feedUnitType: feedUnitType,
              averageCostPerChick: averageCostPerChick,
            ),
            const SizedBox(height: 32),
            // استخدام ChartButtonWidget بدلاً من الكود القديم
            ChartButtonWidget(
              chickensCost: chickensCost,
              laborCost: laborCost,
              feedCost: feedCost,
              heatingCost: heatingCost,
              electricityCost: electricityCost,
              medicineCost: medicineCost,
              woodCost: woodCost,
              maintenanceCost: maintenanceCost,
              totalCost: totalCost,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context); // الرجوع للصفحة السابقة
                },
                icon: const Icon(Icons.arrow_back, size: 28),
                label: Text(
                  'العودة لحساب جديد',
                  style: GoogleFonts.ibmPlexSansArabic(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  elevation: 8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
