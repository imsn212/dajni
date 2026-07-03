// ═══════════════════════════════════════════════════════════════
// DiseaseController - كنترول فلترة الأمراض في قوائم العرض
// ═══════════════════════════════════════════════════════════════
// يعمل على SymptomEntryModel (من data_symptoms) حصراً
// لا يتعامل مع DiseaseModel الكامل من data_diseases
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../models/symptom_entry_model.dart';
import '../models/body_part_model.dart';

class DiseaseController extends ChangeNotifier {
  // قائمة الأمراض المفلترة - SymptomEntryModel وليس DiseaseModel
  List<SymptomEntryModel> _filteredDiseases = [];

  // حالة التحميل
  final bool _isLoading = false;

  // Getters
  List<SymptomEntryModel> get filteredDiseases => _filteredDiseases;
  bool get isLoading => _isLoading;

  /// الحصول على الأمراض المرتبطة بجزء معين - يعيد SymptomEntryModel
  /// الفلترة تتم على أساس partId الموجود في كل SymptomEntryModel
  List<SymptomEntryModel> getDiseasesForPartIdAndNormalImage(
    BodyPartModel bodyPart,
    String normalImageId,
  ) {
    // فلترة الأمراض حسب partId - مطابقة مع id الجزء أو normalImageId
    return bodyPart.diseases.where((symptom) {
      // مطابقة مع id الجزء الرئيسي
      final matchesBodyPartId = symptom.partId == bodyPart.id;
      // مطابقة مع normalImageId كبديل
      final matchesNormalImageId = symptom.partId == normalImageId;
      // معالجة الحالة الخاصة: "lungs" vs "lung"
      final matchesLungsCase =
          (bodyPart.id == 'lungs' && symptom.partId == 'lung') ||
          (bodyPart.id == 'lung' && symptom.partId == 'lungs');

      return matchesBodyPartId || matchesNormalImageId || matchesLungsCase;
    }).toList();
  }

  /// تحديث قائمة الأمراض المفلترة - يقبل SymptomEntryModel
  void updateFilteredDiseases(List<SymptomEntryModel> diseases) {
    _filteredDiseases = diseases;
    notifyListeners();
  }

  /// مسح الفلتر
  void clearFilter() {
    _filteredDiseases = [];
    notifyListeners();
  }
}
