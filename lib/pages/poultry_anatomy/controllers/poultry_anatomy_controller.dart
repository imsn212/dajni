import 'package:flutter/material.dart';
import '../utils/symptoms_service.dart';
import '../models/body_part_model.dart';

/// الكنترول المسؤول عن إدارة الأجزاء التشريحية في الصفحة الرئيسية للتشريح
/// يعتمد حصراً على SymptomsService لتحميل بيانات الأعراض (data_symptoms)
class PoultryAnatomyController extends ChangeNotifier {
  // حالة التطبيق
  BodyPartModel? _currentPart;
  bool _overlayVisible = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  BodyPartModel? get currentPart => _currentPart;
  bool get overlayVisible => _overlayVisible;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // اختيار جزء من الجسم
  Future<void> selectPart(String partId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // تحميل البيانات من data_symptoms عبر SymptomsService
      // السيرفس يتعامل داخلياً مع الكاش لضمان عدم تكرار التحميل
      _currentPart = await SymptomsService.loadPart(partId);
      _overlayVisible = true;
    } catch (e) {
      _errorMessage = 'خطأ في تحميل بيانات الجزء التشريحي: ${e.toString()}';
      _overlayVisible = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إغلاق الـ overlay
  void closeOverlay() {
    _overlayVisible = false;
    _currentPart = null;
    _errorMessage = null;
    notifyListeners();
  }

  // إعادة المحاولة عند الفشل
  Future<void> retry(String partId) async {
    await selectPart(partId);
  }

  // مسح الكاش بالكامل
  void clearCache() {
    SymptomsService.clearCache();
    _currentPart = null;
    _errorMessage = null;
    notifyListeners();
  }
}
