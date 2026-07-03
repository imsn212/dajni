// database/database_inventory.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inventory_item.dart';

class DatabaseInventory {
  static final DatabaseInventory instance = DatabaseInventory._init();
  static Database? _database;

  DatabaseInventory._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4, // تم تحديث الإصدار إلى 4 لإضافة الحقول الجديدة
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // إنشاء جدول المخزون
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        dateAdded TEXT NOT NULL,
        notes TEXT,
        price REAL,
        supplierName TEXT,
        supplierPhone TEXT,
        storageLocation TEXT,
        receiverName TEXT,
        targetCycleId INTEGER
      )
    ''');
  }

  // ترقية مخطط قاعدة البيانات
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      // استخدام try-catch لتجنب الأخطاء إذا كان العمود موجودًا بالفعل
      try {
        await db.execute('ALTER TABLE inventory ADD COLUMN receiverName TEXT;');
      } catch (e) {
        print('Could not add receiverName column: $e');
      }
       try {
        await db.execute('ALTER TABLE inventory ADD COLUMN targetCycleId INTEGER;');
      } catch (e) {
        print('Could not add targetCycleId column: $e');
      }
    }
  }

  /// إضافة عنصر جديد
  Future<int> addItem(InventoryItem item) async {
    final db = await instance.database;
    return await db.insert('inventory', item.toMap());
  }

  /// جلب كل العناصر
  Future<List<InventoryItem>> getAllItems() async {
    final db = await instance.database;
    final result = await db.query('inventory', orderBy: 'dateAdded DESC');
    return result.map((map) => InventoryItem.fromMap(map)).toList();
  }

  /// تحديث عنصر موجود
  Future<int> updateItem(InventoryItem item) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      return await txn.update(
        'inventory',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
    });
  }

  /// حذف عنصر
  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete(
      'inventory',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// جلب كل الفئات الفريدة
  Future<List<String>> getCategories() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT DISTINCT category FROM inventory');
    return result.map((map) => map['category'] as String).toList();
  }
}
