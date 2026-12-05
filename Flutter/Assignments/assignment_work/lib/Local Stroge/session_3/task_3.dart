import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class Task3 extends StatefulWidget {
  final Database db;

  const Task3({super.key, required this.db});

  @override
  State<Task3> createState() => _Task3State();
}

class _Task3State extends State<Task3> {
  List<Map<String, dynamic>> tables = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadSchema();
  }

  Future<void> loadSchema() async {
    try {
      // Ensure both tables exist
      await widget.db.execute('''
        CREATE TABLE IF NOT EXISTS expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          category TEXT NOT NULL,
          date TEXT NOT NULL
        )
      ''');

      await widget.db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE
        )
      ''');

      // Get all user-created table names
      List<Map<String, dynamic>> tableList = await widget.db.rawQuery('''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
        AND name NOT LIKE 'sqlite_%'
      ''');

      List<Map<String, dynamic>> schema = [];

      for (var table in tableList) {
        String tableName = table['name'];

        // Get columns dynamically
        List<Map<String, dynamic>> columns = await widget.db.rawQuery(
          'PRAGMA table_info($tableName)',
        );

        // Get total rows
        List<Map<String, dynamic>> countResult = await widget.db.rawQuery(
          'SELECT COUNT(*) FROM $tableName',
        );

        int rowCount = Sqflite.firstIntValue(countResult) ?? 0;

        schema.add({'name': tableName, 'columns': columns, 'rows': rowCount});
      }

      if (!mounted) return;

      setState(() {
        tables = schema;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Database Schema'), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(child: Text('Error: $errorMessage'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: tables.length,
              itemBuilder: (context, index) {
                var table = tables[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 15),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          table['name'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Divider(),

                        // Display columns dynamically
                        ...List.generate(table['columns'].length, (
                          columnIndex,
                        ) {
                          var column = table['columns'][columnIndex];

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Text(
                              '${column['name']} (${column['type']})',
                              style: const TextStyle(fontSize: 16),
                            ),
                          );
                        }),

                        const Divider(),

                        // Display row count
                        Text(
                          'Rows: ${table['rows']}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
