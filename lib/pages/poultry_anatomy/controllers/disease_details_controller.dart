// ═══════════════════════════════════════════════════════════════
// DiseaseDetailsController - كنترول التفاصيل الكاملة للأمراض
// ═══════════════════════════════════════════════════════════════
// يُستخدم هذا الكنترول فقط عند الضغط على "معلومات إضافية"
// يحمّل البيانات الكاملة من DiseasesService (data_diseases)
// منفصل تماماً عن بيانات data_symptoms
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../models/disease_model.dart';
import '../utils/diseases_service.dart';

/// حالات تحميل تفاصيل المرض
enum DiseaseLoadState {
  /// لم يبدأ التحميل بعد
  idle,

  /// جاري التحميل من data_diseases
  loading,

  /// تم التحميل بنجاح
  loaded,

  /// حدث خطأ أثناء التحميل
  error,

  /// المرض غير موجود في data_diseases (مرض بدون disease_id)
  notFound,
}

/// كنترول مخصص لتحميل التفاصيل الكاملة لمرض واحد
/// يعتمد على DiseasesService حصراً - لا يلمس data_symptoms
class DiseaseDetailsController extends ChangeNotifier {
  // ─── الحالة الداخلية ───

  DiseaseLoadState _state = DiseaseLoadState.idle;

  // البيانات الكاملة للمرض من data_diseases - قد تكون null
  DiseaseModel? _fullDisease;

  // رسالة الخطأ في حالة الفشل
  String? _errorMessage;

  // الـ ID الحالي المحمّل (لتجنب إعادة التحميل)
  String? _loadedDiseaseId;

  // ─── Getters العامة ───

  DiseaseLoadState get state => _state;

  /// البيانات الكاملة للمرض - تكون null إذا لم يكتمل التحميل
  DiseaseModel? get fullDisease => _fullDisease;

  String? get errorMessage => _errorMessage;

  /// هل التحميل جارٍ الآن؟
  bool get isLoading => _state == DiseaseLoadState.loading;

  /// هل تمت عملية التحميل بنجاح؟
  bool get isLoaded => _state == DiseaseLoadState.loaded;

  /// هل حدث خطأ؟
  bool get hasError => _state == DiseaseLoadState.error;

  /// هل المرض غير موجود في data_diseases؟
  bool get notFound => _state == DiseaseLoadState.notFound;

  // ─────────────────────────────────────────────────────
  // الدالة الرئيسية: تحميل التفاصيل الكاملة
  // ─────────────────────────────────────────────────────

  /// تحميل التفاصيل الكاملة للمرض من data_diseases باستخدام disease_id
  /// [diseaseId] يأتي من SymptomEntryModel.diseaseId
  /// إذا لم يُعثر على المرض، تُضبط الحالة على notFound - لا يوجد fallback خاطئ
  Future<void> loadDetails(String diseaseId) async {
    // تجنب إعادة التحميل للمرض ذاته
    if (_state == DiseaseLoadState.loaded &&
        _loadedDiseaseId == diseaseId &&
        _fullDisease != null) {
      return;
    }

    // تعيين حالة التحميل وإشعار الـ UI
    _state = DiseaseLoadState.loading;
    _errorMessage = null;
    _fullDisease = null;
    _loadedDiseaseId = diseaseId;
    notifyListeners();

    try {
      // طلب البيانات من DiseasesService - لا يوجد تعامل مباشر مع الملفات هنا
      final disease = await DiseasesService.getById(diseaseId);

      if (disease != null) {
        // ✅ تم العثور على المرض وتحميله بنجاح
        _fullDisease = disease;
        _state = DiseaseLoadState.loaded;
      } else {
        // ❌ المرض غير موجود في أي ملف من data_diseases
        // لا نستخدم بيانات data_symptoms كـ fallback هنا
        _state = DiseaseLoadState.notFound;
        _errorMessage = 'لا تتوفر تفاصيل إضافية لهذا المرض (ID: $diseaseId)';
      }
    } catch (e) {
      // ❌ خطأ غير متوقع أثناء التحميل
      _state = DiseaseLoadState.error;
      _errorMessage = 'فشل تحميل تفاصيل المرض: ${e.toString()}';
    }

    notifyListeners();
  }

  // ─────────────────────────────────────────────────────
  // دوال المساعدة
  // ─────────────────────────────────────────────────────

  /// إعادة المحاولة بعد الخطأ
  Future<void> retry() async {
    if (_loadedDiseaseId != null) {
      // إعادة التعيين لضمان إعادة التحميل
      _state = DiseaseLoadState.idle;
      await loadDetails(_loadedDiseaseId!);
    }
  }

  /// إعادة تعيين الكنترول (عند إغلاق الصفحة مثلاً)
  void reset() {
    _state = DiseaseLoadState.idle;
    _fullDisease = null;
    _errorMessage = null;
    _loadedDiseaseId = null;
    notifyListeners();
  }
}
