import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/breed_data.dart';
import '../database/poultry_management_database.dart';
import '../../../poultry_anatomy/pharmaceuticals/models/pharmaceutical_model.dart';
import '../../../poultry_anatomy/utils/json_loader.dart';

/// كلاس التحكم (Controller) الخاص بقسم إدارة الدواجن
/// مسؤول عن إدارة المنطق، البيانات، والاتصال بقاعدة البيانات
class PoultrySectionController {
  // قائمة السلالات (البيانات الوصفية)
  // تحتوي على اسم السلالة، ملف البيانات (JSON)، ومسار الصورة
  static final List<Map<String, String>> breedsMetadata = [
    {
      'name': 'هابرد',
      'file': 'assets/poultry_management/hubbard.json',
      'image': 'assets/poultry_management/images/hubbard.png',
    },
    {
      'name': 'اربو',
      'file': 'assets/poultry_management/arbor_acres.json',
      'image': 'assets/poultry_management/images/arboracres.png',
    },
    {
      'name': 'اي ار',
      'file': 'assets/poultry_management/ir.json',
      'image': 'assets/poultry_management/images/ir.png',
    },
    {
      'name': 'افيان',
      'file': 'assets/poultry_management/avian.json',
      'image': 'assets/poultry_management/images/evian.png',
    },
    {
      'name': 'روص',
      'file': 'assets/poultry_management/ross.json',
      'image': 'assets/poultry_management/images/ross.png',
    },
    {
      'name': 'كب',
      'file': 'assets/poultry_management/cobb.json',
      'image': 'assets/poultry_management/images/cobb.png',
    },
  ];

  /// معالجة وحفظ بيانات الدورة الجديدة
  /// تقوم بتحميل ملف السلالة، وحساب تاريخ البداية، وحفظ الدورة
  Future<BreedData> processAndSaveCycle({
    required int breedIndex,
    required int birdsCount,
    required int currentAge,
  }) async {
    // 1. تحديد ملف السلالة المختار
    final breedFile = breedsMetadata[breedIndex]['file']!;

    // 2. تحميل بيانات السلالة من ملف JSON
    final jsonString = await rootBundle.loadString(breedFile);
    final jsonMap = json.decode(jsonString);
    final breedData = BreedData.fromJson(jsonMap);

    // 3. حساب تاريخ بداية الدورة (للمتابعة لاحقاً)
    // تاريخ البداية = اليوم الحالي - العمر الحالي
    final startDate = DateTime.now().subtract(Duration(days: currentAge));

    // 4. حفظ البيانات باستخدام قاعدة البيانات (Database Layer)
    await PoultryManagementDatabase.saveCycleData(
      breedFile: breedFile,
      birdsCount: birdsCount,
      startDate: startDate,
    );

    return breedData;
  }

  /// استرجاع ومتابعة الدورة المحفوظة مسبقاً
  /// تعود بـ Map يحتوي على كائن السلالة والبيانات الأخرى، أو ترمي استثناء إذا لم توجد دورة
  Future<Map<String, dynamic>> resumeCycle() async {
    // 1. استرجاع البيانات من قاعدة البيانات
    final savedData = await PoultryManagementDatabase.getSavedCycleData();

    if (savedData == null) {
      throw Exception('لا توجد دورة محفوظة حالياً');
    }

    final breedFile = savedData['breedFile'];
    final birdsCount = savedData['birdsCount'];
    final startDate = savedData['startDate'];

    // 2. حساب العمر الحالي بناءً على تاريخ اليوم
    int currentAge = DateTime.now().difference(startDate).inDays;

    // تصحيح العمر إذا كان أقل من 0
    if (currentAge < 0) currentAge = 0;

    // 3. تحميل بيانات السلالة
    final jsonString = await rootBundle.loadString(breedFile);
    final jsonMap = json.decode(jsonString);
    final breedData = BreedData.fromJson(jsonMap);

    return {
      'breedData': breedData,
      'birdsCount': birdsCount,
      'currentAge': currentAge,
    };

    /// التحقق من وجود دورة محفوظة حالياً
  }

