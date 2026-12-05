import 'package:assignment_work/Local%20Stroge/session_5/add_expense_screen.dart';
import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/expense.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> expenses = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  // Load expenses from SQLite
  Future<void> loadExpenses() async {
    List<Expense> data = await DatabaseHelper.instance.getExpenses();

    if (!mounted) return;

    setState(() {
      expenses = data;
      isLoading = false;
    });
  }

  // Open Add Expense screen
  Future<void> openAddScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
    );

    // Refresh expenses after returning
    loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker'), centerTitle: true),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : expenses.isEmpty
          ? const Center(
              child: Text('No expenses found', style: TextStyle(fontSize: 18)),
            )
          : ListView.builder(
              itemCount: expenses.length,
              padding: const EdgeInsets.all(10),
              itemBuilder: (context, index) {
                Expense expense = expenses[index];

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        expense.title.isNotEmpty
                            ? expense.title[0].toUpperCase()
                            : '?',
                      ),
                    ),

                    title: Text(
                      expense.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Text('${expense.category}\n${expense.date}'),

                    isThreeLine: true,

                    trailing: Text(
                      '₹${expense.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}
