// ============================================================
// كنترولر بورصة اللحم - Meat Controller
// ============================================================
// يدير حالة البيانات (تحميل، نجاح، خطأ)
// يحفظ الأسعار محلياً باستخدام shared_preferences
// عند كل تحديث من الـ API يتم دمج البيانات الجديدة مع المحفوظة
// السجل يحتفظ ببيانات آخر 30 يوم فقط
// ============================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meat_model.dart';
import '../services/meat_service.dart';

/// حالات الكنترولر المختلفة
enum MeatStatus {
  /// الحالة الابتدائية قبل أي طلب
  initial,

  /// جاري تحميل البيانات
  loading,

  /// تم تحميل البيانات بنجاح
  loaded,

  /// حدث خطأ أثناء التحميل
  error,
}

/// كنترولر بورصة اللحم
/// يدير جلب البيانات من الـ API وتخزينها محلياً
class MeatController extends ChangeNotifier {
  // ============================================================
  // ثوابت التخزين المحلي
  // ============================================================

  /// مفتاح حفظ بيانات اللحم في shared_preferences
  static const String _cacheKey = 'meat_borsa_cache';

  /// عدد أيام الاحتفاظ بالسجل (30 يوم)
  static const int _cacheDays = 30;

  // ============================================================
  // الخدمات
  // ============================================================

  /// خدمة الاتصال بالـ API
  final MeatService _meatService;

  // ============================================================
  // بيانات الحالة
  // ============================================================

  /// الحالة الحالية للكنترولر
  MeatStatus _status = MeatStatus.initial;

  /// قائمة عناصر بورصة اللحم (أحدث أسعار من الـ API)
  List<MeatItem> _meats = [];

  /// سجل الأسعار المحفوظ محلياً (آخر 30 يوم)
  List<MeatItem> _cachedHistory = [];

  /// رسالة الخطأ في حالة فشل التحميل
  String _errorMessage = '';

  /// هل يتم تحديث البيانات في الخلفية حالياً؟ (للتحديث اليدوي)
  bool _isRefreshing = false;

  // ============================================================
  // المُنشئ
  // ============================================================

  /// إنشاء الكنترولر وبدء جلب البيانات تلقائياً
  MeatController({MeatService? meatService})
    : _meatService = meatService ?? MeatService() {
    // جلب البيانات فور إنشاء الكنترولر
    _initAndFetch();
  }

  // ============================================================
  // الخصائص المقروءة فقط (Getters)
  // ============================================================

  /// الحالة الحالية
  MeatStatus get status => _status;

  /// قائمة أحدث بيانات اللحم (من الـ API)
  List<MeatItem> get meats => _meats;

  /// سجل الأسعار المحفوظ محلياً (آخر 30 يوم)
  List<MeatItem> get cachedHistory => _cachedHistory;

  /// رسالة الخطأ
  String get errorMessage => _errorMessage;

  /// هل البيانات في حالة تحميل؟
  bool get isLoading => _status == MeatStatus.loading;

  /// هل يوجد خطأ؟
  bool get hasError => _status == MeatStatus.error;

  /// هل تم التحميل بنجاح؟
  bool get isLoaded => _status == MeatStatus.loaded;

  /// هل يتم التحديث اليدوي في الخلفية؟
  bool get isRefreshing => _isRefreshing;

  // ============================================================
  // الدوال الأساسية
  // ============================================================

  /// تهيئة الكنترولر: الاستراتيجية - الكاش أولاً (Cache-First)
  Future<void> _initAndFetch() async {
    // الخطوة 1: تحميل الكاش المحفوظ محلياً فوراً
    await _loadCache();

    if (_cachedHistory.isNotEmpty) {
      // يوجد كاش → اعرضه فوراً
      _meats = _getLatestFromCache();
      _status = MeatStatus.loaded;
      notifyListeners();

      // الخطوة 2: التحقق هل نحتاج لجلب بيانات جديدة؟
      // لا نطلب من السيرفر إلا إذا لم نكن قد جلبنا بيانات "اليوم" بعد
      if (!_hasDataForToday()) {
        _silentRefresh();
      }
    } else {
      // لا يوجد كاش إطلاقاً → اجلب من الـ API مع عرض مؤشر التحميل
      await fetchMeats();
    }
  }

  /// التحقق مما إذا كان الكاش يحتوي على أي بيانات لتاريخ اليوم
  bool _hasDataForToday() {
    if (_cachedHistory.isEmpty) return false;

    final today = _dateOnly(DateTime.now());
    return _cachedHistory.any((item) => _dateOnly(item.date) == today);
  }

  /// تحديث البيانات من الـ API في الخلفية بدون تغيير الحالة الظاهرة
  /// المستخدم لن يرى أي spinner - البيانات تتحدث بصمت
  Future<void> _silentRefresh() async {
    try {
      final response = await _meatService.fetchMeats();
      _meats = response.data;
      await _mergeAndSaveCache(response.data);
      _status = MeatStatus.loaded;
      // إبلاغ المستمعين بالبيانات الجديدة
      notifyListeners();
    } catch (_) {
      // فشل التحديث الصامت - لا نغير شيء، الكاش لا يزال معروضاً
      // لا نعرض أي خطأ للمستخدم
    }
  }

