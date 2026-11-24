import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'controllers/diagnosis_controller.dart';

class ConfirmationPage extends StatefulWidget {
  final String diseaseId;

  const ConfirmationPage({super.key, required this.diseaseId});

  @override
  State<ConfirmationPage> createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage> {
  final Map<String, bool?> _answers = {};
  
  @override
  void initState() {
    super.initState();
    // تهيئة الإجابات بـ null (لم يتم الإجابة)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<DiagnosisController>();
      final confirmation = controller.getConfirmationForDisease(widget.diseaseId);
      if (confirmation != null) {
        for (var check in confirmation.checks) {
          _answers[check.id] = null;
        }
        setState(() {});
      }
    });
  }

  void _submit() {
    // إرسال الإجابات المؤكدة فقط
    final confirmedAnswers = <String, bool>{};
    _answers.forEach((key, value) {
      if (value != null) {
        confirmedAnswers[key] = value;
      }
    });

    final controller = context.read<DiagnosisController>();
    controller.confirmDiagnosis(widget.diseaseId, confirmedAnswers);
    
    Navigator.pop(context); // العودة لصفحة النتائج بعد التحديث
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('تأكيد التشخيص', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF1E293B),
      ),
      body: Consumer<DiagnosisController>(
        builder: (context, controller, child) {
          final confirmation = controller.getConfirmationForDisease(widget.diseaseId);
          
          if (confirmation == null) {
            return const Center(child: Text('لا توجد فحوصات تأكيدية لهذا المرض.'));
          }

          return Column(
            children: [
              // Intro
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                child: Column(
                  children: [
                    Icon(LucideIcons.microscope, size: 48, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      confirmation.introText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              // Questions
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: confirmation.checks.length,
                  itemBuilder: (context, index) {
                    final check = confirmation.checks[index];
                    final currentAnswer = _answers[check.id];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  check.importance,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            check.question,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildChoiceButton(
                                  label: 'نعم',
                                  icon: LucideIcons.check,
                                  color: Colors.green,
                                  isSelected: currentAnswer == true,
                                  onTap: () => setState(() => _answers[check.id] = true),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildChoiceButton(
                                  label: 'لا',
                                  icon: LucideIcons.x,
                                  color: Colors.red,
                                  isSelected: currentAnswer == false,
                                  onTap: () => setState(() => _answers[check.id] = false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Submit Button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    )
                  ],
                ),
                child: SafeArea(
                  child: ElevatedButton(
                    onPressed: _answers.values.any((v) => v != null) ? _submit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'تحديث نتيجة التشخيص',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildChoiceButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey.shade500, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? color : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
