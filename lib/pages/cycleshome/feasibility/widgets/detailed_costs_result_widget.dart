import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/cost_input_section.dart'; // Import for CostInputType and FeedUnitType
import 'cost_card_result_widget.dart'; // Import the new CostCardWidget
import 'detail_popup_result_widget.dart'; // Import the new DetailPopupWidget

class DetailedCostsWidget extends StatelessWidget {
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
  final String feedCompany;
  final FeedUnitType feedUnitType;
  final double averageCostPerChick;

  const DetailedCostsWidget({
    super.key,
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
    required this.averageCostPerChick,
  });

  void _showCostDetails(
      BuildContext context, String title, Map<String, dynamic> details) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return DetailPopupWidget(title: title, details: details);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Define variables for displaying details based on unit type
    String feedQuantityUnit = feedUnitType == FeedUnitType.ton ? 'طن' : 'كيلو';
    String feedPriceUnit =
        feedUnitType == FeedUnitType.ton ? 'جنيه للطن' : 'جنيه للكيلو';
    double feedPerChick = chickensCount > 0 ? feedQuantity / chickensCount : 0;
    String feedPerChickUnit =
        feedUnitType == FeedUnitType.ton ? 'طن لكل كتكوت' : 'كيلو لكل كتكوت';
    double feedCostPerChick = chickensCount > 0 ? feedCost / chickensCount : 0;

