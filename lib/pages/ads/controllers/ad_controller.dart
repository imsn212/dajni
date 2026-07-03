// ============================================================
// كنترولر الإعلانات - Ad Controller
// ============================================================
// يدير حالة بيانات الإعلانات (تحميل، نجاح، خطأ)
// يستخدم استراتيجية Cache-First:
//   1. لو في كاش محفوظ → اعرضه فوراً بدون ما تنتظر الـ API
//   2. لو الجهاز متصل بالنت → حدّث الداتا في الخلفية بصمت
//   3. لو مفيش نت → الكاش بيفضل معروض
// بالتالي الإعلانات بتظهر دايماً حتى بدون نت
// ============================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ad_model.dart';
import '../services/ad_service.dart';

/// حالات الكنترولر المختلفة
enum AdStatus {
  /// الحالة الابتدائية قبل أي طلب
  initial,

  /// جاري تحميل البيانات من الـ API (لما مفيش كاش)
  loading,

  /// تم تحميل البيانات بنجاح (من الـ API أو من الكاش)
  loaded,

  /// حدث خطأ ومفيش كاش يتعرض
  error,
}

/// كنترولر الإعلانات
/// يدير جلب الإعلانات من الـ API مع كاش محلي للعمل أوفلاين
class AdController extends ChangeNotifier {
  // ============================================================
  // ثوابت الكاش
  // ============================================================

  /// مفتاح حفظ الإعلانات في shared_preferences
  static const String _cacheKey = 'ads_cache';

  // ============================================================
  // الخدمات
  // ============================================================

  /// خدمة الاتصال بالـ API
  final AdService _service;

  // ============================================================
  // بيانات الحالة
  // ============================================================

  /// الحالة الحالية للكنترولر
  AdStatus _status = AdStatus.initial;

  /// قائمة الإعلانات (مرتبة حسب الـ position)
  List<Ad> _ads = [];

  /// رسالة الخطأ في حالة فشل التحميل ومفيش كاش
  String _errorMessage = '';

  /// هل يتم تحديث البيانات في الخلفية حالياً؟
  bool _isRefreshing = false;

  // ============================================================
  // المُنشئ
  // ============================================================

  /// إنشاء الكنترولر وبدء الاستراتيجية الذكية (Cache-First)
  AdController({AdService? service}) : _service = service ?? AdService() {
    // بدء التهيئة (كاش أولاً ثم الـ API)
    _initAndFetch();
  }

  // ============================================================
  // الخصائص المقروءة فقط (Getters)
  // ============================================================

  /// الحالة الحالية
  AdStatus get status => _status;

  /// قائمة الإعلانات المرتبة حسب الـ position
  List<Ad> get ads => _ads;

  /// رسالة الخطأ
  String get errorMessage => _errorMessage;

  /// هل البيانات في حالة تحميل؟
  bool get isLoading => _status == AdStatus.loading;

  /// هل يوجد خطأ (بدون كاش)؟
  bool get hasError => _status == AdStatus.error;

  /// هل تم التحميل بنجاح؟ (من API أو من كاش)
  bool get isLoaded => _status == AdStatus.loaded;

  /// هل يتم التحديث الصامت في الخلفية؟
  bool get isRefreshing => _isRefreshing;

  // ============================================================
  // الدوال الأساسية
  // ============================================================

  /// تهيئة الكنترولر بنظام Cache-First
  Future<void> _initAndFetch() async {
    // الخطوة 1: تحميل الكاش المحفوظ محلياً فوراً
    await _loadCache();

    if (_ads.isNotEmpty) {
      // يوجد كاش → اعرضه فوراً للمستخدم
      _status = AdStatus.loaded;
      notifyListeners();

      // الخطوة 2: حاول تحديث البيانات من الـ API في الخلفية بصمت
      // المستخدم هيشوف الإعلانات القديمة لحد ما الجديدة تيجي
      _silentRefresh();
    } else {
      // لا يوجد كاش → اجلب من الـ API مع عرض مؤشر التحميل
      await fetchAds();
    }
  }

