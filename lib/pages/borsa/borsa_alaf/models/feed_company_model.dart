// ============================================================
// نموذج بيانات شركات العلف - Feed Company Model
// ============================================================
// يحتوي على 4 كلاسات:
// 1. FeedCompanyResponse: الاستجابة الكاملة من الـ API
// 2. FeedCompany: شركة علف واحدة
// 3. FeedType: نوع علف واحد (بادي، نامي، ناهي، مخصص)
// 4. FeedContact: بيانات التواصل الخاصة بالشركة
// ============================================================

/// نموذج الاستجابة الكاملة من الـ API
/// يحتوي على حالة النجاح، عدد العناصر، وقائمة الشركات
class FeedCompanyResponse {
  /// هل الطلب ناجح؟
  final bool success;

  /// عدد الشركات المرجعة
  final int count;

  /// قائمة شركات العلف
  final List<FeedCompany> data;

  // المُنشئ الأساسي
  FeedCompanyResponse({
    required this.success,
    required this.count,
    required this.data,
  });

  /// تحويل من JSON إلى كائن FeedCompanyResponse
  factory FeedCompanyResponse.fromJson(Map<String, dynamic> json) {
    return FeedCompanyResponse(
      success: json['success'] as bool? ?? false,
      count: json['count'] as int? ?? 0,
      // تحويل قائمة الـ data من JSON إلى قائمة FeedCompany
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (item) => FeedCompany.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن FeedCompanyResponse إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'count': count,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

/// نموذج شركة علف واحدة
/// يمثل سجل شركة واحدة ببيانات التواصل وأنواع العلف المتعددة
class FeedCompany {
  /// معرف الشركة الفريد من MongoDB
  final String id;

  /// اسم الشركة
  final String companyName;

  /// أنواع العلف المتاحة مع أسعارها (بادي، نامي، ناهي، مخصص)
  final List<FeedType> feedTypes;

  /// بيانات التواصل (أرقام الهاتف، الروابط، العنوان، جهات اتصال أخرى)
  final FeedContact contact;

  /// صور الشركة (مسارات الصور على السيرفر)
  final List<String> images;

  /// تاريخ إنشاء السجل
  final DateTime? createdAt;

  /// تاريخ آخر تحديث للسجل
  final DateTime? updatedAt;

  /// رقم إصدار المستند في MongoDB
  final int v;

  // المُنشئ الأساسي
  FeedCompany({
    required this.id,
    required this.companyName,
    required this.feedTypes,
    required this.contact,
    required this.images,
    this.createdAt,
    this.updatedAt,
    this.v = 0,
  });

  /// تحويل من JSON إلى كائن FeedCompany
  /// يتعامل مع التواريخ كـ ISO String ويحولها لـ DateTime
  factory FeedCompany.fromJson(Map<String, dynamic> json) {
    return FeedCompany(
      // الـ _id من MongoDB
      id: json['_id'] as String? ?? '',
      // اسم الشركة
      companyName: json['companyName'] as String? ?? '',
      // أنواع العلف - مصفوفة من FeedType
      feedTypes:
          (json['feedTypes'] as List<dynamic>?)
              ?.map((item) => FeedType.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      // بيانات التواصل - nested object
      contact: json['contact'] != null
          ? FeedContact.fromJson(json['contact'] as Map<String, dynamic>)
          : FeedContact.empty(),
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

  /// تحويل من كائن FeedCompany إلى JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'companyName': companyName,
      'feedTypes': feedTypes.map((item) => item.toJson()).toList(),
      'contact': contact.toJson(),
      'images': images,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

/// نموذج نوع علف واحد
/// يمثل نوع علف (بادي، نامي، ناهي، أو مخصص) مع السعر والتاريخ والصور
class FeedType {
  /// نوع العلف (بادي، نامي، ناهي، مخصص)
  final String type;

  /// اسم النوع المخصص (يظهر فقط عندما type = "مخصص")
  final String? customType;

  /// سعر العلف بالجنيه
  final num price;

  /// تاريخ السعر (بصيغة YYYY-MM-DD)
  final String? priceDate;

  /// صور هذا النوع من العلف
  final List<String> images;

  // المُنشئ الأساسي
  FeedType({
    required this.type,
    this.customType,
    required this.price,
    this.priceDate,
    required this.images,
  });

  /// الاسم المعروض للنوع (لو مخصص يعرض customType)
  String get displayName {
    if (type == 'مخصص' && customType != null && customType!.isNotEmpty) {
      return customType!;
    }
    return type;
  }

  /// تحويل priceDate إلى DateTime
  DateTime? get priceDateAsDateTime {
    if (priceDate == null) return null;
    return DateTime.tryParse(priceDate!);
  }

  /// تحويل من JSON إلى كائن FeedType
  factory FeedType.fromJson(Map<String, dynamic> json) {
    return FeedType(
      // نوع العلف
      type: json['type'] as String? ?? '',
      // النوع المخصص (اختياري)
      customType: json['customType'] as String?,
      // سعر العلف - يمكن أن يكون int أو double
      price: json['price'] as num? ?? 0,
      // تاريخ السعر
      priceDate: json['priceDate'] as String?,
      // صور النوع
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن FeedType إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (customType != null) 'customType': customType,
      'price': price,
      'priceDate': priceDate,
      'images': images,
    };
  }
}

/// نموذج بيانات التواصل الخاصة بشركة العلف
/// يحتوي على أرقام الهاتف، الروابط، العنوان، وجهات اتصال أخرى
class FeedContact {
  /// أرقام الهاتف الرئيسية
  final List<String> phones;

  /// روابط التواصل (فيسبوك، واتساب، إلخ)
  final List<String> links;

  /// عنوان الشركة
  final String address;

  /// جهات اتصال أخرى (أرقام إضافية)
  final List<String> otherContacts;

  // المُنشئ الأساسي
  FeedContact({
    required this.phones,
    required this.links,
    required this.address,
    required this.otherContacts,
  });

  /// مُنشئ لإنشاء كائن فارغ (في حالة عدم وجود بيانات تواصل)
  factory FeedContact.empty() {
    return FeedContact(phones: [], links: [], address: '', otherContacts: []);
  }

  /// تحويل من JSON إلى كائن FeedContact
  factory FeedContact.fromJson(Map<String, dynamic> json) {
    return FeedContact(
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

  /// تحويل من كائن FeedContact إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'phones': phones,
      'links': links,
      'address': address,
      'otherContacts': otherContacts,
    };
  }
}
