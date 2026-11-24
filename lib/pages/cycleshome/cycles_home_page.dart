// lib/pages/cycles/cycles_page.dart

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// استيراد الصفحات والمكونات
import 'package:dajn/pages/cycleshome/feasibility/feasibility_page.dart';
import 'package:dajn/pages/cycleshome/inventory/inventory_page.dart';
import 'package:dajn/pages/home/widgets/feature_card.dart';
import 'package:dajn/pages/cycleshome/cycles/saved_cycles_page.dart';
import 'package:dajn/pages/cycleshome/leave_management/ui/leave_home_page.dart';
import 'package:dajn/pages/cycleshome/leave_management/logic/leave_provider.dart';
import 'package:dajn/pages/ads/inline_ads_banner.dart';
import 'package:provider/provider.dart';

class CyclesHomePage extends StatelessWidget {
  const CyclesHomePage({super.key});

  // ✅ دالة الحركة من تحت لفوق (نفس اللي في feature_grid)
  void _navigateFromBottom(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) {
          const begin = Offset(0.0, 1.0); // من تحت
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

  // دالة فاضية للصفحات اللي لسه ما اتعملتش
  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature قريباً...'),
        backgroundColor: const Color(0xFFF39C12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showQuickTipsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF2C3E50)),
            SizedBox(width: 8),
            Text('دليل الاستخدام'),
          ],
        ),
        content: const Text(
          'يمكنك من خلال هذه الصفحة:\n\n'
          '• إدارة المخزون: متابعة الأعلاف والأدوية واستهلاكها.\n'
          '• دراسة جدوى: حساب التكاليف والأرباح المتوقعة للدورة.\n'
          '• إدارة الإجازات: متابعة حضور وإجازات العمال.\n'
          '• الدورات المحفوظة: الرجوع لبيانات الدورات السابقة.',
          style: TextStyle(fontSize: 14, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الدورات'),
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
        centerTitle: true, // توسيط العنوان
        automaticallyImplyLeading: false, // إزالة السهم
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showQuickTipsDialog(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Header with Curve
          Container(
            height: 160,
            decoration: const BoxDecoration(
              color: Color(0xFF2C3E50),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    LucideIcons.layoutDashboard,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'لوحة تحكم المزرعة',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'الإدارة الشاملة للمشروع',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Main Content Area
          SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.only(
                top: 200, // Increased to move cards down as requested
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Operations Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.1,
                    children: [
                      // 1. Inventory
                      FeatureCard(
                        title: 'المخزن',
                        icon: LucideIcons.warehouse,
                        color: const Color(0xFFE91E63),
                        onTap: () =>
                            _navigateFromBottom(context, InventoryPage()),
                      ),

                      // 2. Feasibility
                      FeatureCard(
                        title: 'دراسة جدوى',
                        icon: LucideIcons.calendarDays,
                        color: const Color(0xFF2ECC71),
                        onTap: () => _navigateFromBottom(
                          context,
                          const FeasibilityPage(),
                        ),
                      ),

                      // 3. Leave Management
                      FeatureCard(
                        title: 'إدارة الإجازات',
                        icon: LucideIcons.palmtree,
                        color: const Color(0xFF9B59B6),
                        onTap: () => _navigateFromBottom(
                          context,
                          ChangeNotifierProvider(
                            create: (_) => LeaveProvider(),
                            child: const LeaveHomePage(),
                          ),
                        ),
                      ),

                      // 4. Saved Cycles
                      FeatureCard(
                        title: 'سجل الدورات',
                        icon: LucideIcons.bookmark,
                        color: const Color(0xFFF39C12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SavedCyclesPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // بانر الإعلانات
                  const InlineAdsBanner(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
