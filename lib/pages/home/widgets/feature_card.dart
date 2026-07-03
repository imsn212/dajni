import 'package:flutter/material.dart';

class FeatureCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard>
    with SingleTickerProviderStateMixin {
  // 🆕 متغير للتحكم في مقياس الأنيميشن عند الضغط
  double _scale = 1.0;

  void _onTapDown(_) {
    // 🆕 عند لمس الكارت يتم تصغيره قليلاً
    setState(() => _scale = 0.95);
  }

  void _onTapUp(_) {
    // 🆕 عند رفع الإصبع يعود الكارت لحجمه الطبيعي وينفذ onTap
    setState(() => _scale = 1.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown, // 🆕 بدء الأنيميشن
      onTapUp: _onTapUp,     // 🆕 إنهاء الأنيميشن وتشغيل الدالة
      onTapCancel: () => setState(() => _scale = 1.0), // 🆕 لو ألغي الضغط
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100), // 🆕 سرعة الحركة
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: widget.color.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: widget.color, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
