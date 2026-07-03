// ============================================================
// نموذج بيانات شركات الكتاكيت - Chick Company Model
// ============================================================
// يحتوي على 3 كلاسات:
// 1. ChickCompanyResponse: الاستجابة الكاملة من الـ API
// 2. ChickCompany: شركة كتاكيت واحدة
// 3. ChickContact: بيانات التواصل الخاصة بالشركة
// ============================================================

/// نموذج الاستجابة الكاملة من الـ API
/// يحتوي على حالة النجاح، عدد العناصر، وقائمة الشركات
class ChickCompanyResponse {
  /// هل الطلب ناجح؟
  final bool success;

  /// عدد الشركات المرجعة
  final int count;

  /// قائمة شركات الكتاكيت
  final List<ChickCompany> data;

  // المُنشئ الأساسي
  ChickCompanyResponse({
    required this.success,
    required this.count,
    required this.data,
  });

  /// تحويل من JSON إلى كائن ChickCompanyResponse
  factory ChickCompanyResponse.fromJson(Map<String, dynamic> json) {
    return ChickCompanyResponse(
      success: json['success'] as bool? ?? false,
      count: json['count'] as int? ?? 0,
      // تحويل قائمة الـ data من JSON إلى قائمة ChickCompany
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (item) => ChickCompany.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن ChickCompanyResponse إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'count': count,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

/// نموذج شركة كتاكيت واحدة
/// يمثل سجل شركة واحدة ببيانات التواصل والسعر
class ChickCompany {
  /// معرف الشركة الفريد من MongoDB
  final String id;

  /// اسم الشركة
  final String companyName;

  /// سعر الكتكوت
  final num chickPrice;

  /// بيانات التواصل (أرقام الهاتف، الروابط، العنوان، جهات اتصال أخرى)
  final ChickContact contact;

  /// صور الشركة (مسارات الصور على السيرفر)
  final List<String> images;

  /// تاريخ إنشاء السجل
  final DateTime? createdAt;

  /// تاريخ آخر تحديث للسجل
  final DateTime? updatedAt;

  /// رقم إصدار المستند في MongoDB
  final int v;

  // المُنشئ الأساسي
  ChickCompany({
    required this.id,
    required this.companyName,
    required this.chickPrice,
    required this.contact,
    required this.images,
    this.createdAt,
    this.updatedAt,
    this.v = 0,
  });

  /// تحويل من JSON إلى كائن ChickCompany
  /// يتعامل مع التواريخ كـ ISO String ويحولها لـ DateTime
  factory ChickCompany.fromJson(Map<String, dynamic> json) {
    return ChickCompany(
      // الـ _id من MongoDB
      id: json['_id'] as String? ?? '',
      // اسم الشركة
      companyName: json['companyName'] as String? ?? '',
      // سعر الكتكوت - يمكن أن يكون int أو double
      chickPrice: json['chickPrice'] as num? ?? 0,
      // بيانات التواصل - nested object
      contact: json['contact'] != null
          ? ChickContact.fromJson(json['contact'] as Map<String, dynamic>)
          : ChickContact.empty(),
      // قائمة صور الشركة
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      // تحويل تاريخ الإنشاء من ISO String
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      // تحويل تاريخ التحديث من ISO String
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      // رقم إصدار MongoDB
      v: json['__v'] as int? ?? 0,
    );
  }

  /// تحويل من كائن ChickCompany إلى JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'companyName': companyName,
      'chickPrice': chickPrice,
      'contact': contact.toJson(),
      'images': images,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

/// نموذج بيانات التواصل الخاصة بالشركة
/// يحتوي على أرقام الهاتف، الروابط، العنوان، وجهات اتصال أخرى
class ChickContact {
  /// أرقام الهاتف الرئيسية
  final List<String> phones;

  /// روابط التواصل (فيسبوك، واتساب، إلخ)
  final List<String> links;

  /// عنوان الشركة
  final String address;

  /// جهات اتصال أخرى (أرقام إضافية)
  final List<String> otherContacts;

  // المُنشئ الأساسي
  ChickContact({
    required this.phones,
    required this.links,
    required this.address,
    required this.otherContacts,
  });

  /// مُنشئ لإنشاء كائن فارغ (في حالة عدم وجود بيانات تواصل)
  factory ChickContact.empty() {
    return ChickContact(phones: [], links: [], address: '', otherContacts: []);
  }

  /// تحويل من JSON إلى كائن ChickContact
  factory ChickContact.fromJson(Map<String, dynamic> json) {
    return ChickContact(
      // قائمة أرقام الهاتف
      phones:
          (json['phones'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      // قائمة الروابط (فيسبوك، واتساب، إلخ)
      links:
          (json['links'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
      // عنوان الشركة
      address: json['address'] as String? ?? '',
      // جهات اتصال أخرى
      otherContacts:
          (json['otherContacts'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن ChickContact إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'phones': phones,
      'links': links,
      'address': address,
      'otherContacts': otherContacts,
    };
  }
}
