import '../models/symptom_model.dart';
import '../../models/disease_model.dart';
import '../models/diagnosis_result.dart';
import '../models/symptom_weight_model.dart';
import '../models/pre_question_model.dart';
import '../models/differential_model.dart';
import '../models/severity_triage_model.dart';

class DiagnosisUtils {
  // استخراج الأعراض الفريدة من قائمة الأمراض
  static List<SymptomModel> extractUniqueSymptoms(List<DiseaseModel> diseases) {
    final Set<String> uniqueSymptoms = {};

    for (final disease in diseases) {
      for (final symptom in disease.symptoms) {
        uniqueSymptoms.add(symptom.trim());
      }
    }

    return uniqueSymptoms.map((symptom) => SymptomModel(name: symptom)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  // مطابقة الأعراض المختارة مع الأمراض
  static List<DiagnosisResult> matchSymptomsWithDiseases(
    List<String> selectedSymptoms,
    List<DiseaseModel> diseases,
  ) {
    final List<DiagnosisResult> results = [];

    for (final disease in diseases) {
      final matchingSymptoms = selectedSymptoms
          .where((symptom) => disease.symptoms.contains(symptom))
          .length;

      if (matchingSymptoms > 0) {
        final matchPercentage =
            (matchingSymptoms / disease.symptoms.length) * 100;

        results.add(
          DiagnosisResult(
            disease: disease,
            matchingSymptoms: matchingSymptoms,
            matchPercentage: matchPercentage,
          ),
        );
      }
    }

    // ترتيب النتائج حسب عدد الأعراض المطابقة ثم النسبة المئوية
    results.sort((a, b) {
      final symptomsComparison = b.matchingSymptoms.compareTo(
        a.matchingSymptoms,
      );
      if (symptomsComparison != 0) return symptomsComparison;
      return b.matchPercentage.compareTo(a.matchPercentage);
    });

    return results;
  }

  // ─────────────────────────────────────────────────────
  // الخوارزمية الذكية الجديدة (Diagnosis V2)
  // ─────────────────────────────────────────────────────
  static List<DiagnosisResult> calculateSmartDiagnosis({
    required List<SymptomWeightModel> selectedSymptoms,
    required List<PreQuestionModel> preQuestions,
    required List<DiseaseModel> allDiseases,
    required List<DifferentialDiagnosisModel> differentials,
  }) {
    if (selectedSymptoms.isEmpty) return [];

    // 1. حساب النقاط الأولية لكل مرض
    Map<String, double> diseaseScores = {};
    Map<String, List<SymptomWeightModel>> diseaseMatchedSymptoms = {};

    for (var symptom in selectedSymptoms) {
      for (var diseaseLink in symptom.diseases) {
        final dId = diseaseLink.diseaseId;
        final score = symptom.baseWeight * diseaseLink.strength;
        
        diseaseScores[dId] = (diseaseScores[dId] ?? 0.0) + score;
        
        if (!diseaseMatchedSymptoms.containsKey(dId)) {
          diseaseMatchedSymptoms[dId] = [];
        }
        diseaseMatchedSymptoms[dId]!.add(symptom);
      }
    }

    // حساب الحد الأقصى للنقاط لكل مرض (لو اختار كل أعراضه)
    // لتجنب التعقيد، نعتبر الحد الأقصى هو مجموع أعلى 5-7 أعراض للمرض
    // أو ببساطة نقارن بالنسبة للأعراض المختارة

    // 2. تطبيق تأثير إجابات الأسئلة الأولية (Boosts / Penalties)
    Map<String, double> boosts = {};
    Map<String, double> penalties = {};
    Map<String, double> symptomGroupBoosts = {};

    for (var question in preQuestions) {
      for (final option in _selectedOptionsForQuestion(question)) {
        for (var b in option.boostDiseases) {
          boosts[b.diseaseId] = (boosts[b.diseaseId] ?? 0.0) + b.boost;
        }
        for (var p in option.lowerDiseases) {
          penalties[p.diseaseId] = (penalties[p.diseaseId] ?? 0.0) + p.penalty;
        }
        for (var g in option.boostSymptomGroups) {
          final groupId = _normalizeSymptomGroupId(g.groupId);
          symptomGroupBoosts[groupId] = (symptomGroupBoosts[groupId] ?? 0.0) + g.boost;
        }
      }
    }

    for (var symptom in selectedSymptoms) {
      final groupId = _normalizeSymptomGroupId(symptom.category);
      final groupBoost = symptomGroupBoosts[groupId] ?? 0.0;
      if (groupBoost <= 0) continue;

      for (var diseaseLink in symptom.diseases) {
        final dId = diseaseLink.diseaseId;
        final extraScore = symptom.baseWeight * diseaseLink.strength * groupBoost;
        diseaseScores[dId] = (diseaseScores[dId] ?? 0.0) + extraScore;
      }
    }

    List<DiagnosisResult> finalResults = [];

    // 3. تجميع النتائج وحساب نسبة الثقة
    for (var entry in diseaseScores.entries) {
      final diseaseId = entry.key;
      final baseScore = entry.value;
      
      // نبحث عن الموديل الكامل للمرض
      final diseaseModel = allDiseases.firstWhere(
        (d) => d.diseaseId == diseaseId || d.id == diseaseId,
        orElse: () => DiseaseModel(id: diseaseId, name: 'غير معروف', description: ''),
      );

      if (diseaseModel.name == 'غير معروف') continue;

      // تطبيق المعادلة
      double finalScore = baseScore;
      
      // إضافة نسبة Boost (مثلا boost 0.2 يعني زيادة 20%)
      if (boosts.containsKey(diseaseId)) {
        finalScore += finalScore * boosts[diseaseId]!;
      }
      
      // خصم نسبة Penalty (مثلا penalty -0.2 يعني خصم 20%)
      if (penalties.containsKey(diseaseId)) {
        finalScore += finalScore * penalties[diseaseId]!; // Penalty is negative
      }

      // تحويل النتيجة لنسبة مئوية من 0 لـ 100
      // نعتبر أن أقصى نقاط لمرض من اختيار 4 أعراض مميزة هي حوالي 4 * 8 * 8 = 256
      // ده تقريب للنسبة
      double confidence = (finalScore / 200.0) * 100;
      if (confidence > 98.0) confidence = 98.0; // Never 100% just from symptoms

      if (confidence > 15.0) { // تجاهل النسب الضعيفة جداً
        
        // جلب التشخيص التفريقي
        DifferentialDiagnosisModel? diffModel;
        try {
          diffModel = differentials.firstWhere((d) => d.diseaseId == diseaseId);
        } catch (_) {}

        finalResults.add(DiagnosisResult(
          disease: diseaseModel,
          confidenceScore: confidence,
          matchPercentage: confidence, // For backwards compat
          matchingSymptoms: diseaseMatchedSymptoms[diseaseId]!.length,
          matchedWeightedSymptoms: diseaseMatchedSymptoms[diseaseId]!,
          differentialDiagnosis: diffModel,
        ));
      }
    }

    // 4. ترتيب تنازلي
    finalResults.sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));

    return finalResults;
  }

