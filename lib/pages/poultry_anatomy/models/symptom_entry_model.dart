// ═══════════════════════════════════════════════════════════════
// SymptomEntryModel - نموذج بيانات الأعراض (data_symptoms)
// ═══════════════════════════════════════════════════════════════
// هذا النموذج مخصص حصراً لبيانات مجلد data_symptoms
// لا يُستخدم هذا النموذج مع data_diseases أبداً
// الربط بين الطبقتين يتم عبر الحقل diseaseId فقط
// ═══════════════════════════════════════════════════════════════

import 'image_model.dart';

/// نموذج العرض السريع - يُحمّل من quick_view داخل data_symptoms
class QuickViewModel {
  // النبذة المختصرة عن المرض
  final String shortDescription;

  // الأعراض الرئيسية الظاهرة على الطائر
  final List<String> mainSymptoms;

  // الإجراء العلاجي المبدئي (ملخص سريع)
  final String keyAction;

  // مستوى الخطورة
  final String severity;

  // الحقول الجديدة المنقولة
  final String? quickTreatment;
  final bool? contagious;
  final String? incubationPeriod;

  QuickViewModel({
    required this.shortDescription,
    this.mainSymptoms = const [],
    required this.keyAction,
    required this.severity,
    this.quickTreatment,
    this.contagious,
    this.incubationPeriod,
  });

  /// تحويل JSON إلى QuickViewModel
  factory QuickViewModel.fromJson(Map<String, dynamic>? json) {
    // إذا كانت البيانات غير موجودة - نرجع نموذجاً فارغاً آمناً
    if (json == null) {
      return QuickViewModel(
        shortDescription: '',
        keyAction: '',
        severity: '',
      );
    }
    return QuickViewModel(
      shortDescription: json['short_description'] as String? ?? '',
      mainSymptoms:
          (json['main_symptoms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      keyAction: json['key_action'] as String? ?? '',
      severity: json['severity'] as String? ?? '',
      quickTreatment: json['quick_treatment'] as String?,
      contagious: json['contagious'] as bool?,
      incubationPeriod: json['incubation_period'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'short_description': shortDescription,
    'main_symptoms': mainSymptoms,
    'key_action': keyAction,
    'severity': severity,
    'quick_treatment': quickTreatment,
    'contagious': contagious,
    'incubation_period': incubationPeriod,
  };
}

/// نموذج مدخل الأعراض - يمثل مرضاً واحداً داخل ملفات data_symptoms
/// هذا النموذج خفيف الوزن ويحتوي فقط على بيانات العرض السريع
/// للوصول للبيانات الكاملة، استخدم [diseaseId] للبحث في DiseasesService
class SymptomEntryModel {
  // المعرّف الفريد لهذا المدخل داخل ملف الأعراض (مثل: mycoplasma_eye)
  final String id;

  // معرّف المرض الكامل في data_diseases (مثل: mycoplasma)
  // هذا هو الرابط بين الطبقتين - لا يوجد تحويل بيانات مباشر
  final String? diseaseId;

  // معرّف الجزء التشريحي المرتبط (مثل: eye)
  final String? partId;

  // الاسم المختصر للعرض في القائمة
  final String label;

  // الاسم الكامل للمرض في هذا الموضع التشريحي
  final String name;

  // اسم العرض المفضل (label إن وجد، ثم name)
  String get displayName => label.isNotEmpty ? label : name;

  // التصنيف الطبي (respiratory, digestive, إلخ)
  final String? section;

  // العلاج السريع المبدئي - يُعرض مباشرة دون الحاجة لتحميل data_diseases
  final String? quickTreatment;

  // وصف مختصر للمرض في هذا الموضع
  final String description;

  // بيانات العرض السريع (الأعراض + الخطورة + الإجراء)
  final QuickViewModel? quickView;

  // مستوى الخطورة (مختصر من quick_view.severity)
  final String? severity;

  // هل المرض معدٍ؟
  final bool? contagious;

  // نسبة النافق
  final String? mortalityRate;

  // فترة الحضانة
  final String? incubationPeriod;

  // عمر الإصابة
  final String? infectionAge;

  // ملخص العلاج
  final String? treatmentOverview;

  // صور المرض في هذا الجزء التشريحي
  final List<ImageModel> images;

  SymptomEntryModel({
    required this.id,
    this.diseaseId,
    this.partId,
    this.label = '',
    required this.name,
    this.section,
    this.quickTreatment,
    this.description = '',
    this.quickView,
    this.severity,
    this.contagious,
    this.mortalityRate,
    this.incubationPeriod,
    this.infectionAge,
    this.treatmentOverview,
    this.images = const [],
  });

  /// تحويل JSON (من data_symptoms) إلى SymptomEntryModel
  /// لا يتم هنا تحميل أي بيانات من data_diseases
  factory SymptomEntryModel.fromJson(Map<String, dynamic> json) {
    final quickView = json['quick_view'] != null
        ? QuickViewModel.fromJson(
            json['quick_view'] as Map<String, dynamic>?,
          )
        : null;

    return SymptomEntryModel(
      id: json['id'] as String? ?? '',
      // حقل الربط بملف data_diseases المقابل
      diseaseId: json['disease_id'] as String?,
      partId: json['part_id'] as String?,
      label: json['label'] as String? ?? '',
      name: json['name'] as String? ?? '',
      section: json['section'] as String?,
      quickTreatment: json['quick_treatment'] as String? ?? quickView?.quickTreatment,
      description: json['description'] as String? ?? '',
      // تحميل بيانات العرض السريع إن وجدت
      quickView: quickView,
      severity: json['severity'] as String? ?? quickView?.severity,
      contagious: json['contagious'] as bool? ?? quickView?.contagious,
      mortalityRate: json['mortality_rate'] as String?,
      incubationPeriod: json['incubation_period'] as String? ?? quickView?.incubationPeriod,
      infectionAge: json['infection_age'] as String?,
      treatmentOverview: json['treatment_overview'] as String?,
      // تحميل صور الجزء التشريحي
      images:
          (json['images'] as List<dynamic>? ?? [])
              .map((img) => ImageModel.fromJson(img as Map<String, dynamic>))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'disease_id': diseaseId,
    'part_id': partId,
    'label': label,
    'name': name,
    'section': section,
    'quick_treatment': quickTreatment,
    'description': description,
    'quick_view': quickView?.toJson(),
    'severity': severity,
    'contagious': contagious,
    'mortality_rate': mortalityRate,
    'incubation_period': incubationPeriod,
    'infection_age': infectionAge,
    'treatment_overview': treatmentOverview,
    'images': images.map((img) => img.toJson()).toList(),
  };
}
