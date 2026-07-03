// ============================================================
// كنترولر شركات العلف - Feed Company Controller
// ============================================================
// يدير حالة البيانات (تحميل، نجاح، خطأ)
// يحفظ بيانات الشركات محلياً باستخدام shared_preferences
// عند كل تحديث من الـ API يتم دمج البيانات الجديدة مع المحفوظة
// السجل يحتفظ ببيانات آخر 30 يوم فقط
// ============================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/feed_company_model.dart';
import '../services/feed_company_service.dart';

/// حالات الكنترولر المختلفة
enum FeedCompanyStatus {
  /// الحالة الابتدائية قبل أي طلب
  initial,

  /// جاري تحميل البيانات
  loading,

  /// تم تحميل البيانات بنجاح
  loaded,

  /// حدث خطأ أثناء التحميل
  error,
}

/// كنترولر شركات العلف
/// يدير جلب البيانات من الـ API وتخزينها محلياً مع سجل الأسعار
class FeedCompanyController extends ChangeNotifier {
  // ============================================================
  // ثوابت التخزين المحلي
  // ============================================================

  /// مفتاح حفظ بيانات شركات العلف في shared_preferences
  static const String _cacheKey = 'feed_companies_cache';

  /// عدد أيام الاحتفاظ بالسجل (30 يوم)
  static const int _cacheDays = 30;

  // ============================================================
  // الخدمات
  // ============================================================

  /// خدمة الاتصال بالـ API
  final FeedCompanyService _service;

  // ============================================================
  // بيانات الحالة
  // ============================================================

  /// الحالة الحالية للكنترولر
  FeedCompanyStatus _status = FeedCompanyStatus.initial;

  /// قائمة شركات العلف (أحدث بيانات من الـ API)
  List<FeedCompany> _companies = [];

  /// سجل الأسعار المحفوظ محلياً (آخر 30 يوم)
  List<FeedCompany> _cachedHistory = [];

  /// رسالة الخطأ في حالة فشل التحميل
  String _errorMessage = '';

  /// هل يتم تحديث البيانات في الخلفية حالياً؟ (للتحديث اليدوي)
  bool _isRefreshing = false;

  // ============================================================
  // المُنشئ
  // ============================================================

  /// إنشاء الكنترولر وبدء جلب البيانات تلقائياً
  FeedCompanyController({FeedCompanyService? service})
    : _service = service ?? FeedCompanyService() {
    // جلب البيانات فور إنشاء الكنترولر
    _initAndFetch();
  }

  // ============================================================
  // الخصائص المقروءة فقط (Getters)
  // ============================================================

  /// الحالة الحالية
  FeedCompanyStatus get status => _status;

  /// قائمة أحدث بيانات الشركات (من الـ API)
  List<FeedCompany> get companies => _companies;

  /// سجل الأسعار المحفوظ محلياً (آخر 30 يوم)
  List<FeedCompany> get cachedHistory => _cachedHistory;

  /// رسالة الخطأ
  String get errorMessage => _errorMessage;

  /// هل البيانات في حالة تحميل؟
  bool get isLoading => _status == FeedCompanyStatus.loading;

  /// هل يوجد خطأ؟
  bool get hasError => _status == FeedCompanyStatus.error;

  /// هل تم التحميل بنجاح؟
  bool get isLoaded => _status == FeedCompanyStatus.loaded;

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
      _companies = _getLatestFromCache();
      _status = FeedCompanyStatus.loaded;
      notifyListeners();

