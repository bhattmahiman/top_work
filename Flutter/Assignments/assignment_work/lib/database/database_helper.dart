import 'package:assignment_work/models/expense.dart';
import 'package:assignment_work/models/favorite_item.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  int readCalls = 0;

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
      version: 4,

      // Create tables for a fresh database
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT
            synced INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            expense_id INTEGER NOT NULL UNIQUE,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            saved_on TEXT NOT NULL
          )
        ''');
      },

      // Upgrade existing database
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE expenses ADD COLUMN note TEXT');
        }

        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE favorites (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              expense_id INTEGER NOT NULL UNIQUE,
              title TEXT NOT NULL,
              amount REAL NOT NULL,
              category TEXT NOT NULL,
              saved_on TEXT NOT NULL
            )
          ''');
        }

        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE expenses ADD COLUMN synced INTEGER NOT NULL DEFAULT 0',
          );

          await db.execute('ALTER TABLE expenses ADD COLUMN updated_at TEXT');
        }
      },
    );
  }

  // Get expenses from database
  Future<List<Expense>> getExpenses({String? category}) async {
    final db = await database;

    readCalls++;

    print('Read calls: $readCalls');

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

  // Insert sample expenses if missing
  // Future<void> insertSampleExpensesIfMissing() async {
  //   final db = await database;

  //   final List<Expense> samples = [
  //     Expense(
  //       title: 'Lunch',
  //       amount: 150,
  //       category: 'Food',
  //       date: '2026-12-01',
  //     ),
  //     Expense(
  //       title: 'Breakfast',
  //       amount: 80,
  //       category: 'Food',
  //       date: '2026-12-02',
  //     ),
  //     Expense(
  //       title: 'Dinner',
  //       amount: 250,
  //       category: 'Food',
  //       date: '2026-12-03',
  //     ),
  //     Expense(
  //       title: 'Auto Fare',
  //       amount: 120,
  //       category: 'Travel',
  //       date: '2026-12-04',
  //     ),
  //     Expense(
  //       title: 'Bus Ticket',
  //       amount: 40,
  //       category: 'Travel',
  //       date: '2026-12-05',
  //     ),
  //     Expense(
  //       title: 'Train Ticket',
  //       amount: 850,
  //       category: 'Travel',
  //       date: '2026-12-05',
  //     ),
  //     Expense(
  //       title: 'Electricity Bill',
  //       amount: 1200,
  //       category: 'Bills',
  //       date: '2026-12-04',
  //     ),
  //     Expense(
  //       title: 'Mobile Recharge',
  //       amount: 299,
  //       category: 'Bills',
  //       date: '2026-12-05',
  //     ),
  //   ];

  //   for (final expense in samples) {
  //     final existing = await db.query(
  //       'expenses',
  //       columns: ['id'],
  //       where: 'title = ?',
  //       whereArgs: [expense.title],
  //       limit: 1,
  //     );

  //     if (existing.isEmpty) {
  //       await db.insert('expenses', expense.toMap());
  //     }
  //   }
  // }

  // Insert expense into database

  Future<int> insertExpense(Expense expense) async {
    final db = await database;

    final Map<String, dynamic> data = expense.toMap();

    data['synced'] = 0;
    data['updated_at'] = DateTime.now().toIso8601String();

    return await db.insert('expenses', data);
  }

  // Get total spent
  Future<double> getTotalSpent() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(amount) AS total FROM expenses',
    );

    final total = result.first['total'];

    return (total as num?)?.toDouble() ?? 0.0;
  }

  // Update expense

  Future<int> updateExpense(Expense expense) async {
    final db = await database;

    final Map<String, dynamic> data = expense.toMap();

    data['synced'] = 0;
    data['updated_at'] = DateTime.now().toIso8601String();

    return await db.update(
      'expenses',
      data,
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // Delete expense
  Future<int> deleteExpense(int id) async {
    final db = await database;

    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Add favorite
  Future<int> addFavorite(FavoriteItem favorite) async {
    final db = await database;

    return await db.insert('favorites', favorite.toMap());
  }

  // Remove favorite using expense ID
  Future<int> removeFavorite(int expenseId) async {
    final db = await database;

    return await db.delete(
      'favorites',
      where: 'expense_id = ?',
      whereArgs: [expenseId],
    );
  }

  // Get all favorites
  Future<List<FavoriteItem>> getFavorites() async {
    final db = await database;

    final maps = await db.query('favorites', orderBy: 'id DESC');

    return List.generate(maps.length, (i) => FavoriteItem.fromMap(maps[i]));
  }

  Future<int> getPendingSyncCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM expenses WHERE synced = ?',
      [0],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> simulateSync() async {
    final db = await database;

    return await db.update(
      'expenses',
      {'synced': 1},
      where: 'synced = ?',
      whereArgs: [0],
    );
  }
}
