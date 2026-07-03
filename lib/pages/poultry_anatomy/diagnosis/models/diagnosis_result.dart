import '../../models/disease_model.dart';
import 'symptom_weight_model.dart';
import 'differential_model.dart';

class DiagnosisResult {
  final DiseaseModel disease;
  final int matchingSymptoms; // For backwards compatibility
  final double matchPercentage; // Old method percentage
  
  // حقول النظام الجديد
  final double confidenceScore;
  final List<SymptomWeightModel> matchedWeightedSymptoms;
  final DifferentialDiagnosisModel? differentialDiagnosis;

  const DiagnosisResult({
    required this.disease,
    this.matchingSymptoms = 0,
    this.matchPercentage = 0.0,
    this.confidenceScore = 0.0,
    this.matchedWeightedSymptoms = const [],
    this.differentialDiagnosis,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiagnosisResult && other.disease.id == disease.id;
  }

  @override
  int get hashCode => disease.id.hashCode;
}
