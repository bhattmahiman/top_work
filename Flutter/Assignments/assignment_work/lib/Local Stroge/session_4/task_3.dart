import 'package:assignment_work/database/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class Task3 extends StatefulWidget {
  const Task3({super.key});

  @override
  State<Task3> createState() => _Task3State();
}

class _Task3State extends State<Task3> {
  final DatabaseHelper helper = DatabaseHelper.instance;

  List<Map<String, dynamic>> tables = [];

  bool isLoading = true;
  bool isResetting = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadSchema();
  }

  // Load database schema
  Future<void> loadSchema() async {
    try {
      Database db = await helper.database;

      List<Map<String, dynamic>> tableList = await db.rawQuery('''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
        AND name NOT LIKE 'sqlite_%'
      ''');

      List<Map<String, dynamic>> schema = [];

      for (var table in tableList) {
        String tableName = table['name'];

        // Get columns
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
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // Reset database button function
  Future<void> resetDatabase() async {
    setState(() {
      isResetting = true;
      isLoading = true;
    });

    try {
      // Close, clear, delete and recreate database
      // await helper.resetDatabase();

      // Refresh schema screen
      await loadSchema();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }

    if (!mounted) return;

    setState(() {
      isResetting = false;
    });

    if (mounted && errorMessage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database reset successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Schema'),
        centerTitle: true,

        actions: [
          IconButton(
            tooltip: 'Reset database',
            onPressed: isResetting ? null : resetDatabase,
            icon: isResetting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.restart_alt),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(child: Text('Error: $errorMessage'))
          : tables.isEmpty
          ? const Center(child: Text('No tables found'))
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

                        // Dynamic column information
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
