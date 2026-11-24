import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'controllers/poultry_section_controller.dart';
import 'models/breed_data.dart';
import 'day_care_details_page.dart';

/// صفحة عرض جدول الرعاية (تعرض كل الأيام وتميز اليوم الحالي)
class CareSchedulePage extends StatefulWidget {
  final BreedData breedData;
  final int birdsCount;
  final int currentAge;

  const CareSchedulePage({
    super.key,
    required this.breedData,
    required this.birdsCount,
    required this.currentAge,
  });

  @override
  State<CareSchedulePage> createState() => _CareSchedulePageState();
}

class _CareSchedulePageState extends State<CareSchedulePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // الانتقال لليوم الحالي بعد بناء الواجهة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentDay();
    });
  }

  void _scrollToCurrentDay() {
    // ارتفاع الكارت التقريبي + المسافات
    const double itemHeight = 100.0;
    // نحسب الموقع بناءً على رقم اليوم (مع مراعاة الindex يبدأ من 0)
    final targetIndex = widget.currentAge - 1;
    if (targetIndex > 0 && targetIndex < widget.breedData.days.length) {
      _scrollController.animateTo(
        targetIndex * itemHeight,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.breedData.breedName} - جدول الرعاية'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ملخص سريع
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.orange[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _headerInfo(
                  'العمر الحالي',
                  '${widget.currentAge} يوم',
                  isActive: true,
                ),
                _headerInfo('عدد الطيور', '${widget.birdsCount}'),
                _headerInfo('مدة الدورة', '${widget.breedData.maxDays} يوم'),
              ],
            ),
          ),

          // قائمة الأيام
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: widget.breedData.days.length,
              itemBuilder: (context, index) {
                final dayData = widget.breedData.days[index];
                final isCurrentDay = dayData.day == widget.currentAge;

                return Card(
                  elevation: isCurrentDay ? 8 : 2,
                  color: isCurrentDay ? Colors.orange[50] : Colors.white,
                  shadowColor: isCurrentDay ? Colors.orange : null,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isCurrentDay
                        ? const BorderSide(color: Color(0xFFF39C12), width: 2)
                        : BorderSide.none,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: isCurrentDay
                          ? const Color(0xFFF39C12)
                          : Colors.grey[300],
                      radius: 25,
                      child: Text(
                        '${dayData.day}',
                        style: TextStyle(
                          color: isCurrentDay ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    title: Text(
                      isCurrentDay
                          ? 'اليوم ${dayData.day} (الحالي)'
                          : 'اليوم ${dayData.day}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCurrentDay
                            ? const Color(0xFFE67E22)
                            : Colors.black87,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        const Icon(
                          LucideIcons.thermometer,
                          size: 14,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text('${dayData.temperatureCelsius}°C'),
                        const SizedBox(width: 16),
                        const Icon(
                          LucideIcons.wheat,
                          size: 14,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text('${dayData.feedAmountPerBird} جم'),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DayCareDetailsPage(
                            dayData: dayData,
                            birdsCount: widget.birdsCount,
                            breedName: widget.breedData.breedName,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          // زر حذف الدورة الحالية
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: () async {
                // تأكيد الحذف
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('حذف الدورة الحالية'),
                    content: const Text(
                      'هل أنت متأكد من حذف الدورة الحالية؟ لا يمكن التراجع عن هذا الإجراء.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('إلغاء'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('حذف'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  // استدعاء الكنترول للحذف
                  await PoultrySectionController().deleteCycle();
                  if (context.mounted) {
                    Navigator.pop(context); // الرجوع للصفحة السابقة
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حذف الدورة بنجاح')),
                    );
                  }
                }
              },
              icon: const Icon(LucideIcons.trash2),
              label: const Text(
                'مسح الدورة الحالية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE74C3C), // لون أحمر للحذف
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerInfo(String label, String value, {bool isActive = false}) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFFE67E22) : Colors.grey[600],
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isActive ? const Color(0xFFE67E22) : const Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }
}
