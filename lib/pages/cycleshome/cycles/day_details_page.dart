import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../../isar_database/cycles/models/cycle_day.dart';
import '../../../isar_database/cycles/models/daily_house_stats.dart'; // Correct import
import 'package:dajn/isar_database/isar_service.dart'; // Import IsarService

/// صفحة تفاصيل يوم واحد في دورة العنبر
/// تُستخدم لتسجيل أو تعديل بيانات اليوم
class DayDetailsPage extends StatefulWidget {
  final int cycleId; // معرف الدورة
  final int shedIndex; // رقم العنبر
  final int dayNumber; // رقم اليوم (1, 2, 3, ...)
  final DateTime dayDate; // تاريخ اليوم
  final DailyHouseStats? existingData; // البيانات الموجودة (للتعديل)

  const DayDetailsPage({
    super.key,
    required this.cycleId,
    required this.shedIndex,
    required this.dayNumber,
    required this.dayDate,
    this.existingData,
  });

  @override
  State<DayDetailsPage> createState() => _DayDetailsPageState();
}

class _DayDetailsPageState extends State<DayDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  // متحكمات الحقول
  late TextEditingController _morningMortalityController;
  late TextEditingController _eveningMortalityController;
  late TextEditingController _weightController; // متوسط الوزن
  late TextEditingController _notesController; // ملاحظات
  late TextEditingController _feedController; // العلف (اختياري)
  late TextEditingController _tempController;
  late TextEditingController _humidityController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    // تهيئة المتحكمات بالقيم الموجودة (لو فيه)
    _morningMortalityController = TextEditingController(
      text: widget.existingData?.morningMortality?.toString() ?? '',
    );
    _eveningMortalityController = TextEditingController(
      text: widget.existingData?.eveningMortality?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.existingData?.averageWeight?.round().toString() ?? '',
    );
    _notesController = TextEditingController(
      text: widget.existingData?.notes ?? '',
    );
    _feedController = TextEditingController(
      text: widget.existingData?.feedIntake.toString() ?? '',
    );
    _tempController = TextEditingController(
      text: widget.existingData?.temp?.toString() ?? '',
    );
    _humidityController = TextEditingController(
      text: widget.existingData?.humidity?.toString() ?? '',
    );
  }

  @override
  @override
  void dispose() {
    _morningMortalityController.dispose();
    _eveningMortalityController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _feedController.dispose();
    _tempController.dispose();
    _humidityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'EEEE، d MMMM yyyy',
      'ar',
    ).format(widget.dayDate);

    return Scaffold(
      appBar: AppBar(
        title: Text('اليوم ${widget.dayNumber}'),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _shareDaySummary,
            icon: const Icon(LucideIcons.share2),
            tooltip: 'مشاركة ملخص اليوم',
          ),
          // زر حذف البيانات (لو موجودة)
          if (widget.existingData != null)
            IconButton(
              onPressed: _confirmDelete,
              icon: const Icon(LucideIcons.trash2),
              tooltip: 'حذف بيانات اليوم',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // بطاقة معلومات اليوم
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF39C12), Colors.orangeAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          LucideIcons.calendar,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'عنبر ${widget.shedIndex} • اليوم ${widget.dayNumber}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // تفاصيل النافق (صباحي/مسائي)
              const Text(
                'تفاصيل النافق',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      controller: _morningMortalityController,
                      label: 'صباحي ☀️',
                      hint: '0',
                      icon: LucideIcons.sunrise,
                      iconColor: Colors.amber,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInputField(
                      controller: _eveningMortalityController,
                      label: 'مسائي 🌙',
                      hint: '0',
                      icon: LucideIcons.sunset,
                      iconColor: Colors.indigo,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // الحرارة والرطوبة
              const Text(
                'الظروف البيئية',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              // الحرارة والرطوبة
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      controller: _tempController,
                      label: 'درجة الحرارة',
                      hint: '0',
                      icon: LucideIcons.thermometer,
                      iconColor: Colors.orange,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInputField(
                      controller: _humidityController,
                      label: 'رطوبة 💧',
                      hint: '%',
                      icon: LucideIcons.droplets,
                      iconColor: Colors.blueAccent,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // حقل متوسط الوزن
              _buildInputField(
                controller: _weightController,
                label: 'متوسط الوزن (جرام)',
                hint: 'أدخل متوسط وزن الطيور',
                icon: LucideIcons.scale,
                iconColor: Colors.blue,
                keyboardType: TextInputType.number,
                suffixText: 'جم',
              ),

              const SizedBox(height: 16),

              // حقل العلف
              _buildInputField(
                controller: _feedController,
                label: 'كمية العلف (كجم)',
                hint: 'أدخل كمية العلف المستهلكة',
                icon: LucideIcons.wheat,
                iconColor: Colors.brown,
                keyboardType: TextInputType.number,
                suffixText: 'كجم',
              ),

              const SizedBox(height: 16),

              // حقل الملاحظات
              _buildInputField(
                controller: _notesController,
                label: 'ملاحظات',
                hint: 'أضف أي ملاحظات عن هذا اليوم',
                icon: LucideIcons.fileText,
                iconColor: Colors.grey,
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              // زر الحفظ
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : _saveData,
                  icon: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons.save),
                  label: Text(isSaving ? 'جاري الحفظ...' : 'حفظ البيانات'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF39C12),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// بناء حقل إدخال موحد
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color iconColor,
    TextInputType keyboardType = TextInputType.text,
    String? suffixText,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffixText,
        prefixIcon: Icon(icon, color: iconColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  /// حفظ البيانات في قاعدة البيانات
  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      // إنشاء كائن الإحصائيات
      final morning = int.tryParse(_morningMortalityController.text) ?? 0;
      final evening = int.tryParse(_eveningMortalityController.text) ?? 0;
      final totalMortality = morning + evening;

      // إنشاء كائن الإحصائيات
      final stats = DailyHouseStats(
        id: widget.existingData?.id ?? Isar.autoIncrement,
        houseNumber: widget.shedIndex,
        date: widget.dayDate,
        mortality: totalMortality,
        morningMortality: morning > 0 ? morning : null,
        eveningMortality: evening > 0 ? evening : null,
        averageWeight: double.tryParse(_weightController.text),
        feedIntake: double.tryParse(_feedController.text) ?? 0.0,
        temp: double.tryParse(_tempController.text),
        humidity: double.tryParse(_humidityController.text),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        // الحفاظ على القيم الأخرى
        feedStarter: widget.existingData?.feedStarter,
        feedGrower: widget.existingData?.feedGrower,
        feedFinisher: widget.existingData?.feedFinisher,
        medications: widget.existingData?.medications,
        weightDetails: widget
            .existingData
            ?.weightDetails, // الحفاظ على تفاصيل الوزن عند التعديل
      );

      // حفظ في قاعدة البيانات باستخدام الدالة المحدثة التي تدعم الربط بالتاريخ
      await IsarService().saveDailyHouseStatsWithDate(
        stats,
        widget.cycleId,
        widget.dayDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ البيانات بنجاح'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true); // رجوع مع إشارة للتحديث
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  /// نسخ بيانات اليوم السابق
  Future<void> _copyPreviousDay() async {
    try {
      // جلب كل إحصائيات العنبر
      final allStats = await IsarService().getHouseStatsForCycle(
        widget.cycleId,
      );

      // البحث عن بيانات اليوم السابق
      // بما أن allStats لم يعد يحتوي على date مباشرة، نحتاج لطريقة أخرى
      // أو نعتمد على أن IsarService يرجع Stats مرتبة ومرتبطة بـ Days
      // ولكن للأسف Stats المرتبطة بـ Day لا تحتوي على التاريخ بداخلها مباشرة في الموديل الجديد بسهولة
      // الحل: الاعتماد على IsarService لجلب بيانات اليوم السابق مباشرة

      final previousDayDate = widget.dayDate.subtract(const Duration(days: 1));

      //
      // Better approach: Ask IsarService for stats of previous date specifically.
      // But IsarService doesn't have getStatsForDate(cycleId, date) yet explicitly exposed for stats list.
      // It has deleteDailyHouseStatsDate.

      // Workaround: We loop and check linkage.
      // But since we can't easily sync load links in loop in UI thread without blocking.

      // Let's assume IsarService.getHouseStatsForCycle returns stats.
      // We need to check the linked day's date.

      DailyHouseStats? prev;
      for (final s in allStats) {
        if (s.houseNumber == widget.shedIndex) {
          await s.cycleDay.load();
          final d = s.cycleDay.value;
          if (d != null &&
              d.date.year == previousDayDate.year &&
              d.date.month == previousDayDate.month &&
              d.date.day == previousDayDate.day) {
            prev = s;
            break;
          }
        }
      }

      if (prev == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا توجد بيانات لليوم السابق'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      // نسخ القيم للحقول
      setState(() {
        _morningMortalityController.text =
            prev!.morningMortality?.toString() ?? '';
        _eveningMortalityController.text =
            prev.eveningMortality?.toString() ?? '';

        if (prev.averageWeight != null) {
          _weightController.text = prev.averageWeight.toString();
        }
        _feedController.text = prev.feedIntake.toString();

        _tempController.text = prev.temp?.toString() ?? '';
        _humidityController.text = prev.humidity?.toString() ?? '';

        if (prev.notes != null) {
          _notesController.text = prev.notes!;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم نسخ بيانات اليوم السابق'),
            backgroundColor: Colors.blue,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// تأكيد حذف بيانات اليوم
  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف بيانات هذا اليوم؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm == true && widget.existingData?.id != null) {
      try {
        // حذف السجل
        await IsarService().deleteDailyHouseStatsDate(
          widget.cycleId,
          widget.dayDate,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حذف البيانات'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ أثناء الحذف: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _shareDaySummary() async {
    final dateStr = DateFormat('EEEE d MMMM yyyy', 'ar').format(widget.dayDate);
    final buffer = StringBuffer();
    buffer.writeln('📋 *تقرير اليوم ${widget.dayNumber}*');
    buffer.writeln('📅 التاريخ: $dateStr');
    buffer.writeln('━━━━━━━━━━━━━━━');

    // تجميع البيانات من المتحكمات (Controllers)
    final morningM = _morningMortalityController.text;
    final eveningM = _eveningMortalityController.text;
    final weight = _weightController.text;
    final feed = _feedController.text;
    final temp = _tempController.text;
    final humidity = _humidityController.text;
    final notes = _notesController.text;

    int totalM = (int.tryParse(morningM) ?? 0) + (int.tryParse(eveningM) ?? 0);

    if (totalM > 0) {
      buffer.writeln('🐔 النافق الكلي: $totalM');
      if (morningM.isNotEmpty || eveningM.isNotEmpty) {
        buffer.writeln(
          '   (ص: ${morningM.isEmpty ? "0" : morningM} | م: ${eveningM.isEmpty ? "0" : eveningM})',
        );
      }
    }
    if (weight.isNotEmpty && weight != '0') {
      buffer.writeln('⚖️ متوسط الوزن: $weight جم');

      try {
        final cycle = await IsarService().getCycleById(widget.cycleId);
        if (cycle != null && cycle.initialBirdsPerHouse != null) {
          final List<dynamic> initialCounts = jsonDecode(
            cycle.initialBirdsPerHouse!,
          );
          if (widget.shedIndex <= initialCounts.length) {
            final initial = initialCounts[widget.shedIndex - 1] as int;
            final remaining = initial - totalM;
            if (remaining > 0) {
              final totalWeightKg =
                  (remaining * (double.tryParse(weight) ?? 0)) / 1000.0;
              buffer.writeln(
                '⚖️ إجمالي الوزن: ${totalWeightKg.toStringAsFixed(1)} كجم',
              );
            }
          }
        }
      } catch (_) {}
    }
    if (feed.isNotEmpty && feed != '0') {
      buffer.writeln('🌾 العلف: $feed كجم');
    }
    if (temp.isNotEmpty) {
      buffer.writeln('🌡️ الحرارة: $temp°');
    }
    if (humidity.isNotEmpty) {
      buffer.writeln('💧 الرطوبة: $humidity%');
    }
    if (notes.isNotEmpty) {
      buffer.writeln('📝 ملاحظات:');
      buffer.writeln('   $notes');
    }

    buffer.writeln('━━━━━━━━━━━━━━━');
    buffer.writeln('تطبيق داجني Imsn');

    try {
      await Share.share(buffer.toString(), subject: 'ملخص اليوم - $dateStr');
    } catch (e) {
      debugPrint('Error sharing: $e');
    }
  }
}
