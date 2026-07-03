import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dropdown_button2/dropdown_button2.dart'; // ✅ استيراد مكتبة dropdown_button2

class BasicInfoSection extends StatelessWidget {
  final String? selectedType;
  final ValueChanged<String?> onTypeChanged;

  final TextEditingController chicksController;
  final String? selectedCompany;
  final ValueChanged<String?> onCompanyChanged;
  final TextEditingController chickPriceController;
  final List<String> companies;

  final String? selectedFeedCompany;
  final ValueChanged<String?> onFeedCompanyChanged;
  final List<String> feedCompanies;

  const BasicInfoSection({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.chicksController,
    required this.selectedCompany,
    required this.onCompanyChanged,
    required this.chickPriceController,
    required this.companies,
    required this.selectedFeedCompany,
    required this.onFeedCompanyChanged,
    required this.feedCompanies,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        const Text(
          'معلومات أساسية',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        // 🟢 1. نوع التربية
        _buildDropdownField(
          context,
          label: 'نوع التربية',
          value: selectedType,
          onChanged: onTypeChanged,
          items: ['أرضي', 'بطاريات'],
          hintText: 'اختر نوع التربية',
        ),

        // 🐥 2. عدد الكتاكيت
        _buildTextField(
          label: 'عدد الكتاكيت',
          controller: chicksController,
        ),

        // 🐥 3. شركة الكتاكيت
        _buildDropdownField(
          context,
          label: 'شركة الكتاكيت',
          value: selectedCompany,
          onChanged: onCompanyChanged,
          items: companies,
          hintText: 'اختر شركة الكتاكيت',
        ),

        // 💰 4. سعر الكتكوت
        _buildTextField(
          label: 'سعر الكتكوت',
          controller: chickPriceController,
        ),

        // 🌽 5. شركة العلف
        _buildDropdownField(
          context,
          label: 'شركة العلف',
          value: selectedFeedCompany,
          onChanged: onFeedCompanyChanged,
          items: feedCompanies,
          hintText: 'اختر شركة العلف',
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  /// 🔷 حقل نصي موحد لتصميم ثابت
  Widget _buildTextField({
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
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
    );
  }

  /// 🔷 قائمة منسدلة موحدة لتصميم ثابت (تم تحسينها باستخدام DropdownButton2)
  Widget _buildDropdownField(
    BuildContext context,
    {
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
    required List<String> items,
    required String hintText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          hint: Text(
            hintText,
            style: GoogleFonts.cairo(
              fontSize: 16,
              color: Theme.of(context).hintColor,
            ),
          ),
          items: items
              .map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Center( // ✅ توسيط النص
                      child: Text(
                        item,
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                          color: value == item ? Colors.teal : Colors.black87, // ✅ تحديد لون العنصر المختار
                        ),
                        textAlign: TextAlign.center, // ✅ توسيط النص
                      ),
                    ),
                  ))
              .toList(),
          value: value,
          onChanged: onChanged,
          iconStyleData: IconStyleData(
            icon: const Icon(Icons.arrow_drop_down, color: Colors.teal),
            iconSize: 28,
            iconEnabledColor: Colors.teal,
            iconDisabledColor: Colors.grey,
          ),
          buttonStyleData: ButtonStyleData(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.shade400,
              ),
              color: Colors.grey.shade50,
            ),
            elevation: 4,
          ),
          // ✅ تم حذف MenuItemStyleData الغير صحيحة
          dropdownStyleData: DropdownStyleData(
            maxHeight: 200,
            width: MediaQuery.of(context).size.width - 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            offset: const Offset(0, 0),
            scrollbarTheme: ScrollbarThemeData(
              radius: const Radius.circular(40),
              thickness: MaterialStateProperty.all<double>(6),
              thumbVisibility: MaterialStateProperty.all<bool>(true),
            ),
          ),
        ),
      ),
    );
  }
}
