import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/employee.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('employees.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        jobTitle TEXT NOT NULL,
        department TEXT NOT NULL,
        salary INTEGER NOT NULL,
        isFavorite INTEGER NOT NULL
      )
    ''');
  }

  Future<Employee> insertEmployee(Employee employee) async {
    final db = await instance.database;
    final id = await db.insert(
      'employees',
      employee.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return employee.copyWith(id: id);
  }

  Future<List<Employee>> getEmployees() async {
    final db = await instance.database;
    final result = await db.query('employees');
    return result.map((json) => Employee.fromMap(json)).toList();
  }

  Future<int> updateEmployee(Employee employee) async {
    final db = await instance.database;
    return db.update(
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
}