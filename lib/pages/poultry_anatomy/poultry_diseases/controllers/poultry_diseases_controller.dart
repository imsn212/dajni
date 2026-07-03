import 'package:flutter/foundation.dart';
import '../../models/disease_model.dart';
import '../../utils/json_loader.dart';

class PoultryDiseasesController extends ChangeNotifier {
  List<DiseaseModel> _allDiseases = [];
  List<DiseaseModel> _filteredDiseases = [];
  List<String> _systems = [];
  String? _selectedSystem;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;
  
  // قائمة الأقسام المحدثة
  static const Map<String, String> sectionTranslations = {
    'respiratory': 'أمراض الجهاز التنفسي',
    'digestive': 'أمراض الجهاز الهضمي',
    'muscular': 'أمراض الجهاز العضلي',
    'nervous': 'أمراض الجهاز العصبي',
    'reproductive': 'أمراض الجهاز التناسلي',
    'urinary': 'أمراض الجهاز البولي',
    'circulatory': 'أمراض الدم',
    'nutritional': 'أمراض التغذية',
    'nutritional_metabolic': 'أمراض التغذية والتمثيل الغذائي',
    'integumentary': 'أمراض الجلد والريش',
    'skin_feathers': 'أمراض الجلد والريش',
    'skeletal': 'أمراض الجهاز الهيكلي',
    'immune': 'أمراض الجهاز المناعي',
  };

  // Getters
  List<DiseaseModel> get diseases => 
      _filteredDiseases.isNotEmpty || _searchQuery.isNotEmpty || _selectedSystem != null
          ? _filteredDiseases
          : _allDiseases;
  List<String> get systems => _systems;
  String? get selectedSystem => _selectedSystem;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تحميل جميع الأمراض
  Future<void> loadAllDiseases() async {
    _setLoading(true);
    _clearError();

    try {
      // تحميل جميع الأمراض من الملفات
      _allDiseases = await JsonLoader.loadAllDiseases();
      _filteredDiseases = List.from(_allDiseases);
      
      // استخراج الأجهزة المتاحة
      _systems = _extractSystems();
      
      print('تم تحميل ${_allDiseases.length} مرض');
      print('الأجهزة المتاحة: $_systems');

      notifyListeners();
    } catch (e) {
      print('خطأ في تحميل الأمراض: $e');
      _setError('فشل في تحميل بيانات الأمراض: $e');
    } finally {
      _setLoading(false);
    }
  }

  // استخراج الأجهزة المتاحة من حقل section
  List<String> _extractSystems() {
    final Set<String> systems = {};
    
    for (final disease in _allDiseases) {
      if (disease.section != null && disease.section!.isNotEmpty) {
        final section = disease.section!.toLowerCase();
        // إضافة القسم بالعربي إذا كان موجود في قائمة الترجمة
        if (sectionTranslations.containsKey(section)) {
          systems.add(sectionTranslations[section]!);
        }
      }
    }
    
    final systemsList = systems.toList()
      ..sort((a, b) => a.compareTo(b));
    
    return ['جميع الأمراض', ...systemsList];
  }
  
  // الحصول على اسم القسم بالعربي
  String getSectionName(String section) {
    final sectionLower = section.toLowerCase();
    return sectionTranslations[sectionLower] ?? section;
  }

  // البحث في الأمراض
  void searchDiseases(String query) {
    _searchQuery = query.trim();
    _applyFilters();
  }

  // تصفية حسب الجهاز
  void filterBySystem(String? system) {
    _selectedSystem = system == 'جميع الأمراض' ? null : system;
    _applyFilters();
  }

  // تطبيق جميع الفلاتر
  void _applyFilters() {
    _filteredDiseases = _allDiseases.where((disease) {
      // فلتر البحث
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        matchesSearch = disease.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            disease.symptoms.any((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()));
      }
      
      // فلتر الجهاز
      bool matchesSystem = true;
      if (_selectedSystem != null) {
        // مطابقة القسم بالعربي مع section من JSON
        if (disease.section != null && disease.section!.isNotEmpty) {
          final sectionArabic = getSectionName(disease.section!);
          matchesSystem = sectionArabic == _selectedSystem;
        } else {
          matchesSystem = false;
        }
      }
      
      return matchesSearch && matchesSystem;
    }).toList();
    
    notifyListeners();
  }

  // الحصول على تفاصيل مرض معين
  DiseaseModel? getDiseaseById(String id) {
    try {
      return _allDiseases.firstWhere(
        (disease) => disease.id == id,
      );
    } catch (e) {
      return null;
    }
  }

  // الحصول على الأمراض المعدية
  List<DiseaseModel> getContagiousDiseases() {
    return _allDiseases.where((disease) => disease.contagious == true).toList();
  }

  // الحصول على الأمراض الخطيرة
  List<DiseaseModel> getSevereDiseases() {
    return _allDiseases.where((disease) => 
      disease.severity != null && 
      (disease.severity!.contains('شديد') || disease.severity!.contains('خطير'))
    ).toList();
  }

  // الحصول على إحصائيات الأمراض
  Map<String, int> getDiseaseStatistics() {
    final stats = <String, int>{
      'total': _allDiseases.length,
      'contagious': getContagiousDiseases().length,
      'severe': getSevereDiseases().length,
    };
    
    // إحصائيات حسب الجهاز
    for (final system in _systems) {
      if (system != 'جميع الأمراض') {
        stats[system] = _allDiseases.where((d) {
          if (d.section != null && d.section!.isNotEmpty) {
            final sectionArabic = getSectionName(d.section!);
            return sectionArabic == system;
          }
          return false;
        }).length;
      }
    }
    
    return stats;
  }

  // إعادة تعيين البيانات
  void reset() {
    _selectedSystem = null;
    _searchQuery = '';
    _filteredDiseases = List.from(_allDiseases);
    _clearError();
    notifyListeners();
  }

  // إعادة تحميل البيانات
  Future<void> refresh() async {
    reset();
    await loadAllDiseases();
  }

  // Helper methods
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

  @override
  void dispose() {
    reset();
    super.dispose();
  }
}
