import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dajn/isar_database/isar_service.dart';
import '../../../isar_database/cycles/models/cycle.dart';

/// صفحة إضافة دورة جديدة محفوظة
class AddSavedCyclePage extends StatefulWidget {
  const AddSavedCyclePage({super.key});

  @override
  State<AddSavedCyclePage> createState() => _AddSavedCyclePageState();
}

class _AddSavedCyclePageState extends State<AddSavedCyclePage> {
  DateTime? selectedDate;
  final _formKey = GlobalKey<FormState>();

  // بيانات الدورة
  int numberOfHouses = 1; // عدد العنابر
  int cycleDays = 35; // عدد أيام الدورة (جديد)
  double? initialChickWeight; // وزن الكتكوت عند الاستلام

  // متحكمات عدد الكتاكيت لكل عنبر
  List<TextEditingController> houseBirdControllers = [];

  @override
  void initState() {
    super.initState();
    _updateHouseControllers();
  }

  @override
  void dispose() {
    // التخلص من المتحكمات عند إغلاق الصفحة
    for (var controller in houseBirdControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// تحديث عدد المتحكمات حسب عدد العنابر
  void _updateHouseControllers() {
    if (houseBirdControllers.length < numberOfHouses) {
      // إضافة متحكمات جديدة
      for (int i = houseBirdControllers.length; i < numberOfHouses; i++) {
        houseBirdControllers.add(TextEditingController());
      }
    } else if (houseBirdControllers.length > numberOfHouses) {
      // حذف المتحكمات الزائدة
      for (int i = houseBirdControllers.length; i > numberOfHouses; i--) {
        houseBirdControllers.last.dispose();
        houseBirdControllers.removeLast();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة دورة محفوظة'),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. اختيار التاريخ
              const SectionTitle(title: 'تاريخ بداية الدورة'),
              const SizedBox(height: 10),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Color(0xFFF39C12),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        selectedDate == null
                            ? 'اضغط لاختيار التاريخ'
                            : DateFormat(
                                'MMMM yyyy',
                                'ar',
                              ).format(selectedDate!),
                        style: TextStyle(
                          fontSize: 16,
                          color: selectedDate == null
                              ? const Color(0xFF7F8C8D)
                              : const Color(0xFF2C3E50),
                          fontWeight: selectedDate == null
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: Color(0xFF7F8C8D),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // 2. عدد أيام الدورة (جديد)
              const SectionTitle(title: 'عدد أيام الدورة'),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: cycleDays.toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'أدخل عدد أيام الدورة (افتراضي 35)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixText: 'يوم',
                  prefixIcon: const Icon(
                    Icons.calendar_today,
                    color: Color(0xFFF39C12),
                  ),
                ),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed > 0) {
                    setState(() => cycleDays = parsed);
                  }
                },
                validator: (val) {
                  if (val == null || val.isEmpty) return 'مطلوب';
                  final parsed = int.tryParse(val);
                  if (parsed == null || parsed <= 0) {
                    return 'أدخل عدد صحيح أكبر من صفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 25),

              // 3. عدد العنابر
              const SectionTitle(title: 'عدد العنابر'),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: numberOfHouses.toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'أدخل عدد العنابر',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixText: 'عنابر',
                ),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed > 0) {
                    setState(() {
                      numberOfHouses = parsed;
                      _updateHouseControllers();
                    });
                  }
                },
              ),
              const SizedBox(height: 25),

              // 4. وزن الكتكوت عند الاستلام
              const SectionTitle(title: 'وزن الكتكوت عند الاستلام (جرام)'),
              const SizedBox(height: 10),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'مثال: 40',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixText: 'جرام',
                ),
                onChanged: (val) => initialChickWeight = double.tryParse(val),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'يرجى إدخال الوزن';
                  return null;
                },
              ),
              const SizedBox(height: 25),

              // 5. تفاصيل العنابر (مبسطة - اسم + عدد كتاكيت فقط)
              const SectionTitle(title: 'تفاصيل العنابر'),
              const SizedBox(height: 10),
              ...List.generate(numberOfHouses, (index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // عنوان العنبر
                      Text(
                        'عنبر ${index + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFFF39C12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // عدد الكتاكيت فقط (تم إزالة الأبعاد)
                      TextFormField(
                        controller: houseBirdControllers[index],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'عدد الكتاكيت',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.numbers),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'مطلوب';
                          return null;
                        },
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 40),

              // زر الحفظ
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveCycle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF39C12),
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'حفظ الدورة',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// فتح منتقي التاريخ
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
      locale: const Locale('ar', ''),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFF39C12),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2C3E50),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFF39C12),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  /// حفظ الدورة في قاعدة البيانات
  Future<void> _saveCycle() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى اختيار تاريخ الدورة')));
      return;
    }

    // اسم الدورة من التاريخ
    final name = DateFormat('MMMM yyyy', 'ar').format(selectedDate!);

    // جمع عدد الكتاكيت لكل عنبر
    List<int> houseCounts = [];
    int totalBirds = 0;

    for (int i = 0; i < numberOfHouses; i++) {
      int count = int.tryParse(houseBirdControllers[i].text) ?? 0;
      houseCounts.add(count);
      totalBirds += count;
    }

    String initialBirdsPerHouseJson = houseCounts.toString();

    // إنشاء كائن الدورة
    final cycle = Cycle.create(
      name: name,
      startDate: selectedDate!,
      month: selectedDate!.month,
      year: selectedDate!.year,
      numberOfHouses: numberOfHouses,
      initialChickWeight: initialChickWeight,
      initialBirdsPerHouse: initialBirdsPerHouseJson,
      numberOfBirds: totalBirds,
      cycleDays: cycleDays, // الحقل الجديد
    );

    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // حفظ في قاعدة البيانات
      final id = await IsarService().addCycle(cycle);

      if (!mounted) return;
      Navigator.pop(context); // إغلاق مؤشر التحميل

      if (mounted && id > 0) {
        nav.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text('تم إضافة دورة $name بنجاح'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('فشل حفظ الدورة - لم يتم إنشاء سجل'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted && Navigator.canPop(context)) Navigator.pop(context);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

/// ويدجت عنوان القسم
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2C3E50),
      ),
    );
  }
}
