import 'package:flutter/foundation.dart';
import '../../models/disease_model.dart';
import '../../utils/json_loader.dart';
import '../models/symptom_model.dart';
import '../models/diagnosis_result.dart';
import '../utils/diagnosis_utils.dart';

// الموديلات الجديدة
import '../models/symptom_category_model.dart';
import '../models/symptom_weight_model.dart';
import '../models/pre_question_model.dart';
import '../models/differential_model.dart';
import '../models/confirmation_check_model.dart';
import '../models/severity_triage_model.dart';

class FlockBasicInfo {
  final int initialCount;
  final int ageDays;
  final int mortalityToday;
  final int mortalityYesterday;
  final int mortalityBeforeYesterday;

  const FlockBasicInfo({
    required this.initialCount,
    required this.ageDays,
    required this.mortalityToday,
    required this.mortalityYesterday,
    required this.mortalityBeforeYesterday,
  });

  int get ageWeeks => ((ageDays - 1) ~/ 7) + 1;

  int get threeDayMortality =>
      mortalityToday + mortalityYesterday + mortalityBeforeYesterday;

  double get threeDayMortalityPercent {
    if (initialCount <= 0) return 0;
    return (threeDayMortality / initialCount) * 100;
  }

  String get trend {
    if (threeDayMortality == 0) return 'none';
    if (mortalityBeforeYesterday < mortalityYesterday &&
        mortalityYesterday < mortalityToday) {
      return 'increasing';
    }
    if (mortalityBeforeYesterday > mortalityYesterday &&
        mortalityYesterday > mortalityToday) {
      return 'decreasing';
    }
    return 'stable';
  }

  bool get isFastIncreasing {
    if (trend != 'increasing') return false;
    if (mortalityYesterday == 0) return mortalityToday >= 3;
    return mortalityToday >= mortalityYesterday * 1.5;
  }

  String get trendLabel {
    switch (trend) {
      case 'increasing':
        return 'بيزيد';
      case 'decreasing':
        return 'بيقل';
      case 'stable':
        return 'ثابت';
      default:
        return 'لا يوجد نفوق';
    }
  }
}

class DiagnosisController extends ChangeNotifier {
  // ─── البيانات الأساسية القديمة ───
  List<DiseaseModel> _allDiseases = [];
  List<DiseaseModel> _systemDiseases = [];
  List<SymptomModel> _symptoms = [];
  List<SymptomModel> _filteredSymptoms = [];
  final List<String> _selectedSymptoms = [];
  List<DiagnosisResult> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedSystem;
  String _searchQuery = '';

  // ─── بيانات التشخيص الذكي الجديد (V2) ───
  List<SymptomCategoryModel> _categories = [];
  List<SymptomWeightModel> _smartSymptoms = [];
  List<SymptomWeightModel> _filteredSmartSymptoms = [];
  List<PreQuestionModel> _preQuestions = [];
  List<DifferentialDiagnosisModel> _differentials = [];
  List<DiseaseConfirmationModel> _confirmations = [];
  SeverityTriageModel? _severityTriage;
  SeverityAssessment? _severityAssessment;
  FlockBasicInfo? _flockBasicInfo;
  final Set<String> _focusedSymptomCategories = {};
  
  // حالة التشخيص الذكي
  String _selectedCategory = 'all';

  // Getters للتشخيص الذكي
  List<SymptomCategoryModel> get categories => _categories;
  List<SymptomWeightModel> get smartSymptoms => _filteredSmartSymptoms;
  List<SymptomWeightModel> get allSmartSymptoms => _smartSymptoms; // كل الأعراض بدون فلتر
  List<PreQuestionModel> get preQuestions => _preQuestions;
  List<SymptomWeightModel> get selectedSmartSymptoms => _smartSymptoms.where((s) => s.isSelected).toList();
  String get selectedCategory => _selectedCategory;
  SeverityAssessment? get severityAssessment => _severityAssessment;
  FlockBasicInfo? get flockBasicInfo => _flockBasicInfo;
  bool get hasFlockBasicInfo => _flockBasicInfo != null;
  bool get hasFocusedSymptomCategories => _focusedSymptomCategories.isNotEmpty;

  // Getters للبيانات القديمة
  List<DiseaseModel> get allDiseases => _allDiseases;
  List<DiseaseModel> get systemDiseases => _systemDiseases;
  List<SymptomModel> get symptoms => _filteredSymptoms.isNotEmpty || _searchQuery.isNotEmpty ? _filteredSymptoms : _symptoms;
  List<String> get selectedSymptoms => _selectedSymptoms;
  List<DiagnosisResult> get results => _results;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedSystem => _selectedSystem;
  String get searchQuery => _searchQuery;

