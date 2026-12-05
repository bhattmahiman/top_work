import 'package:assignment_work/models/expense.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Private constructor
  DatabaseHelper._privateConstructor();

  // Single shared instance
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // Database variable
  Database? _database;

  // Database getter
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  Future<Database> _initDatabase() async {
    String folder = await getDatabasesPath();
    String path = join(folder, 'expense_tracker.db');

    return await openDatabase(
      path,
      version: 1,

      onCreate: (db, version) async {
        // Create expenses table
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');

        // Create categories table
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');
      },
    );
  }

  // Get all expenses from database

  Future<List<Expense>> getExpenses({String? category}) async {
    final db = await database;

    final List<Map<String, dynamic>> maps;

    if (category == null || category == 'All') {
      maps = await db.query('expenses', orderBy: 'id DESC');
    } else {
      maps = await db.query(
        'expenses',
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'id DESC',
      );
    }

    return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
  }

  // Insert expense into database
  Future<int> insertExpense(Expense expense) async {
    final db = await database;

    return await db.insert('expenses', expense.toMap());
  }
}
