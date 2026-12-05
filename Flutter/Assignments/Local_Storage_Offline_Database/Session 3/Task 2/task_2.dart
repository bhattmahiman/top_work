import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class SchemaScreen extends StatefulWidget {
  final Database db;

  const SchemaScreen({super.key, required this.db});

  @override
  State<SchemaScreen> createState() => _SchemaScreenState();
}

class _SchemaScreenState extends State<SchemaScreen> {
  List<Map<String, dynamic>> tables = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    createCategoryTable();
  }

  Future<void> createCategoryTable() async {
    await widget.db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await getSchema();
  }

  Future<void> getSchema() async {
    List<Map<String, dynamic>> tableList = await widget.db.rawQuery('''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
    ''');

    List<Map<String, dynamic>> schema = [];

    for (var table in tableList) {
      String tableName = table['name'];

      List<Map<String, dynamic>> columns = await widget.db.rawQuery(
        'PRAGMA table_info($tableName)',
      );

      schema.add({'name': tableName, 'columns': columns});
    }

    setState(() {
      tables = schema;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Database Schema')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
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
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
