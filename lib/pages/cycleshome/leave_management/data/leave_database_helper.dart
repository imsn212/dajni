import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/leave_settings.dart';
import 'models/leave_record.dart';
import 'models/employee.dart';
import 'models/work_record.dart';

class LeaveDatabaseHelper {
  static final LeaveDatabaseHelper instance = LeaveDatabaseHelper._init();
  static Database? _database;

  LeaveDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('leave_management_multi.db');
    await _performMigrations(_database!);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _performMigrations(Database db) async {
    // 1. Check/Add last_work_days_cache to employees
    try {
      await db.execute(
        'ALTER TABLE employees ADD COLUMN last_work_days_cache INTEGER DEFAULT 0',
      );
    } catch (_) {
      // Ignore if exists
    }

    // 2. Check/Add prior_work_days to leave_records
    try {
      await db.execute(
        'ALTER TABLE leave_records ADD COLUMN prior_work_days INTEGER',
      );
    } catch (_) {
      // Ignore if exists
    }

    // 3. Create work_records table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS work_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        total_days REAL NOT NULL,
        notes TEXT,
        FOREIGN KEY (employee_id) REFERENCES employees (id) ON DELETE CASCADE
      )
    ''');
  }

  Future _createDB(Database db, int version) async {
    // 1. Settings Table
    await db.execute('''
      CREATE TABLE leave_settings (
        id INTEGER PRIMARY KEY,
        attendance_days_per_leave REAL NOT NULL,
        leave_reward_days REAL NOT NULL
      )
    ''');

    // Initialize default settings
    await db.insert('leave_settings', LeaveSettings.defaults().toMap());

    // 2. Employees Table
    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        job_title TEXT NOT NULL,
        start_date TEXT NOT NULL,
        current_status TEXT NOT NULL,
        manual_adjustments REAL DEFAULT 0,
        last_leave_start_date TEXT,
        last_leave_end_date TEXT,
        total_days_spent_on_leave REAL DEFAULT 0,
        initial_attendance_days REAL DEFAULT 0
      )
    ''');

    // 3. Records Table (History of Leave/Attendance)
    // Linked to employee
    await db.execute('''
      CREATE TABLE leave_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        days_used REAL,
        notes TEXT,
        FOREIGN KEY (employee_id) REFERENCES employees (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- Settings CRUD ---
  Future<LeaveSettings> getSettings() async {
    final db = await instance.database;
    final maps = await db.query('leave_settings');
    if (maps.isNotEmpty) {
      return LeaveSettings.fromMap(maps.first);
    } else {
      return LeaveSettings.defaults();
    }
  }

  Future<int> updateSettings(LeaveSettings settings) async {
    final db = await instance.database;
    return await db.update(
      'leave_settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [1], // Singleton
    );
  }

  // --- Employees CRUD ---
  Future<int> addEmployee(Employee employee) async {
    final db = await instance.database;
    return await db.insert('employees', employee.toMap());
  }

  Future<int> updateEmployee(Employee employee) async {
    final db = await instance.database;
    return await db.update(
      'employees',
      employee.toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  Future<int> deleteEmployee(int id) async {
    final db = await instance.database;
    return await db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Employee>> getAllEmployees() async {
    final db = await instance.database;
    final result = await db.query('employees', orderBy: 'id ASC');
    return result.map((map) => Employee.fromMap(map)).toList();
  }

  Future<Employee?> getEmployeeById(int id) async {
    final db = await instance.database;
    final maps = await db.query('employees', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Employee.fromMap(maps.first);
    return null;
  }

  // --- Records CRUD ---
  Future<int> addRecord(LeaveRecord record) async {
    final db = await instance.database;
    return await db.insert('leave_records', record.toMap());
  }

  Future<List<LeaveRecord>> getRecordsForEmployee(int employeeId) async {
    final db = await instance.database;
    final result = await db.query(
      'leave_records',
      where: 'employee_id = ?',
      whereArgs: [employeeId],
      orderBy: 'start_date DESC',
    );
    return result.map((map) => LeaveRecord.fromMap(map)).toList();
  }

  // --- Work Records CRUD ---
  Future<int> addWorkRecord(WorkRecord record) async {
    final db = await instance.database;
    return await db.insert('work_records', record.toMap());
  }

  Future<List<WorkRecord>> getWorkRecordsForEmployee(int employeeId) async {
    final db = await instance.database;
    final result = await db.query(
      'work_records',
      where: 'employee_id = ?',
      whereArgs: [employeeId],
      orderBy: 'start_date DESC',
    );
    return result.map((map) => WorkRecord.fromMap(map)).toList();
  }
}
