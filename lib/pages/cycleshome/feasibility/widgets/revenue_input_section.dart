import 'package:flutter/material.dart';

/// 🧱 هذا الويجت مسؤول عن إدخال بيانات "الإيرادات"
/// مثل: الوزن عند البيع وسعر الكيلو
class RevenueInputSection extends StatelessWidget {
  final TextEditingController weightController;
  final TextEditingController pricePerKiloController;

  const RevenueInputSection({
    super.key,
    required this.weightController,
    required this.pricePerKiloController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),

        const Text(
          'تفاصيل الإيرادات',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        // 🔹 الوزن عند البيع
        _buildInputField(
          label: 'الوزن عند البيع (كجم)',
          controller: weightController,
        ),

        // 🔹 سعر الكيلو
        _buildInputField(
          label: 'سعر الكيلو الواحد',
          controller: pricePerKiloController,
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  /// 📦 هذا المكون يبني TextField موحد الشكل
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
          border: const OutlineInputBorder(),
          hintText: 'أدخل $label',
        ),
      ),
    );
  }
}
