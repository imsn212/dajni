import 'package:flutter/material.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/basic_info_section.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/cost_input_section.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/revenue_input_section.dart';
import 'package:dajn/pages/cycleshome/feasibility/widgets/calculate_button.dart';
import 'package:google_fonts/google_fonts.dart';

// استيراد ملف البيانات الجديد
import 'package:dajn/utils/data/company_names.dart';

// تعريف نوع التكلفة (لكل كتكوت أو إجمالي)
enum CostInputType { perChick, total }

class FeasibilityPage extends StatefulWidget {
  const FeasibilityPage({super.key});

  @override
  State<FeasibilityPage> createState() => _FeasibilityPageState();
}

class _FeasibilityPageState extends State<FeasibilityPage> {
  // Controllers للحقول الأساسية
  String? selectedType;
  final TextEditingController chicksController = TextEditingController();
  String? selectedCompany;

  void _onCompanyChanged(String? value) {
    setState(() {
      selectedCompany = value;
    });
  }

  final TextEditingController chickPriceController = TextEditingController();

  // شركة العلف (تم نقلها إلى هنا)
  String? selectedFeedCompany;

  // Controllers للتكاليف
  final laborController = TextEditingController();

  // متحكمات العلف ونوع الوحدة
  final TextEditingController feedAmountController = TextEditingController();
  final TextEditingController feedPriceController = TextEditingController();
  FeedUnitType feedUnitType = FeedUnitType.ton; // افتراضيًا طن

  // متحكمات لبنود التكلفة التي يمكن أن تكون لكل كتكوت أو إجمالي
  final TextEditingController heatingController = TextEditingController();
  final TextEditingController electricityController = TextEditingController();
  final TextEditingController medicineController = TextEditingController();
  final TextEditingController woodController = TextEditingController();
  final TextEditingController maintenanceController = TextEditingController();

  // متغيرات حالة لتحديد نوع إدخال التكلفة لكل بند (لكل كتكوت أو إجمالي)
  CostInputType heatingInputType = CostInputType.perChick;
  CostInputType electricityInputType = CostInputType.perChick;
  CostInputType medicineInputType = CostInputType.perChick;
  CostInputType woodInputType = CostInputType.perChick;
  CostInputType maintenanceInputType = CostInputType.perChick;

  // Controllers للإيرادات
  final TextEditingController weightController = TextEditingController();
  final TextEditingController pricePerKiloController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // إزالة زر الرجوع
        automaticallyImplyLeading: false,
        title: Text(
          'دراسة الجدوى',
          style: GoogleFonts.ibmPlexSansArabic(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // قسم البيانات الأساسية
            BasicInfoSection(
              selectedType: selectedType,
              onTypeChanged: (value) => setState(() => selectedType = value),
              chicksController: chicksController,
              selectedCompany: selectedCompany,
              onCompanyChanged: _onCompanyChanged,
              chickPriceController: chickPriceController,
              // استخدام القائمة من ملف البيانات
              companies: chickCompanies,
              selectedFeedCompany: selectedFeedCompany,
              onFeedCompanyChanged: (value) => setState(() => selectedFeedCompany = value),
              // استخدام القائمة من ملف البيانات
              feedCompanies: feedCompanies,
            ),

            const SizedBox(height: 20),

            // قسم التكاليف
            CostInputSection(
              laborController: laborController,
              feedAmountController: feedAmountController,
              feedPriceController: feedPriceController,
              feedUnitType: feedUnitType,
              onFeedUnitTypeChanged: (type) => setState(() => feedUnitType = type),

              heatingController: heatingController,
              heatingInputType: heatingInputType,
              onHeatingInputTypeChanged: (type) => setState(() => heatingInputType = type),

              electricityController: electricityController,
              electricityInputType: electricityInputType,
              onElectricityInputTypeChanged: (type) => setState(() => electricityInputType = type),

              medicineController: medicineController,
              medicineInputType: medicineInputType,
              onMedicineInputTypeChanged: (type) => setState(() => medicineInputType = type),

              woodController: woodController,
              woodInputType: woodInputType,
              onWoodInputTypeChanged: (type) => setState(() => woodInputType = type),

              maintenanceController: maintenanceController,
              maintenanceInputType: maintenanceInputType,
              onMaintenanceInputTypeChanged: (type) => setState(() => maintenanceInputType = type),
            ),

            const SizedBox(height: 20),

            // قسم الإيرادات
            RevenueInputSection(
              weightController: weightController,
              pricePerKiloController: pricePerKiloController,
            ),

            const SizedBox(height: 30),

            // زر الحساب
            CalculateButton(
              chicksController: chicksController,
              chickPriceController: chickPriceController,
              laborController: laborController,
              feedAmountController: feedAmountController,
              feedPriceController: feedPriceController,
              feedUnitType: feedUnitType,

              heatingController: heatingController,
              heatingInputType: heatingInputType,
              electricityController: electricityController,
              electricityInputType: electricityInputType,
              medicineController: medicineController,
              medicineInputType: medicineInputType,
              woodController: woodController,
              woodInputType: woodInputType,
              maintenanceController: maintenanceController,
              maintenanceInputType: maintenanceInputType,

              weightController: weightController,
              pricePerKiloController: pricePerKiloController,
              // إضافة اسم الشركة
              selectedCompany: selectedCompany,
              selectedFeedCompany: selectedFeedCompany,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    chicksController.dispose();
    chickPriceController.dispose();
    laborController.dispose();
    feedAmountController.dispose();
    feedPriceController.dispose();
    heatingController.dispose();
    electricityController.dispose();
    medicineController.dispose();
    woodController.dispose();
    maintenanceController.dispose();
    weightController.dispose();
    pricePerKiloController.dispose();
    super.dispose();
  }
}
