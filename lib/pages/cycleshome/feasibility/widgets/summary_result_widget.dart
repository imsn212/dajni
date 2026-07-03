import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class SummaryWidget extends StatelessWidget {
  final double totalRevenue;
  final double totalCost;
  final double netProfit;

  const SummaryWidget({
    super.key,
    required this.totalRevenue,
    required this.totalCost,
    required this.netProfit,
  });

  Widget _buildSummaryRow({
    required String title,
    required double value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      height: 100,
      child: ListTile(
        leading: Icon(icon, color: color, size: 40),
        title: Text(title,
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle:
            Text('${value.toStringAsFixed(2)} ج', style: GoogleFonts.cairo(fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> mainResults = [
      {
        "title": "إجمالي الإيرادات",
        "value": totalRevenue,
        "icon": Icons.attach_money,
        "color": Colors.green.shade700
      },
      {
        "title": "إجمالي المصروفات",
        "value": totalCost,
        "icon": Icons.money_off,
        "color": Colors.red.shade700
      },
      {
        "title": "صافي الربح",
        "value": netProfit,
        "icon": Icons.trending_up,
        "color": netProfit >= 0 ? Colors.blue.shade700 : Colors.red.shade700
      },
    ];

    // استخدم ListView عادي بدون AnimationLimiter وغيره
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: mainResults.length,
      itemBuilder: (context, index) {
        final item = mainResults[index];
        return _buildSummaryRow(
          title: item["title"],
          value: item["value"],
          icon: item["icon"],
          color: item["color"],
        );
      },
    );
  }
}
