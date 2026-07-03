class SymptomCategoryModel {
  final String id;
  final String name;
  final String shortName;
  final int priority;

  SymptomCategoryModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.priority,
  });

  factory SymptomCategoryModel.fromJson(Map<String, dynamic> json) {
    return SymptomCategoryModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      shortName: json['short_name'] as String? ?? '',
      priority: json['priority'] as int? ?? 99,
    );
  }
}
