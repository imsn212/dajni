import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import '../models/pharmaceutical_model.dart';

class PharmaceuticalsController extends ChangeNotifier {
  List<PharmaceuticalModel> _pharmaceuticals = [];
  List<PharmaceuticalModel> _filteredPharmaceuticals = [];
  List<String> _categories = [];
  String? _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<PharmaceuticalModel> get pharmaceuticals => 
      _filteredPharmaceuticals.isNotEmpty || _searchQuery.isNotEmpty || _selectedCategory != null
          ? _filteredPharmaceuticals
          : _pharmaceuticals;
  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تحميل جميع الأدوية من ملف JSON الجديد
  Future<void> loadPharmaceuticals() async {
    _setLoading(true);
    _clearError();

    try {
      // تحميل ملف JSON الخاص بالأدوية
      final String jsonString = await rootBundle.loadString('assets/pharma/medicines_data.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      // تحويل JSON إلى قائمة من PharmaceuticalModel
      _pharmaceuticals = jsonList
          .map((json) => PharmaceuticalModel.fromJson(json))
          .toList();
      
      _filteredPharmaceuticals = List.from(_pharmaceuticals);
      
      // استخراج الفئات
      _categories = _extractCategories(_pharmaceuticals);
      
      print('تم تحميل ${_pharmaceuticals.length} دواء من ملف medicines_data.json');
      print('الفئات: $_categories');

      notifyListeners();
    } catch (e) {
      print('خطأ في تحميل الأدوية: $e');
      _setError('فشل في تحميل بيانات الأدوية: $e');
    } finally {
      _setLoading(false);
    }
  }

  // استخراج الفئات من قائمة الأدوية
  List<String> _extractCategories(List<PharmaceuticalModel> pharmaceuticals) {
    final Set<String> categories = {};
    
    for (final pharma in pharmaceuticals) {
      categories.add(pharma.categoryAr);
    }
    
    // ترتيب مخصص للفئات
    final categoryOrder = [
      'جميع الأدوية',
      'مضادات حيوية واسعة المجال',
      'مضادات حيوية تنفسية',
      'مضادات حيوية هضمية',
      'لقاحات',
      'محفزات المناعة',
      'مضادات الكوكسيديا',
      'مضادات الفطريات',
      'مضادات الطفيليات',
      'علاجات الطوارئ',
    ];
    
    // ترتيب الفئات حسب الأولوية
    final categoriesList = categoryOrder.where((cat) => 
      cat == 'جميع الأدوية' || categories.contains(cat)
    ).toList();
    
    // إضافة أي فئات إضافية لم تكن في القائمة المحددة
    for (final cat in categories) {
      if (!categoriesList.contains(cat)) {
        categoriesList.add(cat);
      }
    }
    
    return categoriesList;
  }

  // البحث في الأدوية
  void searchPharmaceuticals(String query) {
    _searchQuery = query.trim();
    _applyFilters();
  }

  // تصفية حسب الفئة
  void filterByCategory(String? category) {
    _selectedCategory = category == 'جميع الأدوية' ? null : category;
    _applyFilters();
  }

  // تطبيق جميع الفلاتر
  void _applyFilters() {
    _filteredPharmaceuticals = _pharmaceuticals.where((pharma) {
      // فلتر البحث
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        matchesSearch = 
            pharma.nameAr.toLowerCase().contains(searchLower) ||
            pharma.name.toLowerCase().contains(searchLower) ||
            pharma.usedFor.any((use) => use.toLowerCase().contains(searchLower)) ||
            pharma.commercialNames.any((cn) => cn.toLowerCase().contains(searchLower));
      }
      
      // فلتر الفئة
      bool matchesCategory = true;
      if (_selectedCategory != null) {
        matchesCategory = pharma.categoryAr == _selectedCategory;
      }
      
      return matchesSearch && matchesCategory;
    }).toList();
    
    notifyListeners();
  }

  // الحصول على تفاصيل دواء معين
  PharmaceuticalModel? getPharmaceuticalByName(String name) {
    try {
      return _pharmaceuticals.firstWhere(
        (pharma) => pharma.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // إعادة تعيين البيانات
  void reset() {
    _selectedCategory = null;
    _searchQuery = '';
    _filteredPharmaceuticals = List.from(_pharmaceuticals);
    _clearError();
    notifyListeners();
  }

  // إعادة تحميل البيانات
  Future<void> refresh() async {
    reset();
    await loadPharmaceuticals();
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
