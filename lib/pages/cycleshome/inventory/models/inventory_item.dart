// models/inventory_item.dart

/// يمثل عنصرًا واحدًا في المخزون
class InventoryItem {
  final int? id;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final DateTime dateAdded;
  final String? notes;
  final double? price;
  final String? supplierName;
  final String? supplierPhone;
  final String? storageLocation;
  final String? receiverName; // الحقل الجديد: اسم المستلم
  final int? targetCycleId; // الحقل الجديد: معرّف الدورة المستهدفة

  InventoryItem({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.dateAdded,
    this.notes,
    this.price,
    this.supplierName,
    this.supplierPhone,
    this.storageLocation,
    this.receiverName, // إضافة الحقل الجديد هنا
    this.targetCycleId, // إضافة الحقل الجديد هنا
  });

  /// تحويل الكائن إلى خريطة
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'dateAdded': dateAdded.toIso8601String(),
      'notes': notes,
      'price': price,
      'supplierName': supplierName,
      'supplierPhone': supplierPhone,
      'storageLocation': storageLocation,
      'receiverName': receiverName, // إضافة الحقل الجديد إلى الخريطة
      'targetCycleId': targetCycleId, // إضافة الحقل الجديد إلى الخريطة
    };
  }

  /// إنشاء كائن من خريطة
  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      quantity: map['quantity'] as double,
      unit: map['unit'] as String,
      dateAdded: DateTime.parse(map['dateAdded'] as String),
      notes: map['notes'] as String?,
      price: map['price'] as double?,
      supplierName: map['supplierName'] as String?,
      supplierPhone: map['supplierPhone'] as String?,
      storageLocation: map['storageLocation'] as String?,
      receiverName: map['receiverName'] as String?, // قراءة الحقل الجديد
      targetCycleId: map['targetCycleId'] as int?, // قراءة الحقل الجديد
    );
  }
}
