import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// كلاس مسؤول عن التحكم في بيانات رعاية الدواجن وحفظها
class PoultryManagementDatabase {
  // مفاتيح حفظ البيانات في الذاكرة
  static const String _keyBreedFile = 'poultry_breed_file';
  static const String _keyBirdsCount = 'poultry_birds_count';
  static const String _keyStartDate = 'poultry_start_date';

  /// حفظ بيانات الدورة الجديدة
  static Future<void> saveCycleData({
    required String breedFile,
    required int birdsCount,
    required DateTime startDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBreedFile, breedFile);
    await prefs.setInt(_keyBirdsCount, birdsCount);
    await prefs.setString(_keyStartDate, startDate.toIso8601String());
  }

  /// استرجاع بيانات الدورة المحفوظة
  /// يعود بـ Map تحتوي على البيانات أو null إذا لم توجد دورة
  static Future<Map<String, dynamic>?> getSavedCycleData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey(_keyBreedFile) ||
        !prefs.containsKey(_keyStartDate)) {
      return null;
    }

    return {
      'breedFile': prefs.getString(_keyBreedFile),
      'birdsCount': prefs.getInt(_keyBirdsCount) ?? 0,
      'startDate': DateTime.parse(prefs.getString(_keyStartDate)!),
    };
  }

  static const String _keyDailyLogs = 'poultry_daily_logs';
  static const String _keyCycleExpenses = 'poultry_cycle_expenses';

  /// حفظ بيانات اليوم في السجل (محسّن: يشمل المياه والملاحظات)
  static Future<void> saveDailyLog(int day, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_keyDailyLogs);
    Map<String, dynamic> logs = {};

    if (logsJson != null) {
      logs = json.decode(logsJson);
    }

    // التأكد من وجود الحقول الأساسية
    final normalizedData = {
      'day': data['day'] ?? day,
      'mortality': data['mortality'] ?? 0.0,
      'feed_actual_kg': data['feed_actual_kg'] ?? data['feed'] ?? 0.0,
      'water_actual_liters': data['water_actual_liters'] ?? 0.0,
      'weight_actual_grams':
          data['weight_actual_grams'] ?? data['weight'] ?? 0.0,
      'temp_actual': data['temp_actual'] ?? data['temp'] ?? 0.0,
      'humidity_actual': data['humidity_actual'] ?? data['humidity'] ?? 0.0,
      'meds': data['meds'] ?? [],
      'user_notes': data['user_notes'] ?? data['notes'] ?? '',
      'date': data['date'] ?? DateTime.now().toIso8601String(),
    };

    logs[day.toString()] = normalizedData;
    await prefs.setString(_keyDailyLogs, json.encode(logs));
  }

  /// حفظ تكلفة جديدة للدورة
  static Future<void> saveCycleExpense(Map<String, dynamic> expense) async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = prefs.getString(_keyCycleExpenses);

    List<dynamic> expenses = [];
    if (expensesJson != null) {
      expenses = json.decode(expensesJson);
    }

    expenses.add(expense);
    await prefs.setString(_keyCycleExpenses, json.encode(expenses));
  }

  /// تحديث تكلفة
  static Future<void> updateCycleExpense(
    int index,
    Map<String, dynamic> expense,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = prefs.getString(_keyCycleExpenses);

    if (expensesJson != null) {
      List<dynamic> expenses = json.decode(expensesJson);
      if (index >= 0 && index < expenses.length) {
        expenses[index] = expense;
        await prefs.setString(_keyCycleExpenses, json.encode(expenses));
      }
    }
  }

  /// حذف تكلفة (بناءً على index أو id)
  static Future<void> deleteCycleExpense(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = prefs.getString(_keyCycleExpenses);

    if (expensesJson != null) {
      List<dynamic> expenses = json.decode(expensesJson);
      if (index >= 0 && index < expenses.length) {
        expenses.removeAt(index);
        await prefs.setString(_keyCycleExpenses, json.encode(expenses));
      }
    }
  }

  /// استرجاع كل التكاليف
  static Future<List<Map<String, dynamic>>> getCycleExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = prefs.getString(_keyCycleExpenses);
    if (expensesJson == null) return [];

    final List<dynamic> list = json.decode(expensesJson);
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  /// استرجاع سجلات الأيام
  static Future<Map<String, dynamic>> getDailyLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_keyDailyLogs);
    if (logsJson == null) return {};
    return json.decode(logsJson);
  }

  /// حذف بيانات الدورة (اختياري)
  static Future<void> clearCycleData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBreedFile);
    await prefs.remove(_keyBirdsCount);
    await prefs.remove(_keyStartDate);
    await prefs.remove(_keyDailyLogs);
    await prefs.remove(_keyCycleExpenses);
  }
}
