// ============================================================
// نموذج بيانات بورصة اللحم - Meat Model
// ============================================================
// يحتوي على كلاسين:
// 1. MeatResponse: الاستجابة الكاملة من الـ API
// 2. MeatItem: عنصر واحد من بيانات البورصة
// ============================================================

/// نموذج الاستجابة الكاملة من الـ API
/// يحتوي على حالة النجاح، عدد العناصر، وقائمة البيانات
class MeatResponse {
  /// هل الطلب ناجح؟
  final bool success;

  /// عدد العناصر المرجعة
  final int count;

  /// قائمة عناصر بورصة اللحم
  final List<MeatItem> data;

  // المُنشئ الأساسي
  MeatResponse({
    required this.success,
    required this.count,
    required this.data,
  });

  /// تحويل من JSON إلى كائن MeatResponse
  factory MeatResponse.fromJson(Map<String, dynamic> json) {
    return MeatResponse(
      success: json['success'] as bool? ?? false,
      count: json['count'] as int? ?? 0,
      // تحويل قائمة الـ data من JSON إلى قائمة MeatItem
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => MeatItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// تحويل من كائن MeatResponse إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'count': count,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

/// نموذج عنصر واحد من بورصة اللحم
/// يمثل سجل واحد من أسعار اللحم في البورصة
class MeatItem {
  /// معرف العنصر الفريد من MongoDB
  final String id;

  /// نوع الفراخ (ابيض، بلدي، ساسو... إلخ)
  final String chickenType;

  /// السعر المعلن من البورصة
  final num announcedPrice;

  /// السعر المنفذ فعلياً في السوق
  final num executedPrice;

  /// تاريخ البورصة
  final DateTime? date;

  /// ملاحظات إضافية
  final String notes;

  /// تاريخ إنشاء السجل
  final DateTime? createdAt;

  /// تاريخ آخر تحديث للسجل
  final DateTime? updatedAt;

  /// رقم إصدار المستند في MongoDB
  final int v;

  // المُنشئ الأساسي
  MeatItem({
    required this.id,
    required this.chickenType,
    required this.announcedPrice,
    required this.executedPrice,
    this.date,
    required this.notes,
    this.createdAt,
    this.updatedAt,
    this.v = 0,
  });

  /// تحويل من JSON إلى كائن MeatItem
  /// يتعامل مع التواريخ كـ ISO String ويحولها لـ DateTime
  factory MeatItem.fromJson(Map<String, dynamic> json) {
    return MeatItem(
      // الـ _id من MongoDB
      id: json['_id'] as String? ?? '',
      // نوع الفراخ
      chickenType: json['chickenType'] as String? ?? '',
      // السعر المعلن - يمكن أن يكون int أو double
      announcedPrice: json['announcedPrice'] as num? ?? 0,
      // السعر المنفذ - يمكن أن يكون int أو double
      executedPrice: json['executedPrice'] as num? ?? 0,
      // تحويل تاريخ البورصة من ISO String
      date: json['date'] != null
          ? DateTime.tryParse(json['date'] as String)
          : null,
      // الملاحظات
      notes: json['notes'] as String? ?? '',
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

  /// تحويل من كائن MeatItem إلى JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'chickenType': chickenType,
      'announcedPrice': announcedPrice,
      'executedPrice': executedPrice,
      'date': date?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}
