class DiseaseListModel {
  final String id;
  final String name;
  final String partName;
  final String system;
  final String? severity;
  final bool? contagious;
  final String? mortalityRate;
  final List<String> symptoms;
  final String? economicImpact;

  DiseaseListModel({
    required this.id,
    required this.name,
    required this.partName,
    required this.system,
    this.severity,
    this.contagious,
    this.mortalityRate,
    required this.symptoms,
    this.economicImpact,
  });
}
