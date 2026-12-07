import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/body_part_model.dart';
import '../models/disease_model.dart';
import '../diagnosis/models/symptom_category_model.dart';
import '../diagnosis/models/symptom_weight_model.dart';
import '../diagnosis/models/pre_question_model.dart';
import '../diagnosis/models/differential_model.dart';
import '../diagnosis/models/confirmation_check_model.dart';
import '../diagnosis/models/severity_triage_model.dart';

class JsonLoader {
  // كاش للبيانات المحملة
  static final Map<String, BodyPartModel> _cache = {};
  static List<Map<String, dynamic>>? _indexCache;
  // كاش للأمراض المحملة من data_diseases
  static final Map<String, DiseaseModel> _diseaseCache = {};

  // كاش لأعراض الأعضاء (Layer 1)
  static List<Map<String, dynamic>>? _symptomsIndexCache;
  static final Map<String, BodyPartModel> _symptomsCache = {};

  // كاش نظام التشخيص الجديد (data_diagnosis)
  static List<SymptomCategoryModel>? _symptomCategoriesCache;
  static List<SymptomWeightModel>? _symptomWeightsCache;
  static List<PreQuestionModel>? _preQuestionsCache;
  static List<DifferentialDiagnosisModel>? _differentialCache;
  static List<DiseaseConfirmationModel>? _confirmationChecksCache;
  static SeverityTriageModel? _severityTriageCache;

  // قائمة الأنظمة (الأجهزة) في data_diseases
  static const List<String> _diseaseSystems = [
    'respiratory',
    'digestive',
    'nervous',
    'skeletal',
    'skin_feathers',
    'reproductive',
    'immune',
    'nutritional_metabolic',
  ];

