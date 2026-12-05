import 'package:assignment_work/Local%20Stroge/session_3/task_2.dart';
import 'package:assignment_work/Local%20Stroge/session_3/task_3.dart';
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
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 60),
                  SizedBox(height: 15),
                  const Text('Database ready'),
                  SelectableText(dbPath),
                  const SizedBox(height: 20),
                  //task 2
                  // ElevatedButton(
                  //   onPressed: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (context) => SchemaScreen(db: db!),
                  //       ),
                  //     );
                  //   },
                  //   child: const Text('View Database Schema'),
                  // ),

                  //task 3
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Task3(db: db!)),
                      );
                    },
                    child: const Text('View Database Schema'),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