  /// تحديث البيانات من الـ API في الخلفية بدون تغيير حالة الـ UI
  /// المستخدم مش هيشوف أي loading - البيانات تتحدث بصمت زي يوتيوب
  Future<void> _silentRefresh() async {
    try {
      final response = await _service.fetchAds();
      // فلترة الإعلانات غير النشطة (isActive: false) قبل التعيين
      final newAds = response.data.where((ad) => ad.isActive).toList();
      newAds.sort((a, b) => a.position.compareTo(b.position));

      // تحديث البيانات المعروضة
      _ads = newAds;
      _status = AdStatus.loaded;

      // حفظ البيانات الجديدة في الكاش
      await _saveCache();

      // إبلاغ المستمعين بالبيانات الجديدة
      notifyListeners();
    } catch (_) {
      // فشل التحديث الصامت - لا نغير شيء، الكاش لا يزال معروضاً
      // المستخدم مش هيلاحظ حاجة
    }
  }

  /// جلب الإعلانات من الـ API مع مؤشر تحميل
  /// يُستخدم فقط عند عدم وجود كاش
  Future<void> fetchAds() async {
    // تغيير الحالة لـ loading عشان الـ UI يعرض مؤشر تحميل
    _status = AdStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      // جلب البيانات من الـ API
      final response = await _service.fetchAds();
      // فلترة الإعلانات غير النشطة (isActive: false)
      _ads = response.data.where((ad) => ad.isActive).toList();
      _sortAdsByPosition();

      // حفظ البيانات في الكاش عشان تتعرض أوفلاين المرة الجاية
      await _saveCache();

      // تغيير الحالة لـ loaded (تم بنجاح)
      _status = AdStatus.loaded;
    } catch (e) {
      // حصل خطأ - لو في كاش نعرضه، لو لا نعرض رسالة خطأ
      if (_ads.isNotEmpty) {
        // في كاش محمل بالفعل → نفضل نعرضه
        _status = AdStatus.loaded;
      } else {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _status = AdStatus.error;
      }
    }

    // إبلاغ المستمعين بالنتيجة النهائية
    notifyListeners();
  }

  /// تحديث يدوي (عند ضغط المستخدم على زر تحديث أو سحب للتحديث)
  /// مختلف عن fetchAds لأنه:
  /// 1. ما بيغيرش الحالة لـ loading (الداتا الحالية تفضل ظاهرة)
  /// 2. بيستخدم _isRefreshing عشان الـ UI يعرض مؤشر صغير
  Future<void> refresh() async {
    // لو بالفعل في تحديث، ما نعملش حاجة
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      // جلب البيانات الجديدة
      final response = await _service.fetchAds();
      // فلترة الإعلانات غير النشطة (isActive: false)
      _ads = response.data.where((ad) => ad.isActive).toList();
      _sortAdsByPosition();

      // حفظ البيانات الجديدة في الكاش
      await _saveCache();

      _status = AdStatus.loaded;
      _errorMessage = '';
    } catch (e) {
      // فشل التحديث اليدوي - نحتفظ بالبيانات الحالية
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      // إنهاء حالة التحديث سواء نجح أو فشل
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // ============================================================
  // دوال الكاش (shared_preferences)
  // ============================================================

  /// تحميل الإعلانات المحفوظة من shared_preferences
  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_cacheKey);

      if (jsonString != null && jsonString.isNotEmpty) {
        // تحويل النص المحفوظ إلى قائمة إعلانات
        final List<dynamic> jsonList = json.decode(jsonString);
        // فلترة غير النشطة عند تحميل الكاش أيضاً
        _ads = jsonList
            .map((item) => Ad.fromJson(item as Map<String, dynamic>))
            .where((ad) => ad.isActive)
            .toList();

        // ترتيبها حسب الـ position
        _sortAdsByPosition();
      }
    } catch (e) {
      // خطأ في قراءة الكاش - نبدأ من الصفر
      _ads = [];
      debugPrint('خطأ في تحميل كاش الإعلانات: $e');
    }
  }

  /// حفظ الإعلانات الحالية في shared_preferences
  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // تحويل قائمة الإعلانات إلى JSON وحفظها
      final jsonList = _ads.map((ad) => ad.toJson()).toList();
      await prefs.setString(_cacheKey, json.encode(jsonList));
    } catch (e) {
      // تجاهل أخطاء الحفظ - ليست حرجة
      debugPrint('خطأ في حفظ كاش الإعلانات: $e');
    }
  }

  // ============================================================
  // دوال مساعدة
  // ============================================================

  /// ترتيب الإعلانات حسب الـ position تصاعدياً (1، 2، 3، ...)
  void _sortAdsByPosition() {
    _ads.sort((a, b) => a.position.compareTo(b.position));
  }
}
