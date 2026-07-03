// ============================================================
// نموذج بيانات الإعلانات - Ad Model
// ============================================================
// يحتوي على 7 كلاسات:
// 1. AdResponse: الاستجابة الكاملة من الـ API
// 2. Ad: إعلان واحد
// 3. AdContact: بيانات التواصل (أرقام، روابط، عنوان)
// 4. AdProduct: منتج داخل الإعلان (أدوية، تجهيزات، مطهرات)
// 5. AdItem: عنصر/معدة داخل الإعلان (معدات)
// 6. AdFeedType: نوع علف داخل الإعلان (علف)
// 7. AdComposition: تركيبة علف (بروتين، طاقة، إلخ)
// ============================================================

// ============================================================
// 1. نموذج الاستجابة الكاملة من الـ API
// ============================================================
/// يمثل الاستجابة الكاملة من GET /api/ads
/// الـ API يرجع Object فيه { success, count, data[] }
class AdResponse {
  /// هل الطلب نجح؟
  final bool success;

  /// عدد الإعلانات المرجعة
  final int count;

  /// قائمة الإعلانات
  final List<Ad> data;

  AdResponse({required this.success, required this.count, required this.data});

  /// تحويل من JSON إلى كائن AdResponse
  factory AdResponse.fromJson(Map<String, dynamic> json) {
    return AdResponse(
      // حالة النجاح - لو مش موجودة نفترض false
      success: json['success'] as bool? ?? false,
      // عدد الإعلانات
      count: json['count'] as int? ?? 0,
      // تحويل مصفوفة الـ data إلى قائمة كائنات Ad
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => Ad.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن AdResponse إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'count': count,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

// ============================================================
// 2. نموذج إعلان واحد
// ============================================================
/// يمثل إعلان واحد من الـ API
/// بعض الحقول اختيارية حسب نوع الإعلان (adType):
/// - علف: فيه feedTypes
/// - أدوية/تجهيزات/مطهرات: فيها products
/// - معدات: فيها items
/// - كتاكيت/وظائف/أخرى: بيانات أساسية فقط
class Ad {
  /// معرف الإعلان الفريد من MongoDB
  final String id;

  /// نوع الإعلان (علف، أدوية، معدات، كتاكيت، وظائف، تجهيزات، مطهرات، أخرى)
  final String adType;

  /// عنوان الإعلان
  final String title;

  /// وصف الإعلان (اختياري - مش كل الإعلانات فيها وصف)
  final String? description;

  /// اسم الشركة (اختياري - بعض الإعلانات مفيهاش اسم شركة)
  final String? companyName;

  /// بيانات التواصل (أرقام، روابط، عنوان)
  final AdContact contact;

  /// صور الإعلان (مسارات على السيرفر مثل /uploads/...)
  final List<String> images;

  /// ترتيب الإعلان في الصفحة الرئيسية (1-8)
  final int position;

  /// تاريخ الإعلان
  final DateTime? date;

  /// تاريخ إنشاء الإعلان في قاعدة البيانات
  final DateTime? createdAt;

  /// تاريخ آخر تحديث للإعلان
  final DateTime? updatedAt;

  /// رقم إصدار المستند في MongoDB
  final int v;

  /// هل الإعلان نشط ويظهر للمستخدمين؟
  /// true = نشط (يظهر) / false = غير نشط (لا يظهر)
  final bool isActive;

  // ============================================================
  // الحقول الاختيارية حسب نوع الإعلان
  // ============================================================

  /// قائمة المنتجات (تظهر في إعلانات الأدوية والتجهيزات والمطهرات)
  final List<AdProduct>? products;

  /// قائمة المعدات (تظهر في إعلانات المعدات)
  final List<AdItem>? items;

  /// قائمة أنواع العلف (تظهر في إعلانات العلف)
  final List<AdFeedType>? feedTypes;

  // المُنشئ الأساسي
  Ad({
    required this.id,
    required this.adType,
    required this.title,
    this.description,
    this.companyName,
    required this.contact,
    required this.images,
    required this.position,
    this.date,
    this.createdAt,
    this.updatedAt,
    this.v = 0,
    this.isActive = true,
    this.products,
    this.items,
    this.feedTypes,
  });

  /// تحويل من JSON إلى كائن Ad
  factory Ad.fromJson(Map<String, dynamic> json) {
    return Ad(
      // المعرف الفريد من MongoDB
      id: json['_id'] as String? ?? '',

      // نوع الإعلان
      adType: json['adType'] as String? ?? '',

      // عنوان الإعلان
      title: json['title'] as String? ?? '',

      // الوصف - اختياري
      description: json['description'] as String?,

      // اسم الشركة - اختياري
      companyName: json['companyName'] as String?,

      // بيانات التواصل - لو مش موجودة ننشئ كائن فارغ
      contact: json['contact'] != null
          ? AdContact.fromJson(json['contact'] as Map<String, dynamic>)
          : AdContact.empty(),

      // قائمة صور الإعلان
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],

      // ترتيب الإعلان (1-8)
      position: json['position'] as int? ?? 0,

      // تحويل التواريخ من ISO String إلى DateTime
      date: json['date'] != null
          ? DateTime.tryParse(json['date'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,

      // رقم إصدار MongoDB
      v: json['__v'] as int? ?? 0,

      // حالة النشاط - افتراضياً true للتوافق مع البيانات القديمة
      isActive: json['isActive'] as bool? ?? true,

      // ============================================================
      // الحقول الاختيارية - نحولها فقط لو موجودة في الـ JSON
      // ============================================================

      // قائمة المنتجات (أدوية، تجهيزات، مطهرات)
      products: json['products'] != null
          ? (json['products'] as List<dynamic>)
                .map((item) => AdProduct.fromJson(item as Map<String, dynamic>))
                .toList()
          : null,

      // قائمة المعدات
      items: json['items'] != null
          ? (json['items'] as List<dynamic>)
                .map((item) => AdItem.fromJson(item as Map<String, dynamic>))
                .toList()
          : null,

      // قائمة أنواع العلف
      feedTypes: json['feedTypes'] != null
          ? (json['feedTypes'] as List<dynamic>)
                .map(
                  (item) => AdFeedType.fromJson(item as Map<String, dynamic>),
                )
                .toList()
          : null,
    );
  }

  /// تحويل من كائن Ad إلى JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'adType': adType,
      'title': title,
      if (description != null) 'description': description,
      if (companyName != null) 'companyName': companyName,
      'contact': contact.toJson(),
      'images': images,
      'position': position,
      'date': date?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'isActive': isActive,
      // نضيف الحقول الاختيارية فقط لو موجودة
      if (products != null)
        'products': products!.map((item) => item.toJson()).toList(),
      if (items != null) 'items': items!.map((item) => item.toJson()).toList(),
      if (feedTypes != null)
        'feedTypes': feedTypes!.map((item) => item.toJson()).toList(),
    };
  }

  // ============================================================
  // دوال مساعدة
  // ============================================================

  /// رابط الصورة الأولى الكامل (مع عنوان السيرفر)
  /// يُستخدم لعرض صورة الإعلان في الكارد
  String? get firstImageUrl {
    if (images.isEmpty) return null;
    return 'http://10.0.2.2:3000${images.first}';
  }

  /// هل الإعلان فيه منتجات؟
  bool get hasProducts => products != null && products!.isNotEmpty;

  /// هل الإعلان فيه معدات؟
  bool get hasItems => items != null && items!.isNotEmpty;

  /// هل الإعلان فيه أنواع علف؟
  bool get hasFeedTypes => feedTypes != null && feedTypes!.isNotEmpty;
}

// ============================================================
// 3. نموذج بيانات التواصل
// ============================================================
/// يحتوي على أرقام الهاتف، الروابط، العنوان، وجهات اتصال أخرى
class AdContact {
  /// أرقام الهاتف
  final List<String> phones;

  /// روابط التواصل (فيسبوك، واتساب، موقع إلكتروني، إيميل)
  final List<String> links;

  /// عنوان الشركة/المعلن
  final String address;

  /// جهات اتصال أخرى
  final List<String> otherContacts;

  AdContact({
    required this.phones,
    required this.links,
    required this.address,
    required this.otherContacts,
  });

  /// مُنشئ لإنشاء كائن فارغ (لو مفيش بيانات تواصل)
  factory AdContact.empty() {
    return AdContact(phones: [], links: [], address: '', otherContacts: []);
  }

  /// تحويل من JSON إلى كائن AdContact
  factory AdContact.fromJson(Map<String, dynamic> json) {
    return AdContact(
      // قائمة أرقام الهاتف
      phones:
          (json['phones'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      // قائمة الروابط
      links:
          (json['links'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
      // العنوان
      address: json['address'] as String? ?? '',
      // جهات اتصال أخرى
      otherContacts:
          (json['otherContacts'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن AdContact إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'phones': phones,
      'links': links,
      'address': address,
      'otherContacts': otherContacts,
    };
  }
}

// ============================================================
// 4. نموذج منتج داخل الإعلان
// ============================================================
/// يُستخدم في إعلانات الأدوية والتجهيزات والمطهرات
/// كل منتج له اسم وسعر وتاريخ سعر وتفاصيل وصور
class AdProduct {
  /// اسم المنتج
  final String name;

  /// سعر المنتج (يمكن يكون 0 لو مفيش سعر)
  final num price;

  /// تاريخ السعر (بصيغة YYYY-MM-DD)
  final String? priceDate;

  /// تفاصيل المنتج
  final String? details;

  /// صور المنتج (مسارات على السيرفر)
  final List<String> images;

  AdProduct({
    required this.name,
    required this.price,
    this.priceDate,
    this.details,
    required this.images,
  });

  /// تحويل من JSON إلى كائن AdProduct
  factory AdProduct.fromJson(Map<String, dynamic> json) {
    return AdProduct(
      name: json['name'] as String? ?? '',
      // السعر ممكن يكون int أو double
      price: json['price'] as num? ?? 0,
      priceDate: json['priceDate'] as String?,
      details: json['details'] as String?,
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن AdProduct إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      if (priceDate != null) 'priceDate': priceDate,
      if (details != null) 'details': details,
      'images': images,
    };
  }
}

// ============================================================
// 5. نموذج عنصر/معدة داخل الإعلان
// ============================================================
/// يُستخدم في إعلانات المعدات
/// كل عنصر له اسم وتفاصيل وسعر وصور
class AdItem {
  /// اسم المعدة/العنصر
  final String name;

  /// تفاصيل المعدة
  final String? details;

  /// سعر المعدة
  final num price;

  /// صور المعدة (مسارات على السيرفر)
  final List<String> images;

  AdItem({
    required this.name,
    this.details,
    required this.price,
    required this.images,
  });

  /// تحويل من JSON إلى كائن AdItem
  factory AdItem.fromJson(Map<String, dynamic> json) {
    return AdItem(
      name: json['name'] as String? ?? '',
      details: json['details'] as String?,
      price: json['price'] as num? ?? 0,
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن AdItem إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (details != null) 'details': details,
      'price': price,
      'images': images,
    };
  }
}

// ============================================================
// 6. نموذج نوع علف داخل الإعلان
// ============================================================
/// يُستخدم في إعلانات العلف
/// كل نوع علف له بيانات غذائية (بروتين، طاقة، ألياف) وتركيبات
class AdFeedType {
  /// نوع العلف (بادي، نامي، ناهي، مخصص)
  final String type;

  /// اسم النوع المخصص (يظهر فقط لما type = "مخصص")
  final String? customType;

  /// سعر العلف بالجنيه
  final num price;

  /// تاريخ السعر (بصيغة YYYY-MM-DD)
  final String? priceDate;

  /// وصف نوع العلف
  final String? description;

  /// نسبة البروتين
  final num protein;

  /// نسبة الطاقة
  final num energy;

  /// نسبة الألياف
  final num fiber;

  /// تركيبات العلف (قائمة من اسم وقيمة)
  final List<AdComposition> compositions;

  /// صور نوع العلف (مسارات على السيرفر)
  final List<String> images;

  AdFeedType({
    required this.type,
    this.customType,
    required this.price,
    this.priceDate,
    this.description,
    required this.protein,
    required this.energy,
    required this.fiber,
    required this.compositions,
    required this.images,
  });

  /// الاسم المعروض للنوع (لو مخصص يعرض customType)
  String get displayName {
    if (type == 'مخصص' && customType != null && customType!.isNotEmpty) {
      return customType!;
    }
    return type;
  }

  /// تحويل من JSON إلى كائن AdFeedType
  factory AdFeedType.fromJson(Map<String, dynamic> json) {
    return AdFeedType(
      type: json['type'] as String? ?? '',
      customType: json['customType'] as String?,
      price: json['price'] as num? ?? 0,
      priceDate: json['priceDate'] as String?,
      description: json['description'] as String?,
      // القيم الغذائية - لو مش موجودة نحط 0
      protein: json['protein'] as num? ?? 0,
      energy: json['energy'] as num? ?? 0,
      fiber: json['fiber'] as num? ?? 0,
      // تركيبات العلف - مصفوفة من AdComposition
      compositions:
          (json['compositions'] as List<dynamic>?)
              ?.map(
                (item) => AdComposition.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      // صور نوع العلف
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن AdFeedType إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (customType != null) 'customType': customType,
      'price': price,
      if (priceDate != null) 'priceDate': priceDate,
      if (description != null) 'description': description,
      'protein': protein,
      'energy': energy,
      'fiber': fiber,
      'compositions': compositions.map((item) => item.toJson()).toList(),
      'images': images,
    };
  }
}

// ============================================================
// 7. نموذج تركيبة علف
// ============================================================
/// يمثل مكون واحد في تركيبة العلف (مثلاً: ذرة = 40)
class AdComposition {
  /// اسم المكون (مثل: ذرة، صويا، إلخ)
  final String name;

  /// قيمة/نسبة المكون
  final num value;

  AdComposition({required this.name, required this.value});

  /// تحويل من JSON إلى كائن AdComposition
  factory AdComposition.fromJson(Map<String, dynamic> json) {
    return AdComposition(
      name: json['name'] as String? ?? '',
      value: json['value'] as num? ?? 0,
    );
  }

  /// تحويل من كائن AdComposition إلى JSON
  Map<String, dynamic> toJson() {
    return {'name': name, 'value': value};
  }
}
