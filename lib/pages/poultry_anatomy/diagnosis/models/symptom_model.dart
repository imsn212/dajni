class SymptomModel {
  final String name;
  final bool isSelected;

  const SymptomModel({
    required this.name,
    this.isSelected = false,
  });

  SymptomModel copyWith({
    String? name,
    bool? isSelected,
  }) {
    return SymptomModel(
      name: name ?? this.name,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SymptomModel && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}
