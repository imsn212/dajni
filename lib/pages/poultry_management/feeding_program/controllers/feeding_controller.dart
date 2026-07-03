import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/feed_item.dart';

class FeedingController {
  List<FeedItem> _allFeeds = [];
  Map<String, dynamic> _categories = {};
  List<Map<String, dynamic>> _consumptionSchedule = [];

  List<Map<String, dynamic>> get consumptionSchedule => _consumptionSchedule;

  /// تحميل البيانات
  Future<void> loadData() async {
    try {
      // تحميل بيانات تركيبات العلف
      final formulationsJson = await rootBundle.loadString(
        'assets/feed_data/feed_formulations.json',
      );
      final data = json.decode(formulationsJson);

      _allFeeds = [];
      if (data['feed_types'] != null) {
        for (var item in data['feed_types']) {
          _allFeeds.add(FeedItem.fromJson(item));
        }
      }
      if (data['nutrients'] != null) {
        for (var item in data['nutrients']) {
          _allFeeds.add(FeedItem.fromJson(item));
        }
      }

      _categories = data['categories'] ?? {};

      // تحميل بيانات جدول الاستهلاك
      final scheduleJson = await rootBundle.loadString(
        'assets/feed_data/feed_schedule.json',
      );
      final scheduleData = json.decode(scheduleJson);
      if (scheduleData is List) {
        _consumptionSchedule = List<Map<String, dynamic>>.from(scheduleData);
      }
    } catch (e) {
      // يمكن إضافة معالجة الأخطاء هنا
    }
  }

  /// الحصول على كل العناصر
  List<FeedItem> get allItems => _allFeeds;

  /// الحصول على الفئات
  Map<String, dynamic> get categories => _categories;

  /// تصفية العناصر
  List<FeedItem> filter(String query, String? category) {
    return _allFeeds.where((item) {
      final matchesSearch =
          query.isEmpty ||
          item.name.toLowerCase().contains(query.toLowerCase()) ||
          item.englishName.toLowerCase().contains(query.toLowerCase());

      final matchesCategory = category == null || item.category == category;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  /// حساب كمية العلف المطلوبة
  /// [startAge]: العمر الحالي (يوم)
  /// [birdsCount]: عدد الطيور
  /// [duration]: المدة بالأيام
  /// Returns: الكمية الإجمالية بالكيلوجرام
  double calculateFeedRequirement(int startAge, int birdsCount, int duration) {
    double totalFeedGram = 0;

    for (int day = 0; day < duration; day++) {
      int currentAge = startAge + day;
      double dailyConsumption = _getDailyConsumption(currentAge);
      totalFeedGram += dailyConsumption * birdsCount;
    }

    return totalFeedGram / 1000; // تحويل لكجم
  }

  /// الحصول على استهلاك اليوم الواحد (متوسط النطاق)
  double _getDailyConsumption(int age) {
    if (_consumptionSchedule.isEmpty) return 0;

    final range = _consumptionSchedule.firstWhere(
      (data) => age >= data['minAge'] && age <= data['maxAge'],
      orElse: () => {'minFeed': 180, 'maxFeed': 220}, // افتراضي للأعمار الكبيرة
    );

    return (range['minFeed'] + range['maxFeed']) / 2;
  }
}
