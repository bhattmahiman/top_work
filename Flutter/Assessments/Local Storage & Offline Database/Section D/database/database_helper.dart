import 'package:assignment_work/ASSESSMENT/section_D/models/food_order.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Low-level SQLite access. Knows about SQL, nothing about the UI.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'food_orders.db';
  static const int _dbVersion = 1;
  static const String tableOrders = 'orders';

  Database? _database;

  /// Lazily opens the database; reuses the same connection afterwards.
  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    final db = await _initDatabase();
    _database = db;
    return db;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableOrders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            item_name TEXT NOT NULL,
            quantity INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  /// Number of rows in the orders table.
  Future<int> countOrders() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM $tableOrders');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> insertOrder(Order order) async {
    final db = await database;
    return db.insert(tableOrders, order.toMap());
  }

  /// Inserts many orders in one transaction (all-or-nothing).
  Future<void> insertOrders(List<Order> orders) async {
    final db = await database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final order in orders) {
        batch.insert(tableOrders, order.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Order>> getOrders() async {
    final db = await database;
    final rows = await db.query(tableOrders, orderBy: 'id ASC');
    return rows.map(Order.fromMap).toList();
  }

  Future<int> updateQuantity(int id, int quantity) async {
    final db = await database;
    return db.update(
      tableOrders,
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteOrder(int id) async {
    final db = await database;
    return db.delete(tableOrders, where: 'id = ?', whereArgs: [id]);
  }
}
