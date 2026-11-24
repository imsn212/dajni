import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// استيراد صفحات البرامج الفرعية
import 'breeding_program/breed_selection_page.dart';
import 'feeding_program/views/feeding_program_page.dart';
import 'disinfection_program/views/disinfection_program_page.dart';
import 'ventilation_program/views/ventilation_program_page.dart';
import '../ads/inline_ads_banner.dart';

/// صفحة برنامج الرعاية الرئيسية
/// تعرض 4 بطاقات: برنامج التربية، برنامج التغذية، برنامج التطهير، برنامج التهوية
class CareProgramPage extends StatelessWidget {
  const CareProgramPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'برامج الرعاية ',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),

                    // ── شبكة 2×2 للبرامج الأربعة ──
                    // الصف الأول: التربية + التغذية
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatStyleCard(
                            context: context,
                            title: 'برنامج',
                            value: 'التربية',
                            icon: LucideIcons.baby,
                            color: const Color(0xFFFF6B6B),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const BreedSelectionPage()),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatStyleCard(
                            context: context,
                            title: 'برنامج',
                            value: 'التغذية',
                            icon: LucideIcons.chefHat,
                            color: const Color(0xFF4ECDC4),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const FeedingProgramPage()),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // الصف الثاني: التطهير + التهوية
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatStyleCard(
                            context: context,
                            title: 'برنامج',
                            value: 'التطهير',
                            icon: LucideIcons.shieldCheck,
                            color: const Color(0xFFC62828),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DisinfectionProgramPage()),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatStyleCard(
                            context: context,
                            title: 'برنامج',
                            value: 'التهوية',
                            icon: LucideIcons.wind,
                            color: const Color(0xFF00838F),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const VentilationProgramPage()),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // بانر الإعلانات
                    const InlineAdsBanner(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// بناء بطاقة بنفس تصميم بطاقات الصفحة الرئيسية
  Widget _buildStatStyleCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