  // ─────────────────────────────────────────────────────
  // دوال تحميل التشخيص الذكي
  // ─────────────────────────────────────────────────────
  Future<void> loadSmartDiagnosisData() async {
    _setLoading(true);
    _clearError();

    try {
      // تحميل كل شيء
      _allDiseases = await JsonLoader.loadAllDiseases();
      _categories = await JsonLoader.loadSymptomCategories();
      _smartSymptoms = await JsonLoader.loadAllSymptomWeights();
      _preQuestions = await JsonLoader.loadPreQuestions();
      _differentials = await JsonLoader.loadDifferentialDiagnosis();
      _confirmations = await JsonLoader.loadConfirmationChecks();
      _severityTriage = await JsonLoader.loadSeverityTriage();

      // إعداد القائمة المفلترة لتشمل الكل مبدئياً
      _filteredSmartSymptoms = List.from(_smartSymptoms);
      _selectedCategory = 'all';
      _focusedSymptomCategories.clear();
      _searchQuery = '';
      _results.clear();
      _severityAssessment = null;

      print('تم تحميل بيانات التشخيص الذكي بنجاح');
      notifyListeners();
    } catch (e) {
      print('خطأ في تحميل التشخيص الذكي: $e');
      _setError('فشل في تحميل بيانات التشخيص: $e');
    } finally {
      _setLoading(false);
    }
  }

  void answerPreQuestion(String questionId, String optionId) {
    final qIndex = _preQuestions.indexWhere((q) => q.id == questionId);
    if (qIndex != -1) {
      _preQuestions[qIndex].selectedOptionId = optionId;
      _syncFocusedCategoriesFromPreQuestions();
      _applySmartFilters(notify: false);
      notifyListeners();
    }
  }

  void togglePreQuestionOption(String questionId, String optionId) {
    final qIndex = _preQuestions.indexWhere((q) => q.id == questionId);
    if (qIndex != -1) {
      final ids = _preQuestions[qIndex].selectedOptionIds;
      if (ids.contains(optionId)) {
        ids.remove(optionId);
      } else {
        ids.add(optionId);
      }
      _syncFocusedCategoriesFromPreQuestions();
      _applySmartFilters(notify: false);
      notifyListeners();
    }
  }

  void setFlockBasicInfo({
    required int initialCount,
    required int ageDays,
    required int mortalityToday,
    required int mortalityYesterday,
    required int mortalityBeforeYesterday,
  }) {
    _flockBasicInfo = FlockBasicInfo(
      initialCount: initialCount,
      ageDays: ageDays,
      mortalityToday: mortalityToday,
      mortalityYesterday: mortalityYesterday,
      mortalityBeforeYesterday: mortalityBeforeYesterday,
    );

    _applyFlockBasicInfoToQuestions();
    _syncFocusedCategoriesFromPreQuestions();
    _applySmartFilters(notify: false);
    notifyListeners();
  }

  void prepareSymptomSelectionFromPreQuestions() {
    _syncFocusedCategoriesFromPreQuestions();
    if (_focusedSymptomCategories.length == 1) {
      _selectedCategory = _focusedSymptomCategories.first;
    } else {
      _selectedCategory = 'all';
    }
    _applySmartFilters();
  }

  void filterSmartSymptomsByCategory(String categoryId) {
    _selectedCategory = categoryId;
    _applySmartFilters();
  }

  void searchSmartSymptoms(String query) {
    _searchQuery = query.trim();
    _applySmartFilters();
  }

  void _applySmartFilters({bool notify = true}) {
    _filteredSmartSymptoms = _smartSymptoms.where((s) {
      final symptomCategory = _normalizeSymptomGroupId(s.category);
      final selectedCategory = _normalizeSymptomGroupId(_selectedCategory);
      final matchCategory = selectedCategory == 'all'
          ? (_focusedSymptomCategories.isEmpty ||
              _focusedSymptomCategories.contains(symptomCategory))
          : symptomCategory == selectedCategory;
      final matchAge = _isSymptomCompatibleWithFlockAge(s);
      final matchSearch = _searchQuery.isEmpty || s.name.contains(_searchQuery);
      return matchCategory && matchAge && matchSearch;
    }).toList();
    if (notify) notifyListeners();
  }

  void toggleSmartSymptom(String symptomId) {
    final index = _smartSymptoms.indexWhere((s) => s.id == symptomId);
    if (index != -1) {
      _smartSymptoms[index] = _smartSymptoms[index].copyWith(
        isSelected: !_smartSymptoms[index].isSelected,
      );
      _applySmartFilters(); // لتحديث الواجهة
    }
  }

