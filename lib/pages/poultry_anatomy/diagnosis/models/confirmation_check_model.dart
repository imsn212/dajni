class ConfirmationCheckItemModel {
  final String id;
  final String question;
  final String? imageHint;
  final double yesBoost;
  final double noPenalty;
  final String importance;

  ConfirmationCheckItemModel({
    required this.id,
    required this.question,
    this.imageHint,
    required this.yesBoost,
    required this.noPenalty,
    required this.importance,
  });

  factory ConfirmationCheckItemModel.fromJson(Map<String, dynamic> json) {
    return ConfirmationCheckItemModel(
      id: json['id'] as String? ?? '',
      question: json['question'] as String? ?? '',
      imageHint: json['image_hint'] as String?,
      yesBoost: (json['yes_boost'] as num?)?.toDouble() ?? 0.0,
      noPenalty: (json['no_penalty'] as num?)?.toDouble() ?? 0.0,
      importance: json['importance'] as String? ?? '',
    );
  }
}

class DiseaseConfirmationModel {
  final String diseaseId;
  final String introText;
  final List<ConfirmationCheckItemModel> checks;

  DiseaseConfirmationModel({
    required this.diseaseId,
    required this.introText,
    required this.checks,
  });

  factory DiseaseConfirmationModel.fromJson(Map<String, dynamic> json) {
    return DiseaseConfirmationModel(
      diseaseId: json['disease_id'] as String? ?? '',
      introText: json['intro_text'] as String? ?? '',
      checks: (json['checks'] as List<dynamic>?)
              ?.map((e) => ConfirmationCheckItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
