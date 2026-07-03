// period_temp_input_page.dart
// ═══════════════════════════════════════════════════════════════════════
// صفحة إدخال حرارة فترة 5 أيام
// تُفتح عندما يحتاج المستخدم إدخال حرارة الفترة التالية
// ═══════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../controllers/ventilation_controller.dart';

/// صفحة إدخال حرارة فترة 5 أيام
class PeriodTempInputPage extends StatefulWidget {
  final VentilationController controller;
  final int periodNumber;

  const PeriodTempInputPage({
    super.key,
    required this.controller,
    required this.periodNumber,
  });

  @override
  State<PeriodTempInputPage> createState() => _PeriodTempInputPageState();
}

class _PeriodTempInputPageState extends State<PeriodTempInputPage> {
  final _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _tempControllers =
      List.generate(5, (_) => TextEditingController());
  bool _isSubmitting = false;

  int get _startDay => (widget.periodNumber - 1) * 5 + 1;

  @override
  void dispose() {
    for (final c in _tempControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final temps = _tempControllers
          .map((c) => double.tryParse(c.text) ?? 30)
          .toList();

      // V3: حفظ كل يوم بشكل منفرد
      for (int i = 0; i < temps.length; i++) {
        final day = _startDay + i;
        await widget.controller.saveDayData(
          day: day,
          maxTemp: temps[i],
          minTemp: temps[i] - 8, // تقدير افتراضي للصغرى
          humidity: 55,
        );
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('الفترة ${widget.periodNumber} — أيام $_startDay إلى ${_startDay + 4}'),
        centerTitle: true,
        backgroundColor: const Color(0xFF00838F),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // ── البطاقة التوضيحية ──
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.thermostat_rounded, color: Colors.white, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'أدخل الحرارة الخارجية العظمى',
                          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'من يوم $_startDay إلى يوم ${_startDay + 4} في الدورة',
                          style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── حقول الإدخال ──
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 5,
                itemBuilder: (context, i) {
                  final day = _startDay + i;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6, offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // رقم اليوم
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00838F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00838F),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // النص
                        Expanded(
                          child: Text(
                            'يوم $day',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                        // حقل الإدخال
                        SizedBox(
                          width: 100,
                          child: TextFormField(
                            controller: _tempControllers[i],
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              hintText: '°C',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade200),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade200),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF00838F), width: 2),
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return '!';
                              final n = double.tryParse(v);
                              if (n == null) return '!';
                              if (n < -10 || n > 60) return '!';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── زر الحفظ ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.save_rounded),
                  label: const Text('حفظ الحرارة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