  static List<PreQuestionOptionModel> _selectedOptionsForQuestion(
    PreQuestionModel question,
  ) {
    final selectedIds = <String>{
      if (question.selectedOptionId != null) question.selectedOptionId!,
      ...question.selectedOptionIds,
    };

    if (selectedIds.isEmpty) return [];
    return question.options.where((option) => selectedIds.contains(option.id)).toList();
  }

  static String _normalizeSymptomGroupId(String groupId) {
    switch (groupId) {
      case 'diarrhea':
        return 'droppings';
      case 'leg_movement':
        return 'movement';
      default:
        return groupId;
    }
  }

  static SeverityAssessment? calculateSeverityAssessment({
    required List<SymptomWeightModel> selectedSymptoms,
    required List<PreQuestionModel> preQuestions,
    required List<DiagnosisResult> results,
    required SeverityTriageModel? triage,
  }) {
    if (triage == null || triage.levels.isEmpty) return null;

    int score = results.isEmpty
        ? 0
        : (results.first.confidenceScore * 0.35).round().clamp(0, 35).toInt();

    final selectedCategories = selectedSymptoms
        .map((symptom) => _normalizeSymptomGroupId(symptom.category))
        .toSet();

    if (selectedCategories.contains('mortality')) score += 22;
    if (selectedCategories.contains('nervous')) score += 16;
    if (selectedCategories.contains('respiratory')) score += 10;
    if (selectedCategories.contains('droppings')) score += 8;
    if (selectedCategories.contains('movement')) score += 6;
    if (selectedCategories.contains('skin_feathers')) score += 6;

    for (final question in preQuestions) {
      for (final option in _selectedOptionsForQuestion(question)) {
        if (question.id == 'mortality_level') {
          if (option.id == 'sudden') score += 28;
          if (option.id == 'high') score += 22;
          if (option.id == 'medium') score += 12;
        }
        if (question.id == 'onset_speed' && option.id == 'hours') score += 16;
        if (question.id == 'main_problem' && option.id == 'mortality') score += 12;
        if (question.id == 'environment_trigger') {
          if (option.id == 'heat' ||
              option.id == 'feed_change_or_bad_feed' ||
              option.id == 'water_problem') {
            score += 8;
          }
        }
      }
    }

    final resultDiseaseIds = results
        .take(5)
        .map((result) => result.disease.diseaseId ?? result.disease.id)
        .toSet();

    final matchedRules = <TriageRuleModel>[];
    for (final rule in triage.rules) {
      final hasProbableDisease = rule.probableDiseases.any(resultDiseaseIds.contains);
      final hasRelevantCategory = _ruleMatchesSelectedCategories(
        rule.id,
        selectedCategories,
      );

      if (hasProbableDisease && hasRelevantCategory) {
        matchedRules.add(rule);
        score += (rule.severityBoost * 0.35).round();
      }
    }

    score = score.clamp(0, 100).toInt();
    final level = triage.levelForScore(score);
    if (level == null) return null;

    return SeverityAssessment(
      score: score,
      level: level,
      displayRule: triage.displayForLevel(level.id),
      matchedRules: matchedRules.take(3).toList(),
    );
  }

