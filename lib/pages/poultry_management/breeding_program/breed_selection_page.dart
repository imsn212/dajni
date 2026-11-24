import 'package:flutter/material.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'controllers/poultry_section_controller.dart';
import 'care_schedule_page.dart';
import 'cycle_data_report_page.dart';

class BreedSelectionPage extends StatefulWidget {
  const BreedSelectionPage({super.key});

  @override
  State<BreedSelectionPage> createState() => _BreedSelectionPageState();
}

class _BreedSelectionPageState extends State<BreedSelectionPage> {
  final _controller = PoultrySectionController(); // كائن التحكم (Controller)

  int? selectedIndex; // مؤشر السلالة المختارة
  final _birdsCountController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool _hasActiveCycle = false; // هل توجد دورة محفوظة؟

  @override
  void initState() {
    super.initState();
    _checkActiveCycle();
  }

  /// التحقق من وجود دورة وتحديث الواجهة
  Future<void> _checkActiveCycle() async {
    final hasCycle = await _controller.hasSavedCycle();
    if (mounted) {
      setState(() => _hasActiveCycle = hasCycle);
    }
  }

  @override
  void dispose() {
    _birdsCountController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  /// دالة لحفظ بيانات الدورة الحالية وبدء الحساب
  Future<void> _calculateAndNavigate() async {
    if (!_formKey.currentState!.validate()) return;

    // التحقق من اختيار السلالة
    if (selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برجاء اختيار السلالة من الأعلى')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final birdsCount = int.parse(_birdsCountController.text);
      final currentAge = int.parse(_ageController.text);

      // استدعاء الكنترول لمعالجة البيانات وحفظ الدورة
      final breedData = await _controller.processAndSaveCycle(
        breedIndex: selectedIndex!,
        birdsCount: birdsCount,
        currentAge: currentAge,
      );

      if (!mounted) return;

      // الانتقال إلى صفحة جدول الرعاية (View)
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CareSchedulePage(
            breedData: breedData,
            birdsCount: birdsCount,
            currentAge: currentAge,
          ),
        ),
      );

      // تحديث الحالة عند العودة (قد يكون المستخدم بدأ دورة جديدة)
      _checkActiveCycle();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// دالة لمتابعة الدورة المحفوظة مسبقاً
  Future<void> _resumeSavedCycle() async {
    setState(() => isLoading = true);

    try {
      // استدعاء الكنترول لاسترجاع البيانات
      final result = await _controller.resumeCycle();

      if (!mounted) return;

      // الانتقال للجدول
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CareSchedulePage(
            breedData: result['breedData'],
            birdsCount: result['birdsCount'],
            currentAge: result['currentAge'],
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'برنامج التربية',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // مسافة علوية لإنزال المحتوى قليلاً
              const SizedBox(height: 40),

              // قائمة اختيار السلالة (صور)
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: PoultrySectionController.breedsMetadata.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final breed =
                        PoultrySectionController.breedsMetadata[index];
                    final isSelected = selectedIndex == index;

                    return GestureDetector(
                      onTap: () => setState(() => selectedIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 110,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFF39C12).withOpacity(0.1)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFF39C12)
                                : Colors.grey.shade200,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? const Color(0xFFF39C12).withOpacity(0.2)
                                  : Colors.grey.shade100,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // صورة السلالة
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                breed['image']!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.contain,
                                errorBuilder: (c, o, s) => Icon(
                                  Icons.broken_image,
                                  size: 40,
                                  color: Colors.grey.shade300,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // اسم السلالة
                            Text(
                              breed['name']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? const Color(0xFFF39C12)
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              // حقول الإدخال (العدد أولاً ثم العمر)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _birdsCountController,
                      label: 'ادخل عدد الدجاج',
                      icon: LucideIcons.hash,
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _ageController,
                      label: 'ادخل عمر الدجاجه',
                      icon: LucideIcons.egg,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),

              // أزرار التحكم
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    // زر معرفة البرنامج (بدء جديد وحفظ)
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _calculateAndNavigate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF39C12),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 3,
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'معرفة برنامج التربية',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // زر متابعة الدورة الحالية
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: OutlinedButton(
                        onPressed: isLoading ? null : _resumeSavedCycle,
                        style: OutlinedButton.styleFrom(
                          // تغيير اللون بناءً على وجود دورة محفوظة
                          backgroundColor: _hasActiveCycle
                              ? const Color(0xFF2ECC71) // أخضر إذا نشط
                              : Colors.transparent,
                          foregroundColor: _hasActiveCycle
                              ? Colors.white
                              : Colors.black87,
                          side: BorderSide(
                            color: _hasActiveCycle
                                ? Colors.transparent
                                : Colors.grey,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          'متابعة الدورة الحالية${_hasActiveCycle ? " (نشطة)" : ""}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // زر عرض بيانات الدورة (يظهر فقط عند وجود دورة)
                    if (_hasActiveCycle) ...[
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CycleDataReportPage(),
                              ),
                            );
                          },
                          icon: const Icon(LucideIcons.fileSpreadsheet),
                          label: const Text(
                            'عرض بيانات الدورة الحالية',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue[700],
                            side: BorderSide(
                              color: Colors.blue[700]!,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: Colors.grey),
          suffixIcon: Icon(
            icon,
            color: Colors.black54,
          ), // الأيقونة في اليمين (suffix لأن الاتجاه RTL قد يعكسها)
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
        ),
        validator: (val) {
          if (val == null || val.isEmpty) return 'مطلوب';
          if (int.tryParse(val) == null) return 'رقم غير صحيح';
          return null;
        },
      ),
    );
  }
}
