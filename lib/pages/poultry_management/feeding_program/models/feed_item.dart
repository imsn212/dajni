class FeedItem {
  final String name;
  final String englishName;
  final String category;
  final String description;
  final String imageEmoji;
  final Map<String, dynamic> extraData;

  FeedItem({
    required this.name,
    required this.englishName,
    required this.category,
    required this.description,
    required this.imageEmoji,
    required this.extraData,
  });

  factory FeedItem.fromJson(Map<String, dynamic> json) {
    return FeedItem(
      name: json['name'] ?? '',
      englishName: json['english_name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? json['details'] ?? '',
      imageEmoji: json['image_emoji'] ?? '📄',
      extraData: json,
    );
  }
}