  void diagnoseSmart() {
    final selected = selectedSmartSymptoms;
    if (selected.isEmpty) {
      _setError('يرجى اختيار عرض واحد على الأقل');
      return;
    }

    _clearError();
    _results = DiagnosisUtils.calculateSmartDiagnosis(
      selectedSymptoms: selected,
      preQuestions: _preQuestions,
      allDiseases: _allDiseases,
      differentials: _differentials,
    );
    _severityAssessment = DiagnosisUtils.calculateSeverityAssessment(
      selectedSymptoms: selected,
      preQuestions: _preQuestions,
      results: _results,
      triage: _severityTriage,
    );

    notifyListeners();
  }

  DiseaseConfirmationModel? getConfirmationForDisease(String diseaseId) {
    try {
      return _confirmations.firstWhere((c) => c.diseaseId == diseaseId);
    } catch (_) {
      return null;
    }
  }

  void confirmDiagnosis(String diseaseId, Map<String, bool> answers) {
    // تحديث النتيجة بناءً على إجابات التأكيد
    final resultIndex = _results.indexWhere((r) => r.disease.diseaseId == diseaseId || r.disease.id == diseaseId);
    if (resultIndex == -1) return;

    final confirmationModel = getConfirmationForDisease(diseaseId);
    if (confirmationModel == null) return;

    double newConfidence = _results[resultIndex].confidenceScore;

    answers.forEach((checkId, answerIsYes) {
      final check = confirmationModel.checks.firstWhere((c) => c.id == checkId);
      if (answerIsYes) {
        newConfidence += newConfidence * check.yesBoost;
      } else {
        newConfidence += newConfidence * check.noPenalty; // penalty is negative
      }
    });

    if (newConfidence > 99.0) newConfidence = 99.0;
    if (newConfidence < 0.0) newConfidence = 0.0;

    // استبدال النتيجة
    final oldResult = _results[resultIndex];
    _results[resultIndex] = DiagnosisResult(
      disease: oldResult.disease,
      confidenceScore: newConfidence,
      matchPercentage: newConfidence, // للواجهات القديمة
      matchingSymptoms: oldResult.matchingSymptoms,
      matchedWeightedSymptoms: oldResult.matchedWeightedSymptoms,
      differentialDiagnosis: oldResult.differentialDiagnosis,
    );

    // إعادة الترتيب
    _results.sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));
    _severityAssessment = DiagnosisUtils.calculateSeverityAssessment(
      selectedSymptoms: selectedSmartSymptoms,
      preQuestions: _preQuestions,
      results: _results,
      triage: _severityTriage,
    );
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────
  // الدوال القديمة (التشخيص العادي/موسوعة)
  // ─────────────────────────────────────────────────────
  
  Future<void> loadAllDiseases() async {
    _setLoading(true);
    _clearError();
    try {
      _allDiseases = await JsonLoader.loadAllDiseases();
      notifyListeners();
    } catch (e) {
      _setError('فشل في تحميل بيانات الأمراض: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllSymptomsDirectly() async {
    _setLoading(true);
    _clearError();
    try {
      _allDiseases = await JsonLoader.loadAllDiseases();
      _symptoms = DiagnosisUtils.extractUniqueSymptoms(_allDiseases);
      _filteredSymptoms = List.from(_symptoms);
      _systemDiseases = List.from(_allDiseases);
      _selectedSymptoms.clear();
      _results.clear();
      _searchQuery = '';
      _selectedSystem = 'all_symptoms';
      notifyListeners();
    } catch (e) {
      _setError('فشل في تحميل بيانات الأعراض: $e');
    } finally {
      _setLoading(false);
    }
  }

  void selectSystem(String systemKey) {
    _selectedSystem = systemKey;
    _systemDiseases = DiagnosisUtils.filterDiseasesBySystem(_allDiseases, systemKey);
    _symptoms = DiagnosisUtils.extractUniqueSymptoms(_systemDiseases);
    _filteredSymptoms = List.from(_symptoms);
    _selectedSymptoms.clear();
    _results.clear();
    _searchQuery = '';
    notifyListeners();
  }

  void searchSymptoms(String query) {
    _searchQuery = query.trim();
    if (_searchQuery.isEmpty) {
      _filteredSymptoms = List.from(_symptoms);
    } else {
      _filteredSymptoms = _symptoms.where((s) => s.name.contains(_searchQuery)).toList();
    }
    notifyListeners();
  }

  void toggleSymptom(String symptomName) {
    final symptomIndex = _symptoms.indexWhere((s) => s.name == symptomName);
    if (symptomIndex != -1) {
      _symptoms[symptomIndex] = _symptoms[symptomIndex].copyWith(
        isSelected: !_symptoms[symptomIndex].isSelected,
      );
      final filteredIndex = _filteredSymptoms.indexWhere((s) => s.name == symptomName);
      if (filteredIndex != -1) _filteredSymptoms[filteredIndex] = _symptoms[symptomIndex];

      if (_symptoms[symptomIndex].isSelected) {
        if (!_selectedSymptoms.contains(symptomName)) _selectedSymptoms.add(symptomName);
      } else {
        _selectedSymptoms.remove(symptomName);
      }
      notifyListeners();
    }
  }

  void diagnose() {
    if (_selectedSymptoms.isEmpty) {
      _setError('يرجى اختيار عرض واحد على الأقل');
      return;
    }
    _clearError();
    final diseasesToSearch = _systemDiseases.isNotEmpty ? _systemDiseases : _allDiseases;
    _results = DiagnosisUtils.matchSymptomsWithDiseases(_selectedSymptoms, diseasesToSearch);
    notifyListeners();
  }

  List<String> getAvailableSystems() {
    return DiagnosisUtils.extractUniqueSystems(_allDiseases);
  }

  void reset() {
    _selectedSystem = null;
    _systemDiseases.clear();
    _symptoms.clear();
    _filteredSymptoms.clear();
    _selectedSymptoms.clear();
    _results.clear();
    _searchQuery = '';
    _selectedCategory = 'all';
    _severityAssessment = null;
    _flockBasicInfo = null;
    _focusedSymptomCategories.clear();
    resetSmartSymptoms();
    _clearError();
    notifyListeners();
  }

  void resetSmartSymptoms() {
    for (int i = 0; i < _smartSymptoms.length; i++) {
      _smartSymptoms[i] = _smartSymptoms[i].copyWith(isSelected: false);
    }
    _applySmartFilters();
  }

  void _applyFlockBasicInfoToQuestions() {
    final info = _flockBasicInfo;
    if (info == null) return;

    _selectSinglePreQuestionOption('flock_age', _ageOptionForDays(info.ageDays));
    _selectSinglePreQuestionOption(
      'mortality_level',
      _mortalityOptionForFlock(info),
    );
    _selectSinglePreQuestionOption('onset_speed', _onsetOptionForFlock(info));
  }

  void _selectSinglePreQuestionOption(String questionId, String optionId) {
    final qIndex = _preQuestions.indexWhere((q) => q.id == questionId);
    if (qIndex == -1) return;
    final hasOption = _preQuestions[qIndex].options.any((o) => o.id == optionId);
    if (hasOption) {
      _preQuestions[qIndex].selectedOptionId = optionId;
    }
  }

  String _ageOptionForDays(int ageDays) {
    if (ageDays <= 7) return 'day_1_7';
    if (ageDays <= 14) return 'day_8_14';
    if (ageDays <= 21) return 'day_15_21';
    if (ageDays <= 35) return 'day_22_35';
    return 'day_36_49';
  }

  String _mortalityOptionForFlock(FlockBasicInfo info) {
    if (info.threeDayMortality == 0) return 'none';
    if (info.isFastIncreasing && info.threeDayMortalityPercent >= 0.5) {
      return 'sudden';
    }
    if (info.threeDayMortalityPercent >= 1.0) return 'high';
    if (info.threeDayMortalityPercent >= 0.3) return 'medium';
    return 'low';
  }

  String _onsetOptionForFlock(FlockBasicInfo info) {
    if (info.isFastIncreasing && info.threeDayMortalityPercent >= 0.5) {
      return 'hours';
    }
    if (info.threeDayMortality > 0) return 'one_to_three_days';
    return 'gradual';
  }

  void _syncFocusedCategoriesFromPreQuestions() {
    _focusedSymptomCategories.clear();

    for (final question in _preQuestions) {
      if (question.id != 'main_problem') continue;

      final selectedIds = <String>{
        if (question.selectedOptionId != null) question.selectedOptionId!,
        ...question.selectedOptionIds,
      };

      for (final option in question.options) {
        if (!selectedIds.contains(option.id)) continue;
        for (final group in option.boostSymptomGroups) {
          _focusedSymptomCategories.add(_normalizeSymptomGroupId(group.groupId));
        }
      }
    }
  }

  bool _isSymptomCompatibleWithFlockAge(SymptomWeightModel symptom) {
    final ageDays = _flockBasicInfo?.ageDays;
    if (ageDays == null) return true;

    final range = symptom.ageDaysRange;
    if (range == null) return true;

    final min = (range['min'] as num?)?.toInt();
    final max = (range['max'] as num?)?.toInt();

    if (min != null && ageDays < min) return false;
    if (max != null && ageDays > max) return false;
    return true;
  }

  String _normalizeSymptomGroupId(String groupId) {
    switch (groupId) {
      case 'diarrhea':
        return 'droppings';
      case 'leg_movement':
        return 'movement';
      default:
        return groupId;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
