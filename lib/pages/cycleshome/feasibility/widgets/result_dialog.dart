import 'package:flutter/material.dart';

class ResultDialog extends StatelessWidget {
  final double totalCost;
  final double totalRevenue;
  final double netProfit;

  const ResultDialog({
    super.key,
    required this.totalCost,
    required this.totalRevenue,
    required this.netProfit, required double heatingPerChick, required double electricityPerChick, required double medicinePerChick, required double woodPerChick, required double maintenancePerChick,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('النتائج'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔸 إجمالي التكاليف: ${totalCost.toStringAsFixed(2)} ج'),
          Text('🔹 إجمالي الإيرادات: ${totalRevenue.toStringAsFixed(2)} ج'),
          Text('✅ صافي الربح: ${netProfit.toStringAsFixed(2)} ج'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('تم'),
        ),
      ],
    );
  }
}
