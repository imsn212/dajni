import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'feature_card.dart';

// استيراد صفحات التشريح والكنترولرز
import 'package:provider/provider.dart';
import 'package:dajn/pages/poultry_anatomy/poultry_anatomy_page.dart';
import 'package:dajn/pages/poultry_anatomy/controllers/poultry_anatomy_controller.dart';
import 'package:dajn/pages/poultry_anatomy/controllers/disease_controller.dart';
import 'package:dajn/pages/poultry_anatomy/controllers/image_controller.dart';

// استيراد باقي الصفحات
import 'package:dajn/pages/poultry_management/care_program_page.dart';
import 'package:dajn/pages/rates/rates_page.dart';
import 'package:dajn/pages/cycleshome/cycles/saved_cycles_page.dart';

class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key});

  // دالة للتنقل مع إضافة Providers لصفحة التشريح فقط
  void _navigateFromBottom(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) {
          if (page is PoultryAnatomyPage) {
            return MultiProvider(
              providers: [
                ChangeNotifierProvider(
                  create: (_) => PoultryAnatomyController(),
                ),
                ChangeNotifierProvider(create: (_) => DiseaseController()),
                ChangeNotifierProvider(create: (_) => ImageController()),
              ],
              child: page,
            );
          }
          return page;
        },
        transitionsBuilder: (_, animation, _, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          final tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.star, color: Color(0xFFF39C12), size: 20),
              SizedBox(width: 8),
              Text(
                'الأدوات الأساسية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'ابدأ بإدارة مزرعتك بذكاء من خلال هذه الأدوات العملية والمبسطة.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF7F8C8D),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.2,
            children: [
              FeatureCard(
                title: 'برامج الأمراض',
                icon: LucideIcons.stethoscope,
                color: const Color(0xFF2ECC71),
                onTap: () =>
                    _navigateFromBottom(context, const PoultryAnatomyPage()),
              ),
              FeatureCard(
                title: 'المعادلات',
                icon: LucideIcons.flaskConical,
                color: const Color(0xFF3498DB),
                onTap: () => _navigateFromBottom(context, const RatesPage()),
              ),
              FeatureCard(
                title: 'برامج الرعاية',
                icon: LucideIcons.heart,
                color: const Color(0xFFE91E63),
                onTap: () =>
                    _navigateFromBottom(context, const CareProgramPage()),
              ),
              FeatureCard(
                title: 'الدورات',
                icon: LucideIcons.refreshCcw,
                color: const Color(0xFFF39C12),
                onTap: () =>
                    _navigateFromBottom(context, const SavedCyclesPage()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
