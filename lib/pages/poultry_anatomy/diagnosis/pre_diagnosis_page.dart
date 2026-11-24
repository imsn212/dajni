import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'controllers/diagnosis_controller.dart';
import 'symptom_selection_page.dart';

class PreDiagnosisPage extends StatefulWidget {
  const PreDiagnosisPage({super.key});

  @override
  State<PreDiagnosisPage> createState() => _PreDiagnosisPageState();
}

class _PreDiagnosisPageState extends State<PreDiagnosisPage> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    final controller = context.read<DiagnosisController>();
    final visibleQuestions = _visibleQuestions(controller);
    if (_currentPageIndex < visibleQuestions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // الانتهاء من الأسئلة والانتقال لصفحة الأعراض
      controller.prepareSymptomSelectionFromPreQuestions();
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              ChangeNotifierProvider.value(
                value: controller,
                child: const SymptomSelectionPage(),
              ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'التشخيص الذكي',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF1E293B),
        actions: [
          TextButton(
            onPressed: () {
              // تخطي الأسئلة
              final controller = context.read<DiagnosisController>();
              controller.prepareSymptomSelectionFromPreQuestions();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: controller,
                    child: const SymptomSelectionPage(),
                  ),
                ),
              );
            },
            child: const Text(
              'تخطي',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Consumer<DiagnosisController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final visibleQuestions = _visibleQuestions(controller);

          if (visibleQuestions.isEmpty) {
            return const Center(child: Text('لا توجد أسئلة أولية.'));
          }

          return Column(
            children: [
              // Progress Indicator
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: List.generate(
                    visibleQuestions.length,
                    (index) => Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        height: 6,
                        decoration: BoxDecoration(
                          color: index <= _currentPageIndex
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics:
                      const NeverScrollableScrollPhysics(), // منع السحب اليدوي
                  onPageChanged: (index) {
                    if (_currentPageIndex != index) {
                      setState(() {
                        _currentPageIndex = index;
                      });
                    }
                  },
                  itemCount: visibleQuestions.length,
                  itemBuilder: (context, index) {
                    final question = visibleQuestions[index];
                    return _buildQuestionPage(context, question, controller);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuestionPage(
    BuildContext context,
    dynamic question,
    DiagnosisController controller,
  ) {
    final theme = Theme.of(context);
    final isMultiChoice = question.type == 'multi_choice';

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getIconForQuestion(question.id),
                  size: 32,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'هذا يساعدنا في تقديم تشخيص أدق لحالة القطيع.',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Expanded(
            child: AnimationLimiter(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  final option = question.options[index];
                  final isSelected = isMultiChoice
                      ? question.selectedOptionIds.contains(option.id)
                      : question.selectedOptionId == option.id;

                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: InkWell(
                            onTap: () {
                              if (isMultiChoice) {
                                controller.togglePreQuestionOption(
                                  question.id,
                                  option.id,
                                );
                              } else {
                                controller.answerPreQuestion(
                                  question.id,
                                  option.id,
                                );
                                // الانتقال التلقائي للاختيار الفردي فقط
                                Future.delayed(
                                  const Duration(milliseconds: 400),
                                  () {
                                    if (mounted) _nextPage();
                                  },
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 18,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primaryContainer
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : Colors.grey.shade200,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: [
                                  if (!isSelected)
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          option.label,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? theme
                                                      .colorScheme
                                                      .onPrimaryContainer
                                                : const Color(0xFF334155),
                                          ),
                                        ),
                                        if (option.hint != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            option.hint,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: isSelected
                                                  ? theme
                                                        .colorScheme
                                                        .onPrimaryContainer
                                                        .withOpacity(0.8)
                                                  : Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      LucideIcons.checkCircle2,
                                      color: theme.colorScheme.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Next Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (isMultiChoice ? question.selectedOptionIds.isNotEmpty : question.selectedOptionId != null) ? _nextPage : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                elevation: (isMultiChoice ? question.selectedOptionIds.isNotEmpty : question.selectedOptionId != null) ? 4 : 0,
              ),
              child: const Text(
                'متابعة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<dynamic> _visibleQuestions(DiagnosisController controller) {
    final questions = controller.preQuestions
        .where(
          (question) =>
              question.id != 'flock_age' &&
              question.id != 'mortality_level' &&
              question.id != 'onset_speed',
        )
        .toList();
    const order = {
      'vaccination_status': 1,
      'main_problem': 2,
      'environment_trigger': 3,
    };
    questions.sort(
      (a, b) => (order[a.id] ?? 99).compareTo(order[b.id] ?? 99),
    );
    return questions;
  }

  IconData _getIconForQuestion(String id) {
    switch (id) {
      case 'flock_age':
        return LucideIcons.calendar;
      case 'mortality_rate':
        return LucideIcons.alertTriangle;
      case 'onset_speed':
        return LucideIcons.activity;
      case 'vaccination_status':
        return LucideIcons.syringe;
      default:
        return LucideIcons.helpCircle;
    }
  }
}
