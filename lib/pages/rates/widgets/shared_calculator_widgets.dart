// shared_calculator_widgets.dart
// Widgets مشتركة لجميع صفحات الحاسبات — تصميم نظيف احترافي

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ──────────────────────────────────────────
// ألوان موحدة
// ──────────────────────────────────────────
class AppCalcColors {
  static const background  = Color(0xFFF5F6FA);
  static const cardBg      = Color(0xFFFFFFFF);
  static const primary     = Color(0xFF2E7D32); // أخضر داكن
  static const primaryLight= Color(0xFF4CAF50);
  static const excellent   = Color(0xFF1B5E20);
  static const good        = Color(0xFF388E3C);
  static const acceptable  = Color(0xFFF57F17);
  static const poor        = Color(0xFFC62828);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecond  = Color(0xFF6B7280);
  static const divider     = Color(0xFFE5E7EB);
}

// ──────────────────────────────────────────
// حقل إدخال موحد
// ──────────────────────────────────────────
class CalcInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? unit;
  final String? hint;
  final IconData? icon;
  final bool isInteger;
  final String? Function(String?)? validator;

  const CalcInputField({
    super.key,
    required this.controller,
    required this.label,
    this.unit,
    this.hint,
    this.icon,
    this.isInteger = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !isInteger),
        inputFormatters: isInteger
            ? [FilteringTextInputFormatter.digitsOnly]
            : [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon != null
              ? Icon(icon, color: AppCalcColors.primary, size: 20)
              : null,
          suffixText: unit,
          suffixStyle: const TextStyle(
            color: AppCalcColors.textSecond,
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: AppCalcColors.cardBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppCalcColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppCalcColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppCalcColors.primary, width: 1.5),
          ),
          labelStyle: const TextStyle(color: AppCalcColors.textSecond),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────
// بطاقة عرض المعادلة
// ──────────────────────────────────────────
class FormulaCard extends StatelessWidget {
  final String formula;
  final String? explanation;
  final Color accentColor;

  const FormulaCard({
    super.key,
    required this.formula,
    this.explanation,
    this.accentColor = AppCalcColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.functions_rounded, size: 18, color: accentColor),
              const SizedBox(width: 8),
              Text(
                'المعادلة',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formula,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: accentColor,
              height: 1.5,
            ),
          ),
          if (explanation != null) ...[
            const SizedBox(height: 8),
            Text(
              explanation!,
              style: const TextStyle(
                fontSize: 12,
                color: AppCalcColors.textSecond,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// بطاقة عرض النتيجة
// ──────────────────────────────────────────
class ResultCard extends StatelessWidget {
  final String value;
  final String unit;
  final String? rating;
  final String? note;
  final Color accentColor;

  const ResultCard({
    super.key,
    required this.value,
    required this.unit,
    this.rating,
    this.note,
    this.accentColor = AppCalcColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentColor.withOpacity(0.08), accentColor.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Text('النتيجة', style: TextStyle(color: accentColor, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                TextSpan(
                  text: '  $unit',
                  style: TextStyle(
                    fontSize: 16,
                    color: accentColor.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (rating != null) ...[
            const SizedBox(height: 12),
            RatingBadge(rating: rating!),
          ],
          if (note != null) ...[
            const SizedBox(height: 10),
            Text(
              note!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppCalcColors.textSecond),
            ),
          ],
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// شارة التقييم
// ──────────────────────────────────────────
class RatingBadge extends StatelessWidget {
  final String rating;

  const RatingBadge({super.key, required this.rating});

  Color _getColor() {
    if (rating.contains('ممتاز'))  return AppCalcColors.excellent;
    if (rating.contains('جيد'))    return AppCalcColors.good;
    if (rating.contains('مقبول') || rating.contains('⚠️')) return AppCalcColors.acceptable;
    return AppCalcColors.poor;
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        rating,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────
// زر الحساب
// ──────────────────────────────────────────
class CalcButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color color;
  final String label;

  const CalcButton({
    super.key,
    required this.onPressed,
    this.color = AppCalcColors.primary,
    this.label = 'احسب النتيجة',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.calculate_rounded, size: 22),
        label: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 2,
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────
// Scaffold موحد لصفحات الحاسبة
// ──────────────────────────────────────────
class CalcScaffold extends StatelessWidget {
  final String title;
  final Color accentColor;
  final List<Widget> children;
  final GlobalKey<FormState>? formKey;

  const CalcScaffold({
    super.key,
    required this.title,
    required this.children,
    this.accentColor = AppCalcColors.primary,
    this.formKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCalcColors.background,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: AppCalcColors.cardBg,
        foregroundColor: AppCalcColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppCalcColors.divider),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: children,
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────
// بطاقة معلومات / ملاحظة
// ──────────────────────────────────────────
class InfoCard extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;

  const InfoCard({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color = AppCalcColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: AppCalcColors.textSecond, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// عنوان قسم داخلي
// ──────────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String title;
  final Color color;

  const SectionTitle({super.key, required this.title, this.color = AppCalcColors.primary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Row(
        children: [
          Container(width: 4, height: 18, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// صف نتيجة (للتقرير الشامل)
// ──────────────────────────────────────────
class ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final String? rating;
  final IconData icon;
  final Color color;

  const ResultRow({
    super.key,
    required this.label,
    required this.value,
    this.rating,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppCalcColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppCalcColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: AppCalcColors.textSecond)),
                const SizedBox(height: 2),
                if (rating != null)
                  Text(rating!, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