  /// التحقق من وجود دورة محفوظة حالياً
  /// تعود بـ true إذا وجدت دورة، و false إذا لم توجد
  Future<bool> hasSavedCycle() async {
    final savedData = await PoultryManagementDatabase.getSavedCycleData();
    return savedData != null;
  }

  /// حذف الدورة الحالية
  Future<void> deleteCycle() async {
    await PoultryManagementDatabase.clearCycleData();
  }

  /// حفظ تفاصيل اليوم
  Future<void> saveDayDetails(int day, Map<String, dynamic> details) async {
    await PoultryManagementDatabase.saveDailyLog(day, details);
  }

  /// استرجاع كل السجلات
  Future<Map<String, dynamic>> getCycleLogs() async {
    return await PoultryManagementDatabase.getDailyLogs();
  }

  // --- إدارة التكاليف ---

  /// إضافة تكلفة
  Future<void> addExpense(
    String type,
    double amount,
    String date, {
    String? notes,
  }) async {
    final expense = {
      'type': type,
      'amount': amount,
      'date': date,
      'notes': notes ?? '',
    };
    await PoultryManagementDatabase.saveCycleExpense(expense);
  }

  /// تحديث تكلفة
  Future<void> updateExpense(
    int index,
    String type,
    double amount,
    String date, {
    String? notes,
  }) async {
    final expense = {
      'type': type,
      'amount': amount,
      'date': date,
      'notes': notes ?? '',
    };
    await PoultryManagementDatabase.updateCycleExpense(index, expense);
  }

  /// حذف تكلفة
  Future<void> removeExpense(int index) async {
    await PoultryManagementDatabase.deleteCycleExpense(index);
  }

  /// جلب كل التكاليف
  Future<List<Map<String, dynamic>>> getExpenses() async {
    return await PoultryManagementDatabase.getCycleExpenses();
  }

  /// جلب الأمراض المتوقعة حسب العمر بالأيام
  Future<List<Map<String, dynamic>>> getDiseasesForAge(int dayAge) async {
    final List<Map<String, dynamic>> matchingDiseases = [];

    try {
      final allDiseases = await JsonLoader.loadAllDiseases();
      for (final disease in allDiseases) {
        final diseaseMap = disease.toJson();
        if (_diseaseMatchesAge(diseaseMap, dayAge)) {
          matchingDiseases.add(diseaseMap);
        }
      }
    } catch (e) {
      debugPrint('Error getting diseases for age: $e');
    }

    return matchingDiseases;
  }

  /// فحص هل المرض يتوافق مع العمر المحدد (بالأيام)
  /// يدعم الصيغ التالية:
  /// - "جميع الأعمار" أو "كل الأعمار" → يتطابق دائماً
  /// - "من يوم 1 ليوم 10" → نطاق أيام
  /// - "يوم 5" → يوم محدد ± 2 أيام
  /// - أي نص يحتوي رقمين → نطاق (min-max)
  /// - أي نص يحتوي رقم واحد → يوم محدد ± 2 أيام
  bool _diseaseMatchesAge(dynamic disease, int dayAge) {
    if (disease is! Map<String, dynamic>) return false;

    final infectionAge = disease['infection_age'];
    if (infectionAge == null || infectionAge.toString().isEmpty) return false;

    final ageText = infectionAge.toString();

    // "جميع الأعمار" → يتطابق دائماً
    if (ageText.contains('جميع الأعمار') || ageText.contains('كل الأعمار')) {
      return true;
    }

    // البحث عن أرقام في النص (أيام)
    final numberPattern = RegExp(r'(\d+)');
    final matches = numberPattern.allMatches(ageText).toList();

    if (matches.length >= 2) {
      // نطاق (مثل "من يوم 1 ليوم 10")
      final minDay = int.parse(matches[0].group(1)!);
      final maxDay = int.parse(matches[1].group(1)!);
      return dayAge >= minDay && dayAge <= maxDay;
    } else if (matches.length == 1) {
      // يوم محدد (مثل "يوم 5") - السماح بنطاق ±2 أيام
      final day = int.parse(matches[0].group(1)!);
      return (dayAge - day).abs() <= 2;
    }

    return false;
  }

