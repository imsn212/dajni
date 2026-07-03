import 'day_care.dart';

class BreedData {
  final String breedName; // اسم السلالة
  final String imagePath; // مسار صورة السلالة
  final int maxDays; // أقصى عمر للرعاية (45 يوم)
  final List<DayCare> days; // قائمة تشمل جدول الرعاية لكل يوم

  BreedData({
    required this.breedName,
    required this.imagePath,
    required this.maxDays,
    required this.days,
  });

  /// تحويل من JSON إلى BreedData Object
  factory BreedData.fromJson(Map<String, dynamic> json) {
    var list = json['days'] as List;
    List<DayCare> daysList = list.map((i) => DayCare.fromJson(i)).toList();

    return BreedData(
      breedName: json['breed_name'] as String,
      imagePath: json['image_path'] as String,
      maxDays: json['max_days'] as int,
      days: daysList,
    );
  }
}
