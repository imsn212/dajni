class ImageModel {
  final String? id;
  final String path;
  final String? label;

  ImageModel({
    this.id,
    required this.path,
    this.label,
  });

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(
      id: json['id'],
      path: json['path'],
      label: json['label'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'path': path,
      'label': label,
    };
  }
}
