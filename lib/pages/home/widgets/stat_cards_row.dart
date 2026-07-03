// ============================================================
// صف بطاقات البورصة - Stat Cards Row
// ============================================================
// يعرض 3 بطاقات في الصفحة الرئيسية بدون أرقام:
// 1. بورصة اللحم - للانتقال لصفحة أسعار اللحم
// 2. بورصة الكتاكيت - للانتقال لصفحة أسعار الكتاكيت
// 3. بورصة العلف - للانتقال لصفحة أسعار العلف
// ============================================================

import 'package:flutter/material.dart';
import 'stat_card.dart';

// استيراد صفحات البورصة الثلاثة
import 'package:dajn/pages/borsa/borsa_lahm/ui/meat_borsa_page.dart';
import 'package:dajn/pages/borsa/borsa_katakeet/ui/chicks_borsa_page.dart';
import 'package:dajn/pages/borsa/borsa_alaf/ui/feed_borsa_page.dart';

/// صف بطاقات البورصة الرئيسية
/// يعرض 3 بطاقات متساوية الحجم للبورصات المختلفة (بدون أرقام)
class StatCardsRow extends StatelessWidget {
  /// هذه القيم لم تعد تُستخدم للعرض لكن تبقى للتوافقية
  final double netProfit;
  final double totalOutputs;
  final double totalExpenses;

  const StatCardsRow({
    super.key,
    required this.netProfit,
    required this.totalOutputs,
    required this.totalExpenses,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // ============================================================
          // البطاقة الأولى: بورصة اللحم
          // ============================================================
          Expanded(
            child: StatCard(
              title: 'بورصة اللحم',
              color: const Color(0xFFE74C3C),
              icon: Icons.local_dining,
              // عند الضغط: الانتقال لصفحة بورصة اللحم
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MeatBorsaPage()),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // ============================================================
          // البطاقة الثانية: بورصة الكتاكيت
          // ============================================================
          Expanded(
            child: StatCard(
              title: 'بورصة الكتاكيت',
              color: const Color(0xFF2C3E50),
              icon: Icons.egg_alt,
              // عند الضغط: الانتقال لصفحة بورصة الكتاكيت
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChicksBorsaPage()),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // ============================================================
          // البطاقة الثالثة: بورصة العلف
          // ============================================================
          Expanded(
            child: StatCard(
              title: 'بورصة العلف',
              color: const Color(0xFFF39C12),
              icon: Icons.grass,
              // عند الضغط: الانتقال لصفحة بورصة العلف
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeedBorsaPage()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
