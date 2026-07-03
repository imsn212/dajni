import 'package:flutter/material.dart';
import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart'; // ✅ استيراد enum

/// 🧱 هذا الويجت مسؤول عن إدخال "التكاليف" المختلفة في دراسة الجدوى.
/// الكنترولرات يتم تمريرها من الصفحة الرئيسية.

// ✅ تعريف نوع وحدة العلف (طن أو كيلو)
enum FeedUnitType { ton, kilo }

class CostInputSection extends StatelessWidget {
  final TextEditingController laborController;

  // ✅ متحكمات العلف مع نوع الوحدة ووظيفة التغيير
  final TextEditingController feedAmountController;
  final TextEditingController feedPriceController;
  final FeedUnitType feedUnitType; // ✅ جديد: نوع وحدة العلف
  final ValueChanged<FeedUnitType> onFeedUnitTypeChanged; // ✅ جديد: لتغيير وحدة العلف

  // ✅ المتحكمات وأنواع الإدخال ووظائف التغيير لكل بند
  final TextEditingController heatingController;
  final CostInputType heatingInputType;
  final ValueChanged<CostInputType> onHeatingInputTypeChanged;

  final TextEditingController electricityController;
  final CostInputType electricityInputType;
  final ValueChanged<CostInputType> onElectricityInputTypeChanged;

  final TextEditingController medicineController;
  final CostInputType medicineInputType;
  final ValueChanged<CostInputType> onMedicineInputTypeChanged;

  final TextEditingController woodController;
  final CostInputType woodInputType;
  final ValueChanged<CostInputType> onWoodInputTypeChanged;

  final TextEditingController maintenanceController;
  final CostInputType maintenanceInputType;
  final ValueChanged<CostInputType> onMaintenanceInputTypeChanged;

  const CostInputSection({
    super.key,
    required this.laborController,
    // ✅ متطلبات العلف الجديدة
    required this.feedAmountController,
    required this.feedPriceController,
    required this.feedUnitType,
    required this.onFeedUnitTypeChanged,
    // ✅ متطلبات التكاليف الأخرى
    required this.heatingController,
    required this.heatingInputType,
    required this.onHeatingInputTypeChanged,
    required this.electricityController,
    required this.electricityInputType,
    required this.onElectricityInputTypeChanged,
    required this.medicineController,
    required this.medicineInputType,
    required this.onMedicineInputTypeChanged,
    required this.woodController,
    required this.woodInputType,
    required this.onWoodInputTypeChanged,
    required this.maintenanceController,
    required this.maintenanceInputType,
    required this.onMaintenanceInputTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        const Text(
          'تفاصيل التكاليف',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        _buildInputField(label: 'تكلفة العمال', controller: laborController),

        // ✅ حقول العلف مع خيار "بالطن" أو "بالكيلو"
        _buildFeedInputFieldsWithOption(
          amountController: feedAmountController,
          priceController: feedPriceController,
          unitType: feedUnitType,
          onUnitTypeChanged: onFeedUnitTypeChanged,
        ),

        // ✅ حقول التكلفة مع خيار "لكل كتكوت" أو "إجمالي"
        _buildCostInputFieldWithOption(
          label: 'تكلفة التدفئة',
          controller: heatingController,
          inputType: heatingInputType,
          onInputTypeChanged: onHeatingInputTypeChanged, // ✅ تم التصحيح
        ),
        _buildCostInputFieldWithOption(
          label: 'تكلفة الكهرباء',
          controller: electricityController,
          inputType: electricityInputType,
          onInputTypeChanged: onElectricityInputTypeChanged, // ✅ تم التصحيح
        ),
        _buildCostInputFieldWithOption(
          label: 'تكلفة الأدوية',
          controller: medicineController,
          inputType: medicineInputType,
          onInputTypeChanged: onMedicineInputTypeChanged, // ✅ تم التصحيح
        ),
        _buildCostInputFieldWithOption(
          label: 'تكلفة النشارة',
          controller: woodController,
          inputType: woodInputType,
          onInputTypeChanged: onWoodInputTypeChanged, // ✅ تم التصحيح
        ),
        _buildCostInputFieldWithOption(
          label: 'تكلفة الصيانة',
          controller: maintenanceController,
          inputType: maintenanceInputType,
          onInputTypeChanged: onMaintenanceInputTypeChanged, // ✅ تم التصحيح
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  /// 📦 مكون مشترك لبناء حقل إدخال بتنسيق موحد
  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'أدخل $label',
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // ✅ مكون جديد لحقل إدخال التكلفة مع خيار "لكل كتكوت" أو "إجمالي"
  Widget _buildCostInputFieldWithOption({
    required String label,
    required TextEditingController controller,
    required CostInputType inputType,
    required ValueChanged<CostInputType> onInputTypeChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Row(
            children: [
              Expanded(
                child: RadioListTile<CostInputType>(
                  title: const Text('لكل كتكوت'),
                  value: CostInputType.perChick,
                  groupValue: inputType,
                  onChanged: (value) {
                    if (value != null) onInputTypeChanged(value);
                  },
                ),
              ),
              Expanded(
                child: RadioListTile<CostInputType>(
                  title: const Text('إجمالي'),
                  value: CostInputType.total,
                  groupValue: inputType,
                  onChanged: (value) {
                    if (value != null) onInputTypeChanged(value);
                  },
                ),
              ),
            ],
          ),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: inputType == CostInputType.perChick
                  ? '$label للكتكوت الواحد'
                  : 'إجمالي $label',
              hintText: inputType == CostInputType.perChick
                  ? 'أدخل $label للكتكوت الواحد'
                  : 'أدخل إجمالي $label',
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ مكون جديد لحقول العلف مع خيار "بالطن" أو "بالكيلو"
  Widget _buildFeedInputFieldsWithOption({
    required TextEditingController amountController,
    required TextEditingController priceController,
    required FeedUnitType unitType,
    required ValueChanged<FeedUnitType> onUnitTypeChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تفاصيل العلف',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Row(
          children: [
            Expanded(
              child: RadioListTile<FeedUnitType>(
                title: const Text('بالطن'),
                value: FeedUnitType.ton,
                groupValue: unitType,
                onChanged: (value) {
                  if (value != null) onUnitTypeChanged(value);
                },
              ),
            ),
            Expanded(
              child: RadioListTile<FeedUnitType>(
                title: const Text('بالكيلو'),
                value: FeedUnitType.kilo,
                groupValue: unitType,
                onChanged: (value) {
                  if (value != null) onUnitTypeChanged(value);
                },
              ),
            ),
          ],
        ),
        _buildInputField(
          label: unitType == FeedUnitType.ton ? 'كمية العلف (بالطن)' : 'كمية العلف (بالكيلو)',
          controller: amountController,
        ),
        _buildInputField(
          label: unitType == FeedUnitType.ton ? 'سعر الطن' : 'سعر الكيلو',
          controller: priceController,
        ),
      ],
    );
  }
}
