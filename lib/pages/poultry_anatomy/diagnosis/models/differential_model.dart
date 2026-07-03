class SimilarDiseaseModel {
  final String diseaseId;
  final String diseaseName;
  final String similarity;
  final List<String> keyDifferences;
  final String confirmatoryCheck;

  SimilarDiseaseModel({
    required this.diseaseId,
    required this.diseaseName,
    required this.similarity,
    required this.keyDifferences,
    required this.confirmatoryCheck,
  });

  factory SimilarDiseaseModel.fromJson(Map<String, dynamic> json) {
    return SimilarDiseaseModel(
      diseaseId: json['disease_id'] as String? ?? '',
      diseaseName: json['disease_name'] as String? ?? '',
      similarity: json['similarity'] as String? ?? '',
      keyDifferences: (json['key_differences'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      confirmatoryCheck: json['confirmatory_check'] as String? ?? '',
    );
  }
}

class DifferentialDiagnosisModel {
  final String diseaseId;
  final List<SimilarDiseaseModel> similarDiseases;

  DifferentialDiagnosisModel({
    required this.diseaseId,
    required this.similarDiseases,
  });

  factory DifferentialDiagnosisModel.fromJson(Map<String, dynamic> json) {
    return DifferentialDiagnosisModel(
      diseaseId: json['disease_id'] as String? ?? '',
      similarDiseases: (json['similar_diseases'] as List<dynamic>?)
              ?.map((e) => SimilarDiseaseModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