  /// جلب بيانات بورصة اللحم من الـ API (مع مؤشر تحميل)
  /// يُستخدم فقط عند عدم وجود كاش
  Future<void> fetchMeats() async {
    _status = MeatStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await _meatService.fetchMeats();
      _meats = response.data;
      await _mergeAndSaveCache(response.data);
      _status = MeatStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      // لو في كاش نعرضه، لو لا نعرض رسالة خطأ
      if (_cachedHistory.isNotEmpty) {
        _meats = _getLatestFromCache();
        _status = MeatStatus.loaded;
      } else {
        _status = MeatStatus.error;
      }
    }

    notifyListeners();
  }

  /// تحديث يدوي (عند ضغط المستخدم على زر تحديث أو سحب للتحديث)
  /// يعرض spinner صغير ثم يجلب البيانات الجديدة
  Future<void> refresh() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      final response = await _meatService.fetchMeats();
      _meats = response.data;
      await _mergeAndSaveCache(response.data);
      _status = MeatStatus.loaded;
      _errorMessage = '';
    } catch (e) {
      // فشل التحديث اليدوي - نحتفظ بالبيانات الحالية
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      // لا نغير المعروض - الكاش لا يزال محفوظاً
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // ============================================================
  // دوال الحصول على سجل نوع معين من الفراخ
  // ============================================================

  /// الحصول على سجل أسعار نوع معين من الفراخ (آخر 30 يوم)
  List<MeatItem> getHistoryForType(String chickenType) {
    return _cachedHistory
        .where((item) => item.chickenType == chickenType)
        .toList()
      // ترتيب حسب التاريخ (الأقدم أولاً → الأحدث في الأسفل)
      ..sort((a, b) {
        final dateA = a.date ?? DateTime(2000);
        final dateB = b.date ?? DateTime(2000);
        return dateA.compareTo(dateB);
      });
  }

  // ============================================================
  // دوال التخزين المحلي (shared_preferences)
  // ============================================================

  /// تحميل البيانات المحفوظة من shared_preferences
  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_cacheKey);

      if (jsonString != null && jsonString.isNotEmpty) {
        // تحويل النص المحفوظ إلى قائمة كائنات
        final List<dynamic> jsonList = json.decode(jsonString);
        _cachedHistory = jsonList
            .map((item) => MeatItem.fromJson(item as Map<String, dynamic>))
            .toList();

        // حذف البيانات الأقدم من 30 يوم
        _cleanOldCache();
      }
    } catch (e) {
      // في حالة خطأ في قراءة الكاش، نبدأ من الصفر
      _cachedHistory = [];
    }
  }

  /// دمج البيانات الجديدة مع الكاش وحفظها
  /// المفتاح الفريد لكل سجل هو: نوع الفراخ + يوم التاريخ فقط (بدون الوقت)
  /// هذا يضمن أن كل يوم له سجل منفصل لكل نوع فراخ
  Future<void> _mergeAndSaveCache(List<MeatItem> newItems) async {
    for (final newItem in newItems) {
      // استخراج اليوم فقط من تاريخ العنصر الجديد (بدون الوقت)
      final newDate = _dateOnly(newItem.date);

      // البحث عن سجل بنفس نوع الفراخ ونفس اليوم
      final existingIndex = _cachedHistory.indexWhere(
        (cached) =>
            cached.chickenType == newItem.chickenType &&
            _dateOnly(cached.date) == newDate,
      );

      if (existingIndex >= 0) {
        // يوجد سجل لنفس اليوم ونفس النوع → حدّث السعر لو اتغيّر
        _cachedHistory[existingIndex] = newItem;
      } else {
        // لا يوجد سجل لهذا اليوم → أضف سجلاً جديداً
        _cachedHistory.add(newItem);
      }
    }

    // حذف البيانات الأقدم من 30 يوم
    _cleanOldCache();

    // حفظ الكاش المحدث
    await _saveCache();
  }

  /// استخراج اليوم فقط من DateTime (بدون ساعات أو دقائق)
  /// يُستخدم للمقارنة بين التواريخ بغض النظر عن الوقت
  String _dateOnly(DateTime? date) {
    if (date == null) return '';
    // تحويل التاريخ لصيغة YYYY-MM-DD فقط
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// حذف العناصر الأقدم من 30 يوم
  void _cleanOldCache() {
    final cutoffDate = DateTime.now().subtract(Duration(days: _cacheDays));
    _cachedHistory.removeWhere((item) {
      if (item.date == null) return false;
      return item.date!.isBefore(cutoffDate);
    });
  }

  /// حفظ الكاش في shared_preferences
  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _cachedHistory.map((item) => item.toJson()).toList();
      await prefs.setString(_cacheKey, json.encode(jsonList));
    } catch (e) {
      // تجاهل أخطاء الحفظ - ليست حرجة
      debugPrint('خطأ في حفظ كاش البورصة: $e');
    }
  }

  /// الحصول على أحدث سجل لكل نوع من الكاش
  List<MeatItem> _getLatestFromCache() {
    final Map<String, MeatItem> latestByType = {};

    for (final item in _cachedHistory) {
      final existing = latestByType[item.chickenType];
      if (existing == null) {
        latestByType[item.chickenType] = item;
      } else {
        final existingDate = existing.date ?? DateTime(2000);
        final itemDate = item.date ?? DateTime(2000);
        if (itemDate.isAfter(existingDate)) {
          latestByType[item.chickenType] = item;
        }
      }
    }

    return latestByType.values.toList();
  }
}