  // قائمة الأدوية (البيانات التفصيلية)
  List<PharmaceuticalModel> _pharmaceuticals = [];
  bool _pharmaceuticalsLoaded = false;

  /// تحميل قائمة الأدوية من ملف JSON
  Future<void> _loadPharmaceuticals() async {
    if (_pharmaceuticalsLoaded) return;
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/pharma/medicines_data.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString);
      _pharmaceuticals = jsonList
          .map((json) => PharmaceuticalModel.fromJson(json))
          .toList();
      _pharmaceuticalsLoaded = true;
    } catch (e) {
      debugPrint('Error loading pharmaceuticals: $e');
    }
  }

  /// البحث عن دواء بالاسم
  /// يحاول مطابقة الاسم العربي أو الإنجليزي أو الأسماء التجارية
  Future<PharmaceuticalModel?> findMedication(String query) async {
    await _loadPharmaceuticals();

    final normalizedQuery = _normalizeText(query);

    // 1. بحث دقيق (Exact Match)
    try {
      return _pharmaceuticals.firstWhere(
        (med) =>
            _normalizeText(med.nameAr) == normalizedQuery ||
            _normalizeText(med.name).toLowerCase() == normalizedQuery,
      );
    } catch (_) {}

    // 2. بحث جزئي (Partial Match) - الأفضلية للاسم العربي
    try {
      return _pharmaceuticals.firstWhere(
        (med) => _normalizeText(med.nameAr).contains(normalizedQuery),
      );
    } catch (_) {}

    // 3. بحث في الأسماء التجارية
    try {
      return _pharmaceuticals.firstWhere(
        (med) => med.commercialNames.any(
          (name) => _normalizeText(name).contains(normalizedQuery),
        ),
      );
    } catch (_) {}

    // 4. بحث خاص (Custom Mapping) لبعض الحالات الشائعة في ملفات السلالات
    if (normalizedQuery.contains('فيتامين') &&
        normalizedQuery.contains('ad3e')) {
      return _pharmaceuticals.firstWhere(
        (med) => med.id == 'vitamin_a_d3_e',
        orElse: () => _pharmaceuticals.first,
      );
    }
    if (normalizedQuery.contains('التهاب') && normalizedQuery.contains('شعب')) {
      return _pharmaceuticals.firstWhere(
        (med) => med.id == 'infectious_bronchitis_vaccine',
        orElse: () => _pharmaceuticals.first,
      );
    }
    if (normalizedQuery.contains('نيوكاسل')) {
      return _pharmaceuticals.firstWhere(
        (med) => med.id == 'newcastle_vaccine',
        orElse: () => _pharmaceuticals.first,
      );
    }
    if (normalizedQuery.contains('جمبورو')) {
      return _pharmaceuticals.firstWhere(
        (med) => med.id == 'gumboro_vaccine',
        orElse: () => _pharmaceuticals.first,
      );
    }
    if (normalizedQuery.contains('الكوكسيديا') ||
        normalizedQuery.contains('كوكسيديا')) {
      // ترجيح تولترازوريل أو أمبروليوم حسب السياق، سنعيد أمبروليوم كافتراضي
      return _pharmaceuticals.firstWhere(
        (med) => med.id == 'amprolium',
        orElse: () => _pharmaceuticals.first,
      );
    }

    return null;
  }

  String _normalizeText(String text) {
    return text
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .toLowerCase()
        .trim();
  }
}