  static bool _ruleMatchesSelectedCategories(
    String ruleId,
    Set<String> selectedCategories,
  ) {
    if (ruleId.contains('mortality')) {
      return selectedCategories.contains('mortality');
    }
    if (ruleId.contains('nervous')) {
      return selectedCategories.contains('nervous');
    }
    if (ruleId.contains('diarrhea') || ruleId.contains('intestinal')) {
      return selectedCategories.contains('droppings');
    }
    if (ruleId.contains('gasping') || ruleId.contains('trachea')) {
      return selectedCategories.contains('respiratory');
    }
    if (ruleId.contains('lameness') || ruleId.contains('joint')) {
      return selectedCategories.contains('movement');
    }
    if (ruleId.contains('skin')) {
      return selectedCategories.contains('skin_feathers');
    }
    return selectedCategories.isNotEmpty;
  }

  // خريطة ترجمة الأنظمة المحدثة مع الدمج
  static const Map<String, String> systemTranslations = {
    'respiratory_nervous': 'أعراض تنفسية وعصبية',
    'digestive': 'أعراض الجهاز الهضمي',
    'droppings': 'أعراض الزرق',
    'malnutrition': 'أعراض سوء التغذية',
    'circulatory': 'أعراض الجهاز الدوري',
    'skeletal': 'أعراض الجهاز الهيكلي',
    'integumentary': 'أعراض الجلد والريش',
    'reproductive': 'أعراض الجهاز التناسلي',
    'urinary': 'أعراض الجهاز البولي',
    'metabolic': 'أعراض التمثيل الغذائي',
    'immune': 'أعراض الجهاز المناعي',
    'all_symptoms': 'الأعراض الظاهرية',
  };

  // خريطة لتحويل الأنظمة القديمة للجديدة
  static const Map<String, String> systemMapping = {
    'respiratory': 'respiratory_nervous',
    'nervous': 'respiratory_nervous',
    'digestive': 'digestive',
    'droppings': 'droppings',
    'malnutrition': 'malnutrition',
    'circulatory': 'circulatory',
    'skeletal': 'skeletal',
    'integumentary': 'integumentary',
    'skin_feathers': 'integumentary',
    'reproductive': 'reproductive',
    'urinary': 'urinary',
    'metabolic': 'metabolic',
    'nutritional_metabolic': 'metabolic',
    'immune': 'immune',
  };

  // استخراج المفتاح الإنجليزي من القيمة ثنائية اللغة
  static String extractSystemKey(String bilingualSystem) {
    if (bilingualSystem.contains(' - ')) {
      return bilingualSystem.split(' - ')[0].trim();
    }
    return bilingualSystem;
  }

  // الحصول على الترجمة العربية للنظام
  static String getSystemInArabic(String systemKey) {
    return systemTranslations[systemKey] ?? systemKey;
  }

  // الحصول على النص ثنائي اللغة للنظام
  static String getBilingualSystemText(String systemKey) {
    final arabic = getSystemInArabic(systemKey);
    return '$systemKey - $arabic';
  }

  // استخراج الأنظمة الفريدة من الأمراض مع الدمج
  static List<String> extractUniqueSystems(List<DiseaseModel> diseases) {
    final Set<String> mappedSystems = {};

    for (final disease in diseases) {
      if (disease.section != null && disease.section!.isNotEmpty) {
        final systemKey = extractSystemKey(disease.section!);
        final mappedSystem = systemMapping[systemKey];
        if (mappedSystem != null) {
          mappedSystems.add(mappedSystem);
        }
      }
    }

    // إضافة نظام "أعراض أخرى" دائماً
    mappedSystems.add('all_symptoms');

    // ترتيب مخصص حسب الطلب
    final customOrder = [
      'digestive',
      'respiratory_nervous', 
      'malnutrition',
      'droppings',
      'skeletal',
      'integumentary',
      'reproductive',
      'metabolic',
      'immune',
      'all_symptoms',
    ];

    final result = <String>[];
    for (final system in customOrder) {
      if (mappedSystems.contains(system)) {
        result.add(system);
      }
    }

    return result;
  }

  // تصفية الأمراض حسب النظام المختار مع دعم الدمج
  static List<DiseaseModel> filterDiseasesBySystem(
    List<DiseaseModel> diseases,
    String selectedSystemKey,
  ) {
    if (selectedSystemKey == 'all_symptoms') {
      // إرجاع جميع الأمراض للنظام "أعراض أخرى"
      return diseases;
    }
    
    if (selectedSystemKey == 'respiratory_nervous') {
      // دمج الأمراض التنفسية والعصبية
      return diseases.where((disease) {
        final diseaseSystemKey = extractSystemKey(disease.section ?? '');
        return diseaseSystemKey == 'respiratory' ||
            diseaseSystemKey == 'nervous';
      }).toList();
    }

    return diseases.where((disease) {
      final diseaseSystemKey = extractSystemKey(disease.section ?? '');
      final mappedSystem = systemMapping[diseaseSystemKey];
      return mappedSystem == selectedSystemKey;
    }).toList();
  }
}
