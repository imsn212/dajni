import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../controllers/feeding_controller.dart';

class FeedCalculatorWidget extends StatefulWidget {
  final FeedingController controller;

  const FeedCalculatorWidget({super.key, required this.controller});

  @override
  State<FeedCalculatorWidget> createState() => _FeedCalculatorWidgetState();
}

class _FeedCalculatorWidgetState extends State<FeedCalculatorWidget> {
  final _ageController = TextEditingController();
  final _countController = TextEditingController();
  final _durationController = TextEditingController();

  double? _result;

  void _calculate() {
    if (_ageController.text.isEmpty ||
        _countController.text.isEmpty ||
        _durationController.text.isEmpty) {
      return;
    }

    final age = int.tryParse(_ageController.text) ?? 0;
    final count = int.tryParse(_countController.text) ?? 0;
    final duration = int.tryParse(_durationController.text) ?? 0;

    final totalKg = widget.controller.calculateFeedRequirement(
      age,
      count,
      duration,
    );

    setState(() {
      _result = totalKg;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان
            Row(
              children: [
                const Icon(LucideIcons.calculator, color: Color(0xFFF39C12)),
                const SizedBox(width: 10),
                const Text(
                  'حاسبة استهلاك العلف',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 10),

            // حقول الإدخال
            Row(
              children: [
                Expanded(
                  child: _buildInput(
                    controller: _countController,
                    label: 'العدد',
                    icon: LucideIcons.hash,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInput(
                    controller: _ageController,
                    label: 'العمر (يوم)',
                    icon: LucideIcons.calendar,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildInput(
              controller: _durationController,
              label: 'المدة (أيام)',
              icon: LucideIcons.clock,
            ),

            const SizedBox(height: 20),

            // زر الحساب
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF39C12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'احسب الكمية المطلوبة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // النتيجة
            if (_result != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF39C12).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF39C12).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'إجمالي العلف المطلوب',
                      style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_result!.toStringAsFixed(2)} كجم',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE67E22),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'لعدد ${_countController.text} طائر لمدة ${_durationController.text} أيام',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF95A5A6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20), // مسافة إضافية للوحة المفاتيح
          ],
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    );
  }
}
