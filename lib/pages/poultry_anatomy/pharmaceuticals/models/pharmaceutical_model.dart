class PharmaceuticalModel {
  final String id;
  final String name; // الاسم بالإنجليزية
  final String nameAr; // الاسم بالعربية
  final String category;
  final String categoryAr; // الفئة بالعربية
  final String description;
  final List<String> usedFor; // الاستخدامات
  final List<String> commercialNames; // الأسماء التجارية
  final String form; // شكل الدواء
  final String dosage;
  final String notes; // ملاحظات وتحذيرات
  final String withdrawalPeriod; // فترة السحب

  PharmaceuticalModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.category,
    required this.categoryAr,
    required this.description,
    required this.usedFor,
    required this.commercialNames,
    required this.form,
    required this.dosage,
    required this.notes,
    this.withdrawalPeriod = '',
  });

  /// هل الدواء محظور الاستخدام نهائياً في الدواجن (لا توجد فترة سحب مسموحة)
  bool get isProhibited =>
      withdrawalPeriod.contains('محظور') ||
      withdrawalPeriod.contains('لا توجد فترة سحب مسموحة');

  factory PharmaceuticalModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'] ?? '';
    return PharmaceuticalModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      nameAr: json['name_ar'] ?? '',
      category: category,
      categoryAr: _translateCategory(category),
      description: json['description'] ?? '',
      usedFor: List<String>.from(json['used_for'] ?? []),
      commercialNames: List<String>.from(json['commercial_names'] ?? []),
      form: json['form'] ?? '',
      dosage: json['dosage'] ?? '',
      notes: json['notes'] ?? '',
      withdrawalPeriod: (json['withdrawal_period'] ?? '').toString().trim(),
    );
  }

  // ترجمة الفئة من الإنجليزية للعربية
  static String _translateCategory(String category) {
    final Map<String, String> categoryTranslations = {
      // المضادات الحيوية
      'Respiratory Antibiotic': 'مضادات حيوية تنفسية',
      'Digestive Antibiotic': 'مضادات حيوية هضمية',
      'Broad-spectrum Antibiotic': 'مضادات حيوية واسعة المجال',
      'Antibiotic': 'مضادات حيوية',
      // الفئات الأخرى
      'Vaccine': 'لقاحات',
      'Immune Booster': 'محفزات المناعة',
      'Immune Boosters': 'محفزات المناعة',
      'Anticoccidial': 'مضادات الكوكسيديا',
      'Antiparasitic': 'مضادات الطفيليات',
      'Antifungal': 'مضادات الفطريات',
      'Emergency Treatment': 'علاجات الطوارئ',
      'Emergency Treatments': 'علاجات الطوارئ',
    };
    
    return categoryTranslations[category] ?? category;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'category': category,
      'category_ar': categoryAr,
      'description': description,
      'used_for': usedFor,
      'commercial_names': commercialNames,
      'form': form,
      'dosage': dosage,
      'notes': notes,
      'withdrawal_period': withdrawalPeriod,
    };
  }
}
