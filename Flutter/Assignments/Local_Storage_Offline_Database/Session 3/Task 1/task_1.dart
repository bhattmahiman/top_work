import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class Task1 extends StatefulWidget {
  const Task1({super.key});

  @override
  State<Task1> createState() => _Task1State();
}

class _Task1State extends State<Task1> {
  Database? db;
  String dbPath = "";
  bool isReady = false;

  @override
  void initState() {
    super.initState();
    createDatabase();
  }

  Future<void> createDatabase() async {
    String folder = await getDatabasesPath();
    String path = '$folder/expense_tracker.db';

    db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );

    setState(() {
      dbPath = db!.path;
      isReady = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      body: Center(
        child: isReady
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 60,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Database ready',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text('Database Path:'),
                    SelectableText(dbPath, textAlign: TextAlign.center),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
