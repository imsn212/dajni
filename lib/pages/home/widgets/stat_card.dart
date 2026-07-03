// ============================================================
// مكون بطاقة البورصة - Stat Card Widget
// ============================================================
// بطاقة قابلة للضغط تعرض عنوان مع أيقونة فقط (بدون أرقام)
// تُستخدم في الصفحة الرئيسية لعرض بطاقات البورصة
// ============================================================

import 'package:flutter/material.dart';

/// بطاقة بورصة قابلة للضغط
/// تعرض عنوان مع أيقونة ولون مخصص
class StatCard extends StatelessWidget {
  /// عنوان البطاقة (مثل: بورصة اللحم)
  final String title;

  /// لون البطاقة الأساسي
  final Color color;

  /// أيقونة البطاقة
  final IconData icon;

  /// دالة يتم استدعاؤها عند الضغط على البطاقة (اختيارية)
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // استخدام GestureDetector لجعل البطاقة قابلة للضغط
    return GestureDetector(
      // عند الضغط: تنفيذ الدالة المرفقة
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // أيقونة البطاقة في دائرة شفافة
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 12),
            // عنوان البطاقة فقط (بدون أرقام)
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
