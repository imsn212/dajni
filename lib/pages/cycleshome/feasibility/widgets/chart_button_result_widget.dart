import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dajn/pages/cycleshome/feasibility/cost_chart_page.dart';

class ChartButtonWidget extends StatelessWidget {
  final double chickensCost;
  final double laborCost;
  final double feedCost;
  final double heatingCost;
  final double electricityCost;
  final double medicineCost;
  final double woodCost;
  final double maintenanceCost;
  final double totalCost;

  const ChartButtonWidget({
    super.key,
    required this.chickensCost,
    required this.laborCost,
    required this.feedCost,
    required this.heatingCost,
    required this.electricityCost,
    required this.medicineCost,
    required this.woodCost,
    required this.maintenanceCost,
    required this.totalCost,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CostChartPage(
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
            ),
          );
        },
        icon: const Icon(Icons.bar_chart, size: 28),
        label: Text(
          'رسم لدراسة الجدوى',
          style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 8,
        ),
      ),
    );
  }
}
