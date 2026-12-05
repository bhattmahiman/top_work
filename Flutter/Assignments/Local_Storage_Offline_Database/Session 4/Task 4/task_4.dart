import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../../database/database_helper.dart';

class Task4 extends StatefulWidget {
  const Task4({super.key});

  @override
  State<Task4> createState() => _Task4State();
}

class _Task4State extends State<Task4> {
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
      // Get shared database instance
      Database db = await DatabaseHelper.instance.database;

      // Get table names
      List<Map<String, dynamic>> tableList = await db.rawQuery('''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
        AND name NOT LIKE 'sqlite_%'
      ''');

      List<Map<String, dynamic>> schema = [];

      for (var table in tableList) {
        String tableName = table['name'];

        // Get table columns
        List<Map<String, dynamic>> columns = await db.rawQuery(
          'PRAGMA table_info($tableName)',
        );

        // Get row count
        List<Map<String, dynamic>> countResult = await db.rawQuery(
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
      appBar: AppBar(
        title: const Text('Expense Tracker Schema'),
        centerTitle: true,
      ),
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

                        // Dynamic columns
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

                        Text(
                          'Rows: ${table['rows']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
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
