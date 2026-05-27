import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/expense_record.dart';
import '../models/persona.dart';

class ExpenseStore {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'cybermom.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id TEXT PRIMARY KEY,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            timestamp TEXT NOT NULL,
            comment TEXT NOT NULL DEFAULT '',
            emotion TEXT NOT NULL DEFAULT 'gentle'
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_expenses_timestamp ON expenses(timestamp DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_expenses_category ON expenses(category)',
        );
        await _createCustomPersonasTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createCustomPersonasTable(db);
        }
      },
    );
  }

  Future<void> _createCustomPersonasTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_personas (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        prompt TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ==================== 自定义人格 CRUD ====================

  Future<void> saveCustomPersona(Persona persona) async {
    final db = await database;
    await db.insert(
      'custom_personas',
      persona.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Persona>> getCustomPersonas() async {
    final db = await database;
    final results = await db.query(
      'custom_personas',
      orderBy: 'created_at ASC',
    );
    return results.map((map) => Persona.fromMap(map)).toList();
  }

  Future<void> updateCustomPersona(Persona persona) async {
    final db = await database;
    await db.update(
      'custom_personas',
      persona.toMap(),
      where: 'id = ?',
      whereArgs: [persona.id],
    );
  }

  Future<void> deleteCustomPersona(String id) async {
    final db = await database;
    await db.delete('custom_personas', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> saveExpense(ExpenseRecord record) async {
    final db = await database;
    await db.insert(
      'expenses',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ExpenseRecord>> getExpenses({int? limit, int? offset}) async {
    final db = await database;
    final results = await db.query(
      'expenses',
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );
    return results.map((map) => ExpenseRecord.fromMap(map)).toList();
  }

  Future<List<ExpenseRecord>> getRecentExpenses(int count) async {
    return getExpenses(limit: count);
  }

  Future<List<ExpenseRecord>> getAllExpenses() async {
    final db = await database;
    final results = await db.query('expenses', orderBy: 'timestamp DESC');
    return results.map((map) => ExpenseRecord.fromMap(map)).toList();
  }

  Future<void> updateExpense(String id, Map<String, dynamic> patch) async {
    final db = await database;
    await db.update(
      'expenses',
      patch,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getExpenseCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM expenses');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
