class DiseaseBoostModel {
  final String diseaseId;
  final double boost;
  final double penalty;

  DiseaseBoostModel({
    required this.diseaseId,
    this.boost = 0.0,
    this.penalty = 0.0,
  });

  factory DiseaseBoostModel.fromJson(Map<String, dynamic> json) {
    return DiseaseBoostModel(
      diseaseId: json['disease_id'] as String? ?? '',
      boost: (json['boost'] as num?)?.toDouble() ?? 0.0,
      penalty: (json['penalty'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SymptomGroupBoostModel {
  final String groupId;
  final double boost;

  SymptomGroupBoostModel({
    required this.groupId,
    this.boost = 0.0,
  });

  factory SymptomGroupBoostModel.fromJson(Map<String, dynamic> json) {
    return SymptomGroupBoostModel(
      groupId: json['group_id'] as String? ?? '',
      boost: (json['boost'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PreQuestionOptionModel {
  final String id;
  final String label;
  final Map<String, dynamic>? ageDaysRange;
  final Map<String, dynamic>? ageWeeksRange;
  final String? broilerStage;
  final List<DiseaseBoostModel> boostDiseases;
  final List<DiseaseBoostModel> lowerDiseases;
  final List<SymptomGroupBoostModel> boostSymptomGroups;
  final String? hint;
  
  // لفلترة البيانات زي درجة الخطورة
  final Map<String, dynamic>? filter;

  PreQuestionOptionModel({
    required this.id,
    required this.label,
    this.ageDaysRange,
    this.ageWeeksRange,
    this.broilerStage,
    this.boostDiseases = const [],
    this.lowerDiseases = const [],
    this.boostSymptomGroups = const [],
    this.hint,
    this.filter,
  });

  factory PreQuestionOptionModel.fromJson(Map<String, dynamic> json) {
    return PreQuestionOptionModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      ageDaysRange: json['age_days_range'] as Map<String, dynamic>?,
      ageWeeksRange: json['age_weeks_range'] as Map<String, dynamic>?,
      broilerStage: json['broiler_stage'] as String?,
      boostDiseases: (json['boost_diseases'] as List<dynamic>?)
              ?.map((e) => DiseaseBoostModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      lowerDiseases: (json['lower_diseases'] as List<dynamic>?)
              ?.map((e) => DiseaseBoostModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      boostSymptomGroups: (json['boost_symptom_groups'] as List<dynamic>?)
              ?.map((e) => SymptomGroupBoostModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      hint: json['hint'] as String?,
      filter: json['filter'] as Map<String, dynamic>?,
    );
  }
}

class PreQuestionModel {
  final String id;
  final int order;
  final String question;
  final String shortLabel;
  final String type;
  final bool required;
  final List<String> affects;
  final List<PreQuestionOptionModel> options;
  
  // حالة الاختيار في الواجهة
  String? selectedOptionId;           // للاختيار الفردي
  List<String> selectedOptionIds;     // للاختيار المتعدد

  PreQuestionModel({
    required this.id,
    required this.order,
    required this.question,
    required this.shortLabel,
    required this.type,
    this.required = false,
    this.affects = const [],
    this.options = const [],
    this.selectedOptionId,
    List<String>? selectedOptionIds,
  }) : selectedOptionIds = selectedOptionIds ?? [];

  factory PreQuestionModel.fromJson(Map<String, dynamic> json) {
    return PreQuestionModel(
      id: json['id'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      question: json['question'] as String? ?? '',
      shortLabel: json['short_label'] as String? ?? '',
      type: json['type'] as String? ?? 'single_choice',
      required: json['required'] as bool? ?? false,
      affects: (json['affects'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => PreQuestionOptionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
