import 'image_model.dart';

/// نموذج المضاعفة أو الوصف التشريحي - يُستخدم لعرض {title + findings}
/// يدعم كلاً من حقل anatomical_description و complications في ملفات data_diseases
class ComplicationModel {
  final String title;
  final List<String> findings;

  ComplicationModel({
    required this.title,
    this.findings = const [],
  });

  factory ComplicationModel.fromJson(Map<String, dynamic> json) {
    return ComplicationModel(
      title: json['title'] ?? '',
      findings: (json['findings'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'findings': findings,
      };
}

class QuickViewModel {
  final String shortDescription;
  final List<String> mainSymptoms;
  final String keyAction;
  final String severity;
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

  factory QuickViewModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return QuickViewModel(shortDescription: '', keyAction: '', severity: '');
    }
    return QuickViewModel(
      shortDescription: json['short_description'] ?? '',
      mainSymptoms: (json['main_symptoms'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      keyAction: json['key_action'] ?? '',
      severity: json['severity'] ?? '',
      quickTreatment: json['quick_treatment'],
      contagious: json['contagious'],
      incubationPeriod: json['incubation_period'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'short_description': shortDescription,
      'main_symptoms': mainSymptoms,
      'key_action': keyAction,
      'severity': severity,
      'quick_treatment': quickTreatment,
      'contagious': contagious,
      'incubation_period': incubationPeriod,
    };
  }
}

class MedicationModel {
  final String name;
  final String activeIngredient;
  final String route;
  final String dosage;
  final String duration;
  final String notes;
  final List<String> egyptianBrands;

  MedicationModel({
    required this.name,
    this.activeIngredient = '',
    this.route = '',
    required this.dosage,
    required this.duration,
    this.notes = '',
    this.egyptianBrands = const [],
  });

  factory MedicationModel.fromJson(Map<String, dynamic> json) {
    return MedicationModel(
      name: json['name'] ?? '',
      activeIngredient: json['active_ingredient'] ?? '',
      route: json['route'] ?? '',
      dosage: json['dosage'] ?? '',
      duration: json['duration'] ?? '',
      notes: json['notes'] ?? '',
      egyptianBrands: (json['egyptian_brands'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'active_ingredient': activeIngredient,
      'route': route,
      'dosage': dosage,
      'duration': duration,
      'notes': notes,
      'egyptian_brands': egyptianBrands,
    };
  }
}

class VaccinationModel {
  final String type;
  final String name;
  final String strain;
  final String method;
  final String age;
  final String booster;
  final String notes;
  final List<String> brands;

  VaccinationModel({
    required this.type,
    required this.name,
    this.strain = '',
    this.method = '',
    this.age = '',
    this.booster = '',
    this.notes = '',
    this.brands = const [],
  });

  factory VaccinationModel.fromJson(Map<String, dynamic> json) {
    return VaccinationModel(
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      strain: json['strain'] ?? '',
      method: json['method'] ?? '',
      age: json['age'] ?? '',
      booster: json['booster'] ?? '',
      notes: json['notes'] ?? '',
      brands: (json['brands'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'name': name,
      'strain': strain,
      'method': method,
      'age': age,
      'booster': booster,
      'notes': notes,
      'brands': brands,
    };
  }
}

class VaccinationScheduleItem {
  final String age;
  final String vaccine;
  final String method;

  VaccinationScheduleItem({
    required this.age,
    required this.vaccine,
    required this.method,
  });

  factory VaccinationScheduleItem.fromJson(Map<String, dynamic> json) {
    return VaccinationScheduleItem(
      age: json['age'] ?? '',
      vaccine: json['vaccine'] ?? '',
      method: json['method'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'vaccine': vaccine,
      'method': method,
    };
  }
}

class VaccinationProgramModel {
  final String birdType;
  final List<VaccinationScheduleItem> schedule;

  VaccinationProgramModel({
    required this.birdType,
    required this.schedule,
  });

  factory VaccinationProgramModel.fromJson(Map<String, dynamic> json) {
    return VaccinationProgramModel(
      birdType: json['bird_type'] ?? '',
      schedule: (json['schedule'] as List<dynamic>?)?.map((e) => VaccinationScheduleItem.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bird_type': birdType,
      'schedule': schedule.map((item) => item.toJson()).toList(),
    };
  }
}

class DiseaseModel {
  final String id;
  final String? diseaseId;  // معرّف المرض للربط بملفات data_diseases
  final String? partId;  // اختياري - ملفات data_diseases الجديدة لا تحتوي عليه
  final String? label;
  final String name;
  final String displayName;
  final String description;
  final String? anatomicalDescription;  // الوصف التشريحي
  final String? quickTreatment;  // العلاج السريع - يُعرض في الملخص السريع
  final String? system;  // اختياري - للتوافق مع الملفات القديمة فقط
  final String? section;  // التصنيف بالإنجليزي - هذا هو المستخدم الآن
  final List<ImageModel> images;
  
  // الحقول الجديدة
  final QuickViewModel? quickView;
  final String? treatmentOverview;
  final String? severity;
  final bool? contagious;
  final String? mortalityRate;
  final String? incubationPeriod;
  final List<String> symptoms;
  final List<String> earlySymptoms;  // حقل جديد للأعراض المبكرة
  final List<String> causes;
  final List<String> riskFactors;  // حقل جديد لعوامل الخطر
  final List<String> diagnosis;  // حقل جديد للتشخيص
  final List<String> treatment;  // حقل جديد للعلاج
  final List<String> prevention;
  final List<String> treatmentSteps;
  final List<MedicationModel> medications;
  final String economicImpact;
  final String treatmentCost;
  final String recoveryTime;
  final String? infectionAge;  // عمر الإصابة بالمرض
  final List<String> warningsAndNotes;  // تحذيرات وملاحظات العلاج
  final List<VaccinationModel> vaccinations;  // التحصينات
  final List<VaccinationProgramModel> vaccinationPrograms;  // برامج التحصين
  // حقول البيانات الكاملة من data_diseases
  final List<ComplicationModel> anatomicalFindings;  // الوصف التشريحي التفصيلي (list of {title, findings})
  final List<ComplicationModel> complications;       // المضاعفات (list of {title, findings})

  DiseaseModel({
    required this.id,
    this.diseaseId,
    this.partId,
    this.label,
    required this.name,
    this.displayName = '',
    required this.description,
    this.anatomicalDescription,
    this.quickTreatment,
    this.system,  // اختياري الآن
    this.section,
    this.images = const [],
    this.quickView,
    this.treatmentOverview,
    this.severity,
    this.contagious,
    this.mortalityRate,
    this.incubationPeriod,
    this.symptoms = const [],
    this.earlySymptoms = const [],
    this.causes = const [],
    this.riskFactors = const [],
    this.diagnosis = const [],
    this.treatment = const [],
    this.prevention = const [],
    this.treatmentSteps = const [],
    this.medications = const [],
    this.economicImpact = '',
    this.treatmentCost = '',
    this.recoveryTime = '',
    this.infectionAge,
    this.warningsAndNotes = const [],
    this.vaccinations = const [],
    this.vaccinationPrograms = const [],
    this.anatomicalFindings = const [],
    this.complications = const [],
  });

  factory DiseaseModel.fromJson(Map<String, dynamic> json) {
    final quickView = json['quick_view'] != null ? QuickViewModel.fromJson(json['quick_view']) : null;
    return DiseaseModel(
      id: json['id'] ?? '',
      diseaseId: json['disease_id'],  // معرّف المرض للربط بملفات data_diseases
      partId: json['part_id'],
      label: json['label'],
      name: json['name'] ?? '',
      displayName: json['display_name'] ?? json['label'] ?? json['name'] ?? '',
      description: _parseStringOrList(json['description']).join('\n• '),
      // الوصف التشريحي: إذا كان List of Objects يحفظه في anatomicalFindings
      // إذا كان String أو List<String> يحفظه في anatomicalDescription
      anatomicalDescription: _parseAnatomicalDescriptionString(json['anatomical_description']),
      anatomicalFindings: _parseComplicationList(json['anatomical_description']),
      complications: _parseComplicationList(json['complications']),
      quickTreatment: json['quick_treatment'] ?? (json['quick_view'] != null ? json['quick_view']['quick_treatment'] : null),  // العلاج السريع
      system: json['system'] ?? json['classification'] ?? '',
      section: json['section'],
      images: (json['images'] as List? ?? [])
          .map((imageJson) => ImageModel.fromJson(imageJson))
          .toList(),
      quickView: quickView,
      treatmentOverview: json['treatment_overview'],
      severity: json['severity'] ?? quickView?.severity,
      contagious: json['contagious'] ?? quickView?.contagious,
      mortalityRate: json['mortality_rate'],
      incubationPeriod: json['incubation_period'] ?? quickView?.incubationPeriod,
      symptoms: _parseStringOrList(json['symptoms']),
      earlySymptoms: _parseStringOrList(json['early_signs'] ?? json['early_symptoms']),
      causes: _parseStringOrList(json['causes']),
      riskFactors: _parseStringOrList(json['risk_factors']),
      diagnosis: _parseStringOrList(json['diagnosis']),
      treatment: _parseStringOrList(json['treatment']),
      prevention: _parseStringOrList(json['prevention']),
      treatmentSteps: _parseStringOrList(json['treatment_steps']),
      medications: (json['medications'] as List? ?? [])
          .map((medJson) {
            if (medJson is String) {
              // إذا كان string، حوله إلى MedicationModel بسيط
              return MedicationModel(
                name: medJson,
                dosage: '',
                duration: '',
              );
            } else if (medJson is Map<String, dynamic>) {
              // إذا كان object، استخدم fromJson العادي
              return MedicationModel.fromJson(medJson);
            } else {
              // في حالة نوع غير متوقع، أنشئ medication فارغ
              return MedicationModel(
                name: medJson.toString(),
                dosage: '',
                duration: '',
              );
            }
          })
          .toList(),
      economicImpact: json['economic_impact'] ?? '',
      treatmentCost: json['treatment_cost'] ?? '',
      recoveryTime: json['recovery_time'] ?? '',
      infectionAge: json['infection_age'],
      warningsAndNotes: _parseStringOrList(json['warnings_and_notes'] ?? json['warnings']),
      vaccinations: (json['vaccinations'] as List<dynamic>?)?.map((e) => VaccinationModel.fromJson(e)).toList() ?? [],
      vaccinationPrograms: (json['vaccination_programs'] as List<dynamic>?)?.map((e) => VaccinationProgramModel.fromJson(e)).toList() ?? [],
    );
  }

  /// تحليل حقل قد يكون `String` أو `List<String>` أو `List<Map>` - يرجع `String` في الحالتين الأوليين
  static String? _parseAnatomicalDescriptionString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isNotEmpty ? value : null;
    if (value is List) {
      // إذا كان List of Strings → نحولها لنص
      final strings = value.whereType<String>().toList();
      if (strings.isNotEmpty) return strings.join('\n• ');
      // إذا كان List of Maps → نرجع null (يُعرض عبر anatomicalFindings)
    }
    return null;
  }

  /// تحليل حقل قد يكون `List<Map{title,findings}>` - يُستخدم لـ anatomical_description و complications
  static List<ComplicationModel> _parseComplicationList(dynamic value) {
    if (value == null) return [];
    if (value is! List) return [];
    return value
        .whereType<Map<String, dynamic>>()
        .map((e) => ComplicationModel.fromJson(e))
        .toList();
  }

  /// دالة مساعدة لتحليل String أو `List<String>` أو List of Maps
  static List<String> _parseStringOrList(dynamic value) {
    if (value == null) {
      return [];
    } else if (value is String) {
      // إذا كان string، قسمه على الفواصل أو النقاط أو أرجعه كعنصر واحد
      if (value.trim().isEmpty) {
        return [];
      }
      // محاولة تقسيم النص على الفواصل أو النقاط
      if (value.contains(',')) {
        return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      } else if (value.contains('•')) {
        return value.split('•').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      } else if (value.contains('\n')) {
        return value.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      } else {
        return [value.trim()];
      }
    } else if (value is List) {
      return List<String>.from(value);
    } else {
      return [value.toString()];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'disease_id': diseaseId,
      'part_id': partId,
      'name': name,
      'display_name': displayName,
      'description': description,
      'anatomical_description': anatomicalDescription,
      'system': system,
      'section': section,
      'images': images.map((image) => image.toJson()).toList(),
      'quick_view': quickView?.toJson(),
      'treatment_overview': treatmentOverview,
      'severity': severity,
      'contagious': contagious,
      'mortality_rate': mortalityRate,
      'incubation_period': incubationPeriod,
      'symptoms': symptoms,
      'early_symptoms': earlySymptoms,
      'causes': causes,
      'risk_factors': riskFactors,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'prevention': prevention,
      'treatment_steps': treatmentSteps,
      'medications': medications.map((med) => med.toJson()).toList(),
      'economic_impact': economicImpact,
      'treatment_cost': treatmentCost,
      'recovery_time': recoveryTime,
      'infection_age': infectionAge,
      'warnings_and_notes': warningsAndNotes,
      'label': label,
      'vaccinations': vaccinations.map((vac) => vac.toJson()).toList(),
      'vaccination_programs': vaccinationPrograms.map((prog) => prog.toJson()).toList(),
      'anatomical_findings': anatomicalFindings.map((f) => f.toJson()).toList(),
      'complications': complications.map((c) => c.toJson()).toList(),
    };
  }
}
