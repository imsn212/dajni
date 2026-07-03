// ═══════════════════════════════════════════════════════════════
// BodyPartModel - نموذج الجزء التشريحي
// ═══════════════════════════════════════════════════════════════
// تم تعديله ليستخدم SymptomEntryModel بدلاً من DiseaseModel
// الأمراض هنا هي بيانات خفيفة من data_symptoms فقط
// لعرض التفاصيل الكاملة، استخدم diseaseId مع DiseasesService
// ═══════════════════════════════════════════════════════════════

import 'image_model.dart';
import 'symptom_entry_model.dart';

class BodyPartModel {
  // معرّف الجزء التشريحي (مثل: eye, lung, liver)
  final String id;

  // اسم الجزء بالعربية
  final String label;

  // وصف موجز للجزء
  final String? description;

  // صور الجزء الطبيعي (مرجعية)
  final List<ImageModel> normalImages;

  // قائمة الأمراض المرتبطة بهذا الجزء - بيانات خفيفة فقط من data_symptoms
  // لا تحتوي هذه القائمة على بيانات كاملة من data_diseases
  final List<SymptomEntryModel> diseases;

  // الأجزاء الفرعية (مثل: العين والأذن داخل الرأس)
  final List<BodyPartModel>? subParts;

  BodyPartModel({
    required this.id,
    required this.label,
    this.description,
    required this.normalImages,
    required this.diseases,
    this.subParts,
  });

  /// تحويل JSON إلى BodyPartModel
  /// يستخدم SymptomEntryModel لتحويل الأمراض - لا يوجد خلط مع DiseaseModel
  factory BodyPartModel.fromJson(Map<String, dynamic> json) {
    // تحويل صور الجزء الطبيعي
    List<ImageModel> normalImages = [];

    // التوافق مع الهيكلين القديم (normal_images) والجديد (organs)
    if (json['organs'] != null) {
      final organsList = json['organs'] as List<dynamic>;
      normalImages =
          organsList
              .map(
                (organ) => ImageModel(
                  id: organ['id'] as String? ?? '',
                  path: organ['image_path'] as String? ?? '',
                  label: organ['label'] as String?,
                ),
              )
              .toList();
    } else {
      normalImages =
          (json['normal_images'] as List<dynamic>? ?? [])
              .map((img) => ImageModel.fromJson(img as Map<String, dynamic>))
              .toList();
    }

    // تحويل قائمة الأمراض إلى SymptomEntryModel (بيانات خفيفة فقط)
    // هذه البيانات مصدرها data_symptoms - لا تُخلط مع data_diseases
    final List<SymptomEntryModel> diseases = [];
    final diseasesList = json['diseases'] as List<dynamic>? ?? [];

    for (int i = 0; i < diseasesList.length; i++) {
      final diseaseJson = diseasesList[i];
      if (diseaseJson is Map<String, dynamic>) {
        // تحويل آمن مع تجاهل الإدخالات التالفة
        try {
          diseases.add(SymptomEntryModel.fromJson(diseaseJson));
        } catch (e) {
          // تسجيل الخطأ ومتابعة التحويل دون توقف
          assert(false, '⚠️ خطأ في تحويل مدخل أعراض $i: $e');
        }
      }
    }

    // تحويل الأجزاء الفرعية بشكل متكرر
    List<BodyPartModel>? subParts;
    if (json['sub_parts'] != null) {
      final subPartsList = json['sub_parts'] as List<dynamic>;
      subParts =
          subPartsList
              .map((sp) => BodyPartModel.fromJson(sp as Map<String, dynamic>))
              .toList();
    }

    return BodyPartModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      description: json['description'] as String?,
      normalImages: normalImages,
      diseases: diseases,
      subParts: subParts,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'description': description,
    'normal_images': normalImages.map((img) => img.toJson()).toList(),
    'diseases': diseases.map((d) => d.toJson()).toList(),
    'sub_parts': subParts?.map((sp) => sp.toJson()).toList(),
  };
}
