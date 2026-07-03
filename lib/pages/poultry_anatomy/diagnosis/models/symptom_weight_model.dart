class DiseaseWeightModel {
  final String diseaseId;
  final double strength;
  final Map<String, dynamic>? ageDaysRange;
  final Map<String, dynamic>? ageWeeksRange;
  final String? ageNote;
  final List<String> whenToSuspect;
  final List<String> confirmingSigns;
  final List<String> weakeningSigns;
  final String? differentiationNote;

  DiseaseWeightModel({
    required this.diseaseId,
    required this.strength,
    this.ageDaysRange,
    this.ageWeeksRange,
    this.ageNote,
    this.whenToSuspect = const [],
    this.confirmingSigns = const [],
    this.weakeningSigns = const [],
    this.differentiationNote,
  });

  factory DiseaseWeightModel.fromJson(Map<String, dynamic> json) {
    return DiseaseWeightModel(
      diseaseId: json['disease_id'] as String? ?? '',
      strength: (json['strength'] as num?)?.toDouble() ?? 0.0,
      ageDaysRange: json['age_days_range'] as Map<String, dynamic>?,
      ageWeeksRange: json['age_weeks_range'] as Map<String, dynamic>?,
      ageNote: json['age_note'] as String?,
      whenToSuspect: (json['when_to_suspect'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      confirmingSigns: (json['confirming_signs'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      weakeningSigns: (json['weakening_signs'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      differentiationNote: json['differentiation_note'] as String?,
    );
  }
}

class SymptomWeightModel {
  final String id;
  final String name;
  final String? questionText;
  final String category;
  final double baseWeight;
  final Map<String, dynamic>? ageDaysRange;
  final Map<String, dynamic>? ageWeeksRange;
  final List<String> visibleCues;
  final String? importantNote;
  final List<DiseaseWeightModel> diseases;
  
  // حقل لإدارة الحالة (هل تم اختياره؟)
  bool isSelected;

  SymptomWeightModel({
    required this.id,
    required this.name,
    this.questionText,
    required this.category,
    required this.baseWeight,
    this.ageDaysRange,
    this.ageWeeksRange,
    this.visibleCues = const [],
    this.importantNote,
    this.diseases = const [],
    this.isSelected = false,
  });

  factory SymptomWeightModel.fromJson(Map<String, dynamic> json) {
    return SymptomWeightModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      questionText: json['question_text'] as String?,
      category: json['category'] as String? ?? 'general',
      baseWeight: (json['base_weight'] as num?)?.toDouble() ?? 1.0,
      ageDaysRange: json['age_days_range'] as Map<String, dynamic>?,
      ageWeeksRange: json['age_weeks_range'] as Map<String, dynamic>?,
      visibleCues: (json['visible_cues'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      importantNote: json['important_note'] as String?,
      diseases: (json['diseases'] as List<dynamic>?)?.map((e) => DiseaseWeightModel.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    );
  }
  
  SymptomWeightModel copyWith({bool? isSelected}) {
    return SymptomWeightModel(
      id: id,
      name: name,
      questionText: questionText,
      category: category,
      baseWeight: baseWeight,
      ageDaysRange: ageDaysRange,
      ageWeeksRange: ageWeeksRange,
      visibleCues: visibleCues,
      importantNote: importantNote,
      diseases: diseases,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