      // الخطوة 2: التحقق هل نحتاج لجلب بيانات جديدة؟
      // لا نطلب من السيرفر إلا إذا لم نكن قد جلبنا بيانات "اليوم" بعد
      if (!_hasDataForToday()) {
        _silentRefresh();
      }
    } else {
      // لا يوجد كاش إطلاقاً → اجلب من الـ API مع عرض مؤشر التحميل
      await fetchCompanies();
    }
  }

  /// التحقق مما إذا كان الكاش يحتوي على أي بيانات لتاريخ اليوم
  bool _hasDataForToday() {
    if (_cachedHistory.isEmpty) return false;

    final today = _dateOnly(DateTime.now());
    return _cachedHistory.any((item) => _dateOnly(item.createdAt) == today);
  }

  /// تحديث البيانات من الـ API في الخلفية بدون تغيير الحالة الظاهرة
  /// المستخدم لن يرى أي spinner - البيانات تتحدث بصمت
  Future<void> _silentRefresh() async {
    try {
      final response = await _service.fetchFeedCompanies();
      _companies = response.data;
      await _mergeAndSaveCache(response.data);
      _status = FeedCompanyStatus.loaded;
      // إبلاغ المستمعين بالبيانات الجديدة
      notifyListeners();
    } catch (_) {
      // فشل التحديث الصامت - لا نغير شيء، الكاش لا يزال معروضاً
    }
  }

  /// جلب بيانات شركات العلف من الـ API (مع مؤشر تحميل)
  /// يُستخدم فقط عند عدم وجود كاش
  Future<void> fetchCompanies() async {
    _status = FeedCompanyStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await _service.fetchFeedCompanies();
      _companies = response.data;
      await _mergeAndSaveCache(response.data);
      _status = FeedCompanyStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      // لو في كاش نعرضه، لو لا نعرض رسالة خطأ
      if (_cachedHistory.isNotEmpty) {
        _companies = _getLatestFromCache();
        _status = FeedCompanyStatus.loaded;
      } else {
        _status = FeedCompanyStatus.error;
      }
    }

    notifyListeners();
  }

  /// تحديث يدوي (عند ضغط المستخدم على زر تحديث أو سحب للتحديث)
  Future<void> refresh() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      final response = await _service.fetchFeedCompanies();
      _companies = response.data;
      await _mergeAndSaveCache(response.data);
      _status = FeedCompanyStatus.loaded;
      _errorMessage = '';
    } catch (e) {
      // فشل التحديث اليدوي - نحتفظ بالبيانات الحالية
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // ============================================================
  // دوال الحصول على سجل شركة معينة
  // ============================================================

  /// الحصول على سجل أسعار شركة معينة (آخر 30 يوم)
  List<FeedCompany> getHistoryForCompany(String companyName) {
    return _cachedHistory
        .where((item) => item.companyName == companyName)
        .toList()
      // ترتيب حسب التاريخ (الأقدم أولاً → الأحدث في الأسفل)
      ..sort((a, b) {
        final dateA = a.createdAt ?? DateTime(2000);
        final dateB = b.createdAt ?? DateTime(2000);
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
            .map((item) => FeedCompany.fromJson(item as Map<String, dynamic>))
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
  /// المفتاح الفريد لكل سجل هو: اسم الشركة + يوم التاريخ فقط (بدون الوقت)
  /// هذا يضمن أن كل يوم له سجل منفصل لكل شركة
  Future<void> _mergeAndSaveCache(List<FeedCompany> newItems) async {
    for (final newItem in newItems) {
      // استخراج اليوم فقط من تاريخ العنصر الجديد (بدون الوقت)
      final newDate = _dateOnly(newItem.createdAt);

      // البحث عن سجل بنفس اسم الشركة ونفس اليوم
      final existingIndex = _cachedHistory.indexWhere(
        (cached) =>
            cached.companyName == newItem.companyName &&
            _dateOnly(cached.createdAt) == newDate,
      );

      if (existingIndex >= 0) {
        // يوجد سجل لنفس اليوم ونفس الشركة → حدّث الأسعار لو اتغيّرت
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
      if (item.createdAt == null) return false;
      return item.createdAt!.isBefore(cutoffDate);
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
      debugPrint('خطأ في حفظ كاش شركات العلف: $e');
    }
  }

  /// الحصول على أحدث سجل لكل شركة من الكاش
  List<FeedCompany> _getLatestFromCache() {
    final Map<String, FeedCompany> latestByCompany = {};

    for (final item in _cachedHistory) {
      final existing = latestByCompany[item.companyName];
      if (existing == null) {
        latestByCompany[item.companyName] = item;
      } else {
        final existingDate = existing.createdAt ?? DateTime(2000);
        final itemDate = item.createdAt ?? DateTime(2000);
        if (itemDate.isAfter(existingDate)) {
          latestByCompany[item.companyName] = item;
        }
      }
    }

    return latestByCompany.values.toList();
  }
}