    return Column(
      children: [
        CostCardWidget(
          title: 'تكلفة الكتاكيت',
          totalValue: chickensCost,
          icon: Icons.egg_alt,
          iconColor: Colors.orange.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة الكتاكيت', {
            'color': Colors.orange.shade700,
            'icon': Icons.egg_alt,
            'totalCost': chickensCost,
            'items': [
              {'label': 'اسم الشركة', 'value': chickensCompany, 'unit': ''},
              {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
              {'label': 'سعر الكتكوت الواحد', 'value': chickenPrice.toStringAsFixed(2), 'unit': 'جنيه'},
              {'label': 'متوسط التكلفة لكل كتكوت (إجمالي)', 'value': averageCostPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
            ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة العمال',
          totalValue: laborCost,
          icon: Icons.person,
          iconColor: Colors.brown.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة العمال', {
            'color': Colors.brown.shade700,
            'icon': Icons.person,
            'totalCost': laborCost,
            'items': [
              {'label': 'عدد العمال', 'value': laborersCount.toString(), 'unit': 'عامل'},
              {'label': 'راتب العامل الواحد', 'value': laborerSalary.toStringAsFixed(2), 'unit': 'جنيه'},
              {'label': 'التكلفة لكل كتكوت', 'value': (chickensCount > 0 ? laborCost / chickensCount : 0).toStringAsFixed(2), 'unit': 'جنيه'},
            ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة العلف',
          totalValue: feedCost,
          icon: Icons.grass,
          iconColor: Colors.lightGreen.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة العلف', {
            'color': Colors.lightGreen.shade700,
            'icon': Icons.grass,
            'totalCost': feedCost,
            'items': [
              {'label': 'اسم شركة العلف', 'value': feedCompany, 'unit': ''},
              {'label': 'كمية العلف', 'value': feedQuantity.toStringAsFixed(2), 'unit': feedQuantityUnit},
              {'label': 'سعر الوحدة', 'value': feedPrice.toStringAsFixed(2), 'unit': feedPriceUnit},
              {'label': 'العلف لكل كتكوت', 'value': feedPerChick.toStringAsFixed(2), 'unit': feedPerChickUnit},
              {'label': 'التكلفة لكل كتكوت', 'value': feedCostPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
            ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة التدفئة',
          totalValue: heatingCost,
          perChickValue: heatingPerChick,
          inputType: heatingInputType,
          icon: Icons.whatshot,
          iconColor: Colors.red.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة التدفئة', {
            'color': Colors.red.shade700,
            'icon': Icons.whatshot,
            'totalCost': heatingCost,
            'items': heatingInputType == CostInputType.total
                ? [
                    {'label': 'التكلفة الإجمالية المدخلة', 'value': heatingCost.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'التكلفة لكل كتكوت', 'value': heatingPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                  ]
                : [
                    {'label': 'التكلفة لكل كتكوت', 'value': heatingPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                    {'label': 'الإجمالي المحسوب', 'value': heatingCost.toStringAsFixed(2), 'unit': 'جنيه'},
                  ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة الكهرباء',
          totalValue: electricityCost,
          perChickValue: electricityPerChick,
          inputType: electricityInputType,
          icon: Icons.lightbulb_outline,
          iconColor: Colors.amber.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة الكهرباء', {
            'color': Colors.amber.shade700,
            'icon': Icons.lightbulb_outline,
            'totalCost': electricityCost,
            'items': electricityInputType == CostInputType.total
                ? [
                    {'label': 'التكلفة الإجمالية المدخلة', 'value': electricityCost.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'التكلفة لكل كتكوت', 'value': electricityPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                  ]
                : [
                    {'label': 'التكلفة لكل كتكوت', 'value': electricityPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                    {'label': 'الإجمالي المحسوب', 'value': electricityCost.toStringAsFixed(2), 'unit': 'جنيه'},
                  ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة الأدوية',
          totalValue: medicineCost,
          perChickValue: medicinePerChick,
          inputType: medicineInputType,
          icon: Icons.medical_services,
          iconColor: Colors.teal.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة الأدوية', {
            'color': Colors.teal.shade700,
            'icon': Icons.medical_services,
            'totalCost': medicineCost,
            'items': medicineInputType == CostInputType.total
                ? [
                    {'label': 'التكلفة الإجمالية المدخلة', 'value': medicineCost.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'التكلفة لكل كتكوت', 'value': medicinePerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                  ]
                : [
                    {'label': 'التكلفة لكل كتكوت', 'value': medicinePerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                    {'label': 'الإجمالي المحسوب', 'value': medicineCost.toStringAsFixed(2), 'unit': 'جنيه'},
                  ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة النشارة',
          totalValue: woodCost,
          perChickValue: woodPerChick,
          inputType: woodInputType,
          icon: Icons.layers,
          iconColor: Colors.brown.shade400,
          onTap: () => _showCostDetails(context, 'تكلفة النشارة', {
            'color': Colors.brown.shade400,
            'icon': Icons.layers,
            'totalCost': woodCost,
            'items': woodInputType == CostInputType.total
                ? [
                    {'label': 'التكلفة الإجمالية المدخلة', 'value': woodCost.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'التكلفة لكل كتكوت', 'value': woodPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                  ]
                : [
                    {'label': 'التكلفة لكل كتكوت', 'value': woodPerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                    {'label': 'الإجمالي المحسوب', 'value': woodCost.toStringAsFixed(2), 'unit': 'جنيه'},
                  ],
          }),
        ),
        CostCardWidget(
          title: 'تكلفة الصيانة',
          totalValue: maintenanceCost,
          perChickValue: maintenancePerChick,
          inputType: maintenanceInputType,
          icon: Icons.build,
          iconColor: Colors.grey.shade700,
          onTap: () => _showCostDetails(context, 'تكلفة الصيانة', {
            'color': Colors.grey.shade700,
            'icon': Icons.build,
            'totalCost': maintenanceCost,
            'items': maintenanceInputType == CostInputType.total
                ? [
                    {'label': 'التكلفة الإجمالية المدخلة', 'value': maintenanceCost.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'التكلفة لكل كتكوت', 'value': maintenancePerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                  ]
                : [
                    {'label': 'التكلفة لكل كتكوت', 'value': maintenancePerChick.toStringAsFixed(2), 'unit': 'جنيه'},
                    {'label': 'عدد الكتاكيت', 'value': chickensCount.toString(), 'unit': 'كتكوت'},
                    {'label': 'الإجمالي المحسوب', 'value': maintenanceCost.toStringAsFixed(2), 'unit': 'جنيه'},
                  ],
          }),
        ),
      ],
    );
  }
}
