// ═══════════════════════════════════════════════════════════════════════
// المجمع الرئيسي لحلول التهوية (Ventilation Solutions DB)
// يجمع هذا الملف كل المشاكل المعرفة في مجلد المشاكل لتسهيل استدعائها في الواجهات.
// يوفر أيضاً دوال جاهزة لاقتراح الحلول بناءً على القراءات والتحليلات.
// ═══════════════════════════════════════════════════════════════════════

import 'models.dart';
import 'problems/heat_stress.dart';
import 'problems/cold_stress.dart';
import 'problems/humidity.dart';
import 'problems/ammonia.dart';
import 'problems/ventilation_failure.dart';
import 'problems/air_distribution.dart';
import 'problems/brooding_zone.dart';

export 'models.dart';

class VentilationSolutions {
  VentilationSolutions._();

  /// قائمة بكل الحلول والمشاكل الموجودة في النظام للوصول إليها برمجياً
  static const List<VentilationSolution> all = [
    heatStressSolution,
    coldStressSolution,
    humiditySolution,
    ammoniaSolution,
    ventilationFailureSolution,
    airDistributionSolution,
    broodingZoneSolution,
  ];

  /// استرجاع الحلول المخصصة لفئة مشكلة معينة
  static List<VentilationSolution> byCategory(IssueCategory cat) =>
      all.where((s) => s.category == cat).toList();

  /// استرجاع الحلول بناءً على درجة الخطورة فقط (مثلاً للبحث عن الحالات الحرجة)
  static List<VentilationSolution> bySeverity(IssueSeverity sev) =>
      all.where((s) => s.severity == sev).toList();

  /// قاموس مسميات الفئات مع الأيقونات لاستخدامها كعناوين في واجهة المستخدم
  static const Map<IssueCategory, String> categoryLabels = {
    IssueCategory.heatStress:          '🔥 إجهاد حراري',
    IssueCategory.coldStress:          '🥶 إجهاد برد',
    IssueCategory.humidity:            '💧 مشاكل الرطوبة',
    IssueCategory.ammonia:             '⚗️ تراكم الأمونيا',
    IssueCategory.ventilationFailure:  '🚨 عطل في التهوية',
    IssueCategory.airDistribution:     '🌀 سوء توزيع الهواء',
    IssueCategory.broodingZone:        '🐣 مشاكل التحضين',
  };

  /// نظام ذكي لاقتراح الحلول آلياً بناءً على تحليل معطيات العنبر الحالية
  /// هذه الدالة تستخدم بيانات الحساسات وعمر القطيع لتقديم تشخيص مبدئي
  static List<VentilationSolution> suggestFromAnalysis({
    required double idealTemp,       // درجة الحرارة المثالية لعمر الطائر
    double? insideTemp,              // درجة الحرارة المقاسة داخل العنبر
    double? outsideTemp,             // درجة الحرارة الخارجية كسياق فقط
    required double humidity,        // نسبة الرطوبة داخل العنبر
    required double stockingDensity, // الكثافة العددية (كجم/م²)
    required int dayNumber,          // عمر القطيع بالأيام
    required bool hasSensorErrors,   // هل توجد تفاوتات أو قراءات شاذة في حساسات الحرارة
  }) {
    final suggestions = <VentilationSolution>[];
    final measuredInsideTemp = insideTemp;

    // إجهاد حراري: إذا كانت الحرارة المقروءة أعلى من المثالي بـ 3 درجات فأكثر
    if (measuredInsideTemp != null && measuredInsideTemp > idealTemp + 3) {
      suggestions.addAll(byCategory(IssueCategory.heatStress));
    }

    // إجهاد برد: إذا كانت الحرارة المقروءة أقل من المثالي بـ 5 درجات فأكثر
    if (measuredInsideTemp != null && measuredInsideTemp < idealTemp - 5) {
      suggestions.addAll(byCategory(IssueCategory.coldStress));
    }

    // رطوبة: إذا زادت الرطوبة عن 75% (خطر تنفسي) أو قلت عن 40% (خطر جفاف وغبار)
    if (humidity > 75 || humidity < 40) {
      suggestions.addAll(byCategory(IssueCategory.humidity));
    }

    // أمونيا: إذا زادت الكثافة الحيوية عن 35 كجم للمتر المربع يزداد خطر تخمر الزرق وتراكم الأمونيا
    if (stockingDensity > 35) {
      suggestions.addAll(byCategory(IssueCategory.ammonia));
    }

    // منطقة التحضين: اقتراح إضافة إرشادات التحضين إذا كان العمر 14 يوماً أو أقل (فترة حرجة)
    if (dayNumber <= 14) {
      suggestions.addAll(byCategory(IssueCategory.broodingZone));
    }

    // سوء التوزيع: في حال وجود أخطاء أو قراءات متباينة بشكل غير طبيعي بين الحساسات الموزعة بالعنبر
    if (hasSensorErrors) {
      suggestions.addAll(byCategory(IssueCategory.airDistribution));
    }

    return suggestions;
  }
}
