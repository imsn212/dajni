// ═══════════════════════════════════════════════════════════════════════
// ملف النماذج (Models)
// هذا الملف يحتوي على الهياكل الأساسية التي نستخدمها لتعريف أي مشكلة تهوية.
// يحتوي على درجات الخطورة (IssueSeverity)، فئات المشاكل (IssueCategory)، 
// والفئة الأساسية للحل (VentilationSolution).
// تم وضع التعليقات بالعربية لتسهيل فهم كل جزء.
// ═══════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

/// شدة المشكلة (تحدد مدى خطورة المشكلة وسرعة التدخل المطلوبة)
enum IssueSeverity {
  /// تحذير بسيط — لا يحتاج تدخل فوري ولكن يتطلب المراقبة
  low,
  /// متوسط — يحتاج مراقبة وتعديل في إعدادات التهوية
  medium,
  /// خطير — يحتاج تدخل فوري لمنع تدهور حالة القطيع
  high,
  /// حرج — يهدد حياة القطيع (مثل انقطاع الكهرباء أو الاحتباس الحراري الشديد)
  critical,
}

/// فئة المشكلة (لتصنيف المشكلة ضمن قسم معين لتسهيل البحث والتحليل)
enum IssueCategory {
  heatStress,        // إجهاد حراري
  coldStress,        // إجهاد برد
  humidity,          // مشاكل رطوبة
  ammonia,           // تراكم أمونيا
  ventilationFailure,// عطل في نظام التهوية
  airDistribution,   // سوء توزيع الهواء
  broodingZone,      // مشاكل التحضين
}

/// الهيكل الأساسي لحل المشكلة (كل مشكلة ستمتلك كائن من هذه الفئة)
class VentilationSolution {
  final IssueCategory category;    // الفئة التي تنتمي لها المشكلة
  final String title;              // عنوان المشكلة باللغة الإنجليزية
  final String titleAr;            // عنوان المشكلة باللغة العربية
  final String icon;               // أيقونة تعبيرية للمشكلة
  final Color color;               // اللون المعبر عن المشكلة
  final IssueSeverity severity;    // درجة الخطورة
  final String description;        // وصف تفصيلي للمشكلة
  final List<String> causes;       // الأسباب المحتملة
  final List<String> immediateActions; // الإجراءات الفورية لحل الأزمة
  final List<String> longTermFixes;    // الحلول طويلة المدى (الوقائية)
  final String? breedNote;         // ملاحظات خاصة بسلالات معينة (اختياري)

  const VentilationSolution({
    required this.category,
    required this.title,
    required this.titleAr,
    required this.icon,
    required this.color,
    required this.severity,
    required this.description,
    required this.causes,
    required this.immediateActions,
    required this.longTermFixes,
    this.breedNote,
  });

  /// إرجاع اللون المناسب بناءً على درجة الخطورة
  Color get severityColor => switch (severity) {
    IssueSeverity.low      => Colors.green,
    IssueSeverity.medium   => Colors.orange,
    IssueSeverity.high     => Colors.deepOrange,
    IssueSeverity.critical => Colors.red,
  };

  /// إرجاع نص عربي يعبر عن الشدة لسهولة العرض في الواجهات
  String get severityLabel => switch (severity) {
    IssueSeverity.low      => 'بسيط',
    IssueSeverity.medium   => 'متوسط',
    IssueSeverity.high     => 'خطير',
    IssueSeverity.critical => 'حرج ⚠️',
  };
}
