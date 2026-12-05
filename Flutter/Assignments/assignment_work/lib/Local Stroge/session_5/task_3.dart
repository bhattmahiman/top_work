import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/expense.dart';
import 'add_expense_screen.dart';

class Task3 extends StatefulWidget {
  const Task3({super.key});

  @override
  State<Task3> createState() => _Task3State();
}

class _Task3State extends State<Task3> {
  List<Expense> expenses = [];

  String selectedCategory = 'All';
  bool isLoading = true;

  final List<String> categories = [
    'All',
    'Food',
    'Travel',
    'Bills',
    'Car',
    'Bike',
  ];

  @override
  void initState() {
    super.initState();
    initializeExpenses();
  }

  Future<void> initializeExpenses() async {
    // await DatabaseHelper.instance.insertSampleExpensesIfMissing();

    await loadExpenses();
  }

  Future<void> loadExpenses() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final data = await DatabaseHelper.instance.getExpenses(
      category: selectedCategory == 'All' ? null : selectedCategory,
    );

    if (!mounted) return;

    setState(() {
      expenses = data;
      isLoading = false;
    });
  }

  Future<void> selectCategory(String category) async {
    setState(() {
      selectedCategory = category;
    });

    await loadExpenses();
  }

  Future<void> openAddExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
    );

    await loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) {
                final isSelected = selectedCategory == category;

                return ElevatedButton(
                  onPressed: () {
                    selectCategory(category);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected
                        ? Colors.blue
                        : Colors.grey.shade300,
                    foregroundColor: isSelected ? Colors.white : Colors.black,
                  ),
                  child: Text(category),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : expenses.isEmpty
                ? const Center(child: Text('No expenses found'))
                : ListView.builder(
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final expense = expenses[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            expense.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${expense.category} • ${expense.date}',
                          ),
                          trailing: Text(
                            '₹${expense.amount.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );

          await loadExpenses();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
