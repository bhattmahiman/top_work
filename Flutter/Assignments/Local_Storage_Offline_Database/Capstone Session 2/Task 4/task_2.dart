import 'package:assignment_work/Local%20Stroge/capstone_session_1/saved_expenses_screen.dart';
import 'package:assignment_work/Local%20Stroge/session_5/add_expense_screen.dart';
import 'package:assignment_work/widgets/empty_state.dart';
import 'package:flutter/material.dart';

import 'package:assignment_work/database/database_helper.dart';
import 'package:assignment_work/models/expense.dart';
import 'package:assignment_work/models/favorite_item.dart';

class Task2 extends StatefulWidget {
  const Task2({super.key});

  @override
  State<Task2> createState() => _Task2State();
}

class _Task2State extends State<Task2> {
  List<Expense> expenses = [];

  // Stores the IDs of expenses saved as favorites.
  Set<int> favoriteExpenseIds = {};

  Set<int> updatingFavoriteIds = {};

  double totalSpent = 0.0;
  bool _loading = true;
  int pendingSyncCount = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  // Load expenses and favorite IDs together.

  Future<void> _refresh() async {
    _loading = true;
    _error = null;

    List<Expense> loadedExpenses = [];
    Set<int> loadedFavoriteIds = {};
    double loadedTotal = 0.0;
    int loadedPendingCount = 0;
    String? errorMessage;

    try {
      // Load all expenses.
      loadedExpenses = await DatabaseHelper.instance.getExpenses();

      // Load saved expense IDs.
      final favoriteData = await DatabaseHelper.instance.getFavorites();

      loadedFavoriteIds = favoriteData
          .map((favorite) => favorite.expenseId)
          .toSet();

      // Calculate total spent.
      for (final expense in loadedExpenses) {
        loadedTotal += expense.amount;
      }

      // Load pending sync count.
      loadedPendingCount = await DatabaseHelper.instance.getPendingSyncCount();

      // Print sync information for testing.
      for (final expense in loadedExpenses) {
        print('Title: ${expense.title}');
        print('Synced: ${expense.synced}');
        print('Updated At: ${expense.updatedAt}');
        print('------------------------');
      }
    } catch (e) {
      errorMessage = 'Error loading expenses: $e';
    }

    if (!mounted) return;

    // Update all Home state in one setState call.
    setState(() {
      if (errorMessage == null) {
        expenses = loadedExpenses;
        favoriteExpenseIds = loadedFavoriteIds;
        totalSpent = loadedTotal;
        pendingSyncCount = loadedPendingCount;
      }

      _error = errorMessage;
      _loading = false;
    });
  }

  // Save or remove an expense from favorites.
  Future<void> toggleFavorite(Expense expense) async {
    if (expense.id == null) return;

    final int expenseId = expense.id!;

    // Prevent repeated taps while the database operation runs.
    if (updatingFavoriteIds.contains(expenseId)) return;

    setState(() {
      updatingFavoriteIds.add(expenseId);
    });

    try {
      if (favoriteExpenseIds.contains(expenseId)) {
        await DatabaseHelper.instance.removeFavorite(expenseId);

        if (!mounted) return;

        setState(() {
          favoriteExpenseIds.remove(expenseId);
        });
      } else {
        final favorite = FavoriteItem(
          expenseId: expenseId,
          title: expense.title,
          amount: expense.amount,
          category: expense.category,
          savedOn: DateTime.now().toIso8601String(),
        );

        await DatabaseHelper.instance.addFavorite(favorite);

        if (!mounted) return;

        setState(() {
          favoriteExpenseIds.add(expenseId);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Favorite operation failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          updatingFavoriteIds.remove(expenseId);
        });
      }
    }
  }

  Future<void> runSimulatedSync() async {
    try {
      final updatedRows = await DatabaseHelper.instance.simulateSync();

      await _refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$updatedRows expenses synced successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sync failed: $e')));
    }
  }

  Future<void> openAddExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
    );

    await _refresh();
  }

  Future<void> openEditExpense(Expense expense) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(expense: expense),
      ),
    );

    await _refresh();
  }

  Future<void> deleteExpense(Expense expense) async {
    if (expense.id == null) return;

    final deletedExpense = expense;

    await DatabaseHelper.instance.deleteExpense(expense.id!);

    await _refresh();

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

            await _refresh();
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

        final bool isFavorite =
            expense.id != null && favoriteExpenseIds.contains(expense.id);

        final bool isUpdating =
            expense.id != null && updatingFavoriteIds.contains(expense.id);

        return Card(
          color: expense.synced == 0 ? Colors.yellow[200] : null,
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
                  onPressed: isUpdating ? null : () => toggleFavorite(expense),
                  icon: isUpdating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isFavorite ? Icons.star : Icons.star_border,
                          color: isFavorite ? Colors.amber : null,
                        ),
                ),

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
      return EmptyState(
        icon: Icons.receipt_long,
        message: 'No expenses yet.',
        buttonLabel: 'Add expense',
        onButtonPressed: openAddExpense,
      );
    }

    return buildExpenseList();
  }

  Future<void> openSavedExpenses() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedExpensesScreen()),
    );

    // Reload expenses and favorite IDs after returning.
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: openSavedExpenses,
            icon: const Icon(Icons.star),
            tooltip: 'Saved Expenses',
          ),
        ],
      ),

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

                  const SizedBox(height: 12),

                  Text(
                    'Pending sync: $pendingSyncCount',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton.icon(
                    onPressed: pendingSyncCount == 0 ? null : runSimulatedSync,
                    icon: const Icon(Icons.sync),
                    label: const Text('Simulate sync'),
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