  // تحميل ملف الفهرس
  static Future<List<Map<String, dynamic>>> loadIndex() async {
    if (_indexCache != null) {
      return _indexCache!;
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/index.json',
      );
      final List<dynamic> jsonData = json.decode(jsonString);
      _indexCache = jsonData.cast<Map<String, dynamic>>();
      return _indexCache!;
    } catch (e) {
      throw Exception('خطأ في تحميل الفهرس: $e');
    }
  }

  // تحميل بيانات جزء معين
  static Future<BodyPartModel> loadPart(String partIdOrFile) async {
    if (_cache.containsKey(partIdOrFile)) {
      return _cache[partIdOrFile]!;
    }

    try {
      final index = await loadIndex();
      String filePath = partIdOrFile;

      if (!partIdOrFile.contains('.json')) {
        final partInfo = index.firstWhere(
          (item) => item['id'] == partIdOrFile,
          orElse: () => throw Exception('الجزء غير موجود: $partIdOrFile'),
        );
        filePath = partInfo['file'];
      }

      final String jsonString = await rootBundle.loadString(filePath);
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      if (jsonData['sub_parts'] != null) {
        final List<BodyPartModel> subParts = await loadSubParts(jsonData['sub_parts']);
        jsonData['sub_parts'] = subParts.map((part) => part.toJson()).toList();
      }

      final bodyPart = BodyPartModel.fromJson(jsonData);
      _cache[partIdOrFile] = bodyPart;

      return bodyPart;
    } catch (e) {
      throw Exception('خطأ في تحميل بيانات الجزء: $e');
    }
  }

  // تحميل الأجزاء الفرعية
  static Future<List<BodyPartModel>> loadSubParts(List<dynamic> subPartsData) async {
    final List<BodyPartModel> subParts = [];
    
    for (int i = 0; i < subPartsData.length; i++) {
      final subPartInfo = subPartsData[i];
      try {
        final String filePath = subPartInfo['file'];
        final String jsonString = await rootBundle.loadString(filePath);
        final Map<String, dynamic> jsonData = json.decode(jsonString);
        
        if (jsonData['sub_parts'] != null) {
          final List<BodyPartModel> nestedSubParts = await loadSubParts(jsonData['sub_parts']);
          jsonData['sub_parts'] = nestedSubParts.map((part) => part.toJson()).toList();
        }
        
        final bodyPart = BodyPartModel.fromJson(jsonData);
        subParts.add(bodyPart);
        _cache[bodyPart.id] = bodyPart;
      } catch (e) {
        final subPartId = subPartInfo['id'] ?? 'غير محدد';
        throw Exception('خطأ في تحميل الجزء الفرعي: $subPartId - $e');
      }
    }
    
    return subParts;
  }


  // ─────────────────────────────────────────────
  // دوال تحميل الأمراض من data_diseases
  // ─────────────────────────────────────────────

  /// تحميل مرض واحد بالـ ID من ملفات data_diseases
  static Future<DiseaseModel?> loadDiseaseFromFiles(String diseaseId) async {
    if (_diseaseCache.containsKey(diseaseId)) {
      return _diseaseCache[diseaseId];
    }

    for (final system in _diseaseSystems) {
      try {
        final String jsonString = await rootBundle.loadString(
          'assets/data_diseases/$system/$diseaseId.json',
        );
        final Map<String, dynamic> jsonData = json.decode(jsonString);
        final disease = DiseaseModel.fromJson(jsonData);
        _diseaseCache[diseaseId] = disease;
        return disease;
      } catch (_) {
        continue;
      }
    }
    
    return null;
  }

  /// تحميل عدة أمراض من IDs
  static Future<List<DiseaseModel>> loadDiseasesForIds(List<String> diseaseIds) async {
    final List<DiseaseModel> diseases = [];
    
    for (final id in diseaseIds) {
      final disease = await loadDiseaseFromFiles(id);
      if (disease != null) {
        diseases.add(disease);
      }
    }
    
    return diseases;
  }

  /// تحميل جميع الأمراض من registry files في data_diseases
  static Future<List<DiseaseModel>> loadAllDiseases() async {
    final List<DiseaseModel> allDiseases = [];
    
    try {
      for (final system in _diseaseSystems) {
        try {
          final String registryString = await rootBundle.loadString(
            'assets/data_diseases/$system/$system.json',
          );
          final Map<String, dynamic> registryData = json.decode(registryString);
          final List<dynamic> diseaseEntries = registryData['diseases'] ?? [];
          
          for (final entry in diseaseEntries) {
            final String diseaseFile = entry['file'] ?? '';
            final String diseaseId = entry['id'] ?? '';
            
            if (diseaseFile.isEmpty) continue;
            
            try {
              if (_diseaseCache.containsKey(diseaseId)) {
                allDiseases.add(_diseaseCache[diseaseId]!);
                continue;
              }
              
              final String jsonString = await rootBundle.loadString(
                'assets/data_diseases/$system/$diseaseFile',
              );
              final Map<String, dynamic> jsonData = json.decode(jsonString);
              final disease = DiseaseModel.fromJson(jsonData);
              _diseaseCache[diseaseId] = disease;
              allDiseases.add(disease);
            } catch (e) {
              print('خطأ في تحميل مرض $diseaseFile: $e');
            }
          }
        } catch (e) {
          print('خطأ في تحميل registry $system: $e');
        }
      }
      
      return allDiseases;
    } catch (e) {
      throw Exception('خطأ في تحميل جميع الأمراض: $e');
    }
  }

  // دوال تحميل الأعراض من data_symptoms (الطبقة الجديدة)
  // ─────────────────────────────────────────────────────

  /// تحميل فهرس الأعراض الجديد من data_symptoms/index.json
  static Future<List<Map<String, dynamic>>> loadSymptomsIndex() async {
    // إرجاع الكاش إذا موجود
    if (_symptomsIndexCache != null) {
      return _symptomsIndexCache!;
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data_symptoms/index.json',
      );
      final List<dynamic> jsonData = json.decode(jsonString);
      _symptomsIndexCache = jsonData.cast<Map<String, dynamic>>();
      return _symptomsIndexCache!;
    } catch (e) {
      // في حالة عدم وجود الملف الجديد - نرجع للفهرس القديم
      print('⚠️ لم يتم العثور على فهرس data_symptoms، سيتم استخدام الفهرس القديم: $e');
      return loadIndex();
    }
  }

  /// تحميل بيانات عضو من data_symptoms
  /// يدعم تحميل ملف العضو الرئيسي (مثل head.json) أو الفرعي (مثل head/eye.json)
  static Future<BodyPartModel> loadSymptomPart(String partIdOrFile) async {
    // التحقق من الكاش أولاً
    if (_symptomsCache.containsKey(partIdOrFile)) {
      return _symptomsCache[partIdOrFile]!;
    }

    try {
      final index = await loadSymptomsIndex();
      String filePath = partIdOrFile;

      // إذا تم تمرير ID بدلاً من مسار الملف
      if (!partIdOrFile.contains('.json')) {
        final partInfo = index.firstWhere(
          (item) => item['id'] == partIdOrFile,
          orElse: () => throw Exception('العضو غير موجود في data_symptoms: $partIdOrFile'),
        );
        filePath = partInfo['file'];
      }

      final String jsonString = await rootBundle.loadString(filePath);
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // تحميل الأجزاء الفرعية إن وجدت
      if (jsonData['sub_parts'] != null) {
        final List<BodyPartModel> subParts = await _loadSymptomSubParts(jsonData['sub_parts']);
        jsonData['sub_parts'] = subParts.map((part) => part.toJson()).toList();
      }

      final bodyPart = BodyPartModel.fromJson(jsonData);
      _symptomsCache[partIdOrFile] = bodyPart;

      return bodyPart;
    } catch (e) {
      // في حالة الفشل - نحاول من المسار القديم كخطة بديلة
      print('⚠️ فشل تحميل من data_symptoms، محاولة من data/ القديم: $e');
      return loadPart(partIdOrFile);
    }
  }

  /// تحميل الأجزاء الفرعية من data_symptoms
  static Future<List<BodyPartModel>> _loadSymptomSubParts(List<dynamic> subPartsData) async {
    final List<BodyPartModel> subParts = [];

    for (final subPartInfo in subPartsData) {
      try {
        final String filePath = subPartInfo['file'];
        final String jsonString = await rootBundle.loadString(filePath);
        final Map<String, dynamic> jsonData = json.decode(jsonString);

        // تحميل أجزاء فرعية متداخلة
        if (jsonData['sub_parts'] != null) {
          final nested = await _loadSymptomSubParts(jsonData['sub_parts']);
          jsonData['sub_parts'] = nested.map((part) => part.toJson()).toList();
        }

        final bodyPart = BodyPartModel.fromJson(jsonData);
        subParts.add(bodyPart);
        _symptomsCache[bodyPart.id] = bodyPart;
      } catch (e) {
        final subPartId = subPartInfo['id'] ?? 'غير محدد';
        print('⚠️ خطأ في تحميل الجزء الفرعي من data_symptoms: $subPartId - $e');
      }
    }

    return subParts;
  }

  /// تحميل التفاصيل الكاملة لمرض باستخدام disease_id
  /// هذه الدالة تربط بين طبقة الأعراض (data_symptoms) وطبقة الأمراض (data_diseases)
  static Future<DiseaseModel?> loadFullDiseaseDetails(String diseaseId) async {
    // البحث في الكاش أولاً
    if (_diseaseCache.containsKey(diseaseId)) {
      return _diseaseCache[diseaseId];
    }

    // البحث في جميع أنظمة الأمراض
    return await loadDiseaseFromFiles(diseaseId);
  }

  // ─────────────────────────────────────────────
  // دوال تحميل نظام التشخيص الجديد (data_diagnosis)
  // ─────────────────────────────────────────────

  static Future<List<SymptomCategoryModel>> loadSymptomCategories() async {
    if (_symptomCategoriesCache != null) return _symptomCategoriesCache!;
    try {
      final String jsonString = await rootBundle.loadString('assets/data_diagnosis/symptom_categories.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> categoriesData = jsonData['categories'] ?? [];
      _symptomCategoriesCache = categoriesData.map((e) => SymptomCategoryModel.fromJson(e)).toList();
      _symptomCategoriesCache!.sort((a, b) => a.priority.compareTo(b.priority));
      return _symptomCategoriesCache!;
    } catch (e) {
      print('خطأ في تحميل تصنيفات الأعراض: $e');
      return [];
    }
  }

  static Future<List<PreQuestionModel>> loadPreQuestions() async {
    if (_preQuestionsCache != null) return _preQuestionsCache!;
    try {
      final String jsonString = await rootBundle.loadString('assets/data_diagnosis/pre_questions.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> questionsData = jsonData['questions'] ?? [];
      _preQuestionsCache = questionsData.map((e) => PreQuestionModel.fromJson(e)).toList();
      _preQuestionsCache!.sort((a, b) => a.order.compareTo(b.order));
      return _preQuestionsCache!;
    } catch (e) {
      print('خطأ في تحميل الأسئلة الأولية: $e');
      return [];
    }
  }

  static Future<List<SymptomWeightModel>> loadAllSymptomWeights() async {
    if (_symptomWeightsCache != null) return _symptomWeightsCache!;
    try {
      final List<String> files = [
        'diarrhea.json',
        'general.json',
        'leg_movement.json',
        'mortality.json',
        'nervous.json',
        'reproductive.json',
        'respiratory.json',
        'skin_feathers.json',
      ];
      
      List<SymptomWeightModel> allSymptoms = [];
      
      for (final file in files) {
        try {
          final String jsonString = await rootBundle.loadString('assets/data_diagnosis/symptom_groups/$file');
          final Map<String, dynamic> jsonData = json.decode(jsonString);
          final List<dynamic> symptomsData = jsonData['symptoms'] ?? [];
          allSymptoms.addAll(symptomsData.map((e) => SymptomWeightModel.fromJson(e)).toList());
        } catch (e) {
          print('خطأ في تحميل مجموعة أعراض $file: $e');
        }
      }
      
      _symptomWeightsCache = allSymptoms;
      return _symptomWeightsCache!;
    } catch (e) {
      print('خطأ عام في تحميل أوزان الأعراض: $e');
      return [];
    }
  }

  static Future<List<DifferentialDiagnosisModel>> loadDifferentialDiagnosis() async {
    if (_differentialCache != null) return _differentialCache!;
    try {
      final String jsonString = await rootBundle.loadString('assets/data_diagnosis/differential_diagnosis.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> diffData = jsonData['differentials'] ?? [];

      if (diffData.isNotEmpty) {
        _differentialCache = diffData.map((e) => DifferentialDiagnosisModel.fromJson(e)).toList();
        return _differentialCache!;
      }

      final List<dynamic> groupsData = jsonData['groups'] ?? [];
      if (groupsData.isNotEmpty) {
        _differentialCache = await _buildDifferentialsFromGroups(groupsData);
        return _differentialCache!;
      }

      _differentialCache = [];
      return _differentialCache!;
    } catch (e) {
      print('خطأ في تحميل التشخيص التفريقي: $e');
      return [];
    }
  }

  static Future<List<DifferentialDiagnosisModel>> _buildDifferentialsFromGroups(
    List<dynamic> groupsData,
  ) async {
    final Map<String, List<SimilarDiseaseModel>> diseaseMap = {};
    final diseaseNames = <String, String>{};

    try {
      final allDiseases = await loadAllDiseases();
      for (final disease in allDiseases) {
        final id = disease.diseaseId ?? disease.id;
        if (id.isNotEmpty) {
          diseaseNames[id] = disease.name;
        }
      }
    } catch (_) {
      // لو تحميل أسماء الأمراض فشل، نكمل بالمعرفات حتى لا يتعطل التشخيص.
    }

    for (final rawGroup in groupsData) {
      if (rawGroup is! Map<String, dynamic>) continue;

      final title = rawGroup['title'] as String? ?? '';
      final confusion = rawGroup['main_confusion'] as String? ?? '';
      final differentiators = rawGroup['differentiators'] as List<dynamic>? ?? [];

      for (final rawRule in differentiators) {
        if (rawRule is! Map<String, dynamic>) continue;

        final preferredId = rawRule['prefer'] as String? ?? '';
        final againstIds = (rawRule['against'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .where((id) => id.isNotEmpty)
                .toList() ??
            [];
        final ifPresent = rawRule['if_present'] as String? ?? '';

        if (preferredId.isEmpty || againstIds.isEmpty) continue;

        for (final againstId in againstIds) {
          diseaseMap.putIfAbsent(preferredId, () => []);
          diseaseMap[preferredId]!.add(
            SimilarDiseaseModel(
              diseaseId: againstId,
              diseaseName: diseaseNames[againstId] ?? againstId,
              similarity: title.isNotEmpty ? title : confusion,
              keyDifferences: [
                ifPresent.isNotEmpty
                    ? ifPresent
                    : 'علامة فارقة تساعد على ترجيح ${diseaseNames[preferredId] ?? preferredId}.',
              ],
              confirmatoryCheck: ifPresent,
            ),
          );

          diseaseMap.putIfAbsent(againstId, () => []);
          diseaseMap[againstId]!.add(
            SimilarDiseaseModel(
              diseaseId: preferredId,
              diseaseName: diseaseNames[preferredId] ?? preferredId,
              similarity: title.isNotEmpty ? title : confusion,
              keyDifferences: [
                ifPresent.isNotEmpty
                    ? 'وجود هذه العلامة يرجح ${diseaseNames[preferredId] ?? preferredId}: $ifPresent'
                    : 'وجود العلامة الفارقة يرجح ${diseaseNames[preferredId] ?? preferredId}.',
              ],
              confirmatoryCheck: ifPresent,
            ),
          );
        }
      }
    }

    return diseaseMap.entries
        .map(
          (entry) => DifferentialDiagnosisModel(
            diseaseId: entry.key,
            similarDiseases: entry.value,
          ),
        )
        .toList();
  }

  static Future<List<DiseaseConfirmationModel>> loadConfirmationChecks() async {
    if (_confirmationChecksCache != null) return _confirmationChecksCache!;
    try {
      final String jsonString = await rootBundle.loadString('assets/data_diagnosis/confirmation_checks.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> checksData = jsonData['checks'] ?? [];
      _confirmationChecksCache = checksData.map((e) => DiseaseConfirmationModel.fromJson(e)).toList();
      return _confirmationChecksCache!;
    } catch (e) {
      print('خطأ في تحميل الفحوصات التأكيدية: $e');
      return [];
    }
  }

  static Future<SeverityTriageModel?> loadSeverityTriage() async {
    if (_severityTriageCache != null) return _severityTriageCache;
    try {
      final String jsonString = await rootBundle.loadString('assets/data_diagnosis/severity_triage.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      _severityTriageCache = SeverityTriageModel.fromJson(jsonData);
      return _severityTriageCache;
    } catch (e) {
      print('Error loading severity triage: $e');
      return null;
    }
  }

  // مسح الكاش
  static void clearCache() {
    _cache.clear();
    _indexCache = null;
    _diseaseCache.clear();
    _symptomsIndexCache = null;
    _symptomsCache.clear();
    _symptomCategoriesCache = null;
    _symptomWeightsCache = null;
    _preQuestionsCache = null;
    _differentialCache = null;
    _confirmationChecksCache = null;
    _severityTriageCache = null;
  }

  // التحقق من وجود جزء في الكاش
  static bool isPartCached(String partId) {
    return _cache.containsKey(partId) || _symptomsCache.containsKey(partId);
  }
}
