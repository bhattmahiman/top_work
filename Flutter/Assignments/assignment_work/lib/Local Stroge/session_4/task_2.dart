import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Task2 extends StatefulWidget {
  const Task2({super.key});

  @override
  State<Task2> createState() => _Task2State();
}

class _Task2State extends State<Task2> {
  Database? db;

  List<Map<String, dynamic>> columns = [];
  bool isLoading = true;
  String dbPath = '';

  @override
  void initState() {
    super.initState();
    openExpenseDatabase();
  }

  Future<void> openExpenseDatabase() async {
    try {
      String folder = await getDatabasesPath();
      dbPath = join(folder, 'expense_tracker.db');

      db = await openDatabase(
        dbPath,

        // Upgrade database version
        version: 2,

        // Fresh database creation
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS expenses (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              amount REAL NOT NULL,
              category TEXT NOT NULL,
              date TEXT NOT NULL,
              note TEXT
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS categories (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL UNIQUE
            )
          ''');
        },

        // Existing database migration
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE expenses ADD COLUMN note TEXT');
          }
        },
      );

      await getTableColumns();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Database Error: $e');
    }
  }

  Future<void> getTableColumns() async {
    List<Map<String, dynamic>> result = await db!.rawQuery(
      'PRAGMA table_info(expenses)',
    );

    if (!mounted) return;

    setState(() {
      columns = result;
      isLoading = false;
    });
  }

  @override
  void dispose() {
    db?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Migration'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Database ready',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const Text('Database Version: 2'),

                  const SizedBox(height: 10),

                  const Text(
                    'Expenses Table Schema',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: ListView(
                      children: columns.map((column) {
                        return Card(
                          child: ListTile(
                            title: Text(
                              '${column['name']} (${column['type']})',
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const Text(
                    'Database Path:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  SelectableText(dbPath),
                ],
              ),
            ),
    );
  }
}
