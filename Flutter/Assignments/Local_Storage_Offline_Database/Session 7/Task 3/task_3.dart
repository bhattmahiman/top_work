import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/expense.dart';
import '../session_5/add_expense_screen.dart';

class Task3 extends StatefulWidget {
  const Task3({super.key});

  @override
  State<Task3> createState() => _Task3State();
}

class _Task3State extends State<Task3> {
  List<Expense> expenses = [];
  double totalSpent = 0.0;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
    });

    try {
      // Temporarily uncomment this line to test the spinner.
      // await Future.delayed(const Duration(seconds: 2));

      final expenseData = await DatabaseHelper.instance.getExpenses();

      double total = 0.0;

      for (final expense in expenseData) {
        total += expense.amount;
      }

      if (!mounted) return;

      setState(() {
        expenses = expenseData;
        totalSpent = total;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading expenses: $e')));
    }
  }

  Future<void> openAddExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
    );

    await loadExpenses();
  }

  Future<void> openEditExpense(Expense expense) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(expense: expense),
      ),
    );

    await loadExpenses();
  }

  Future<void> deleteExpense(Expense expense) async {
    if (expense.id == null) return;

    final deletedExpense = expense;

    await DatabaseHelper.instance.deleteExpense(expense.id!);
    await loadExpenses();

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${deletedExpense.title}'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            await DatabaseHelper.instance.insertExpense(deletedExpense);
            await loadExpenses();
          },
        ),
      ),
    );
  }

  Widget buildExpenseList() {
    return ListView.builder(
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: ListTile(
            onTap: () => openEditExpense(expense),
            leading: const Icon(Icons.edit),
            title: Text(expense.title),
            subtitle: Text('${expense.category} • ${expense.date}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('₹${expense.amount.toStringAsFixed(2)}'),
                IconButton(
                  onPressed: () => deleteExpense(expense),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (expenses.isEmpty) {
      return const Center(
        child: Text(
          'No expenses yet. Tap + to add one.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return buildExpenseList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker'), centerTitle: true),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Total Spent', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    '₹${totalSpent.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddExpense,
        child: const Icon(Icons.add),
      ),
    );
  }
}
