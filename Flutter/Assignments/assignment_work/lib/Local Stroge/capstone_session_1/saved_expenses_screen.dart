import 'package:assignment_work/models/expense.dart';
import 'package:flutter/material.dart';
import 'package:assignment_work/database/database_helper.dart';
import 'package:assignment_work/models/favorite_item.dart';

class SavedExpensesScreen extends StatefulWidget {
  const SavedExpensesScreen({super.key});

  @override
  State<SavedExpensesScreen> createState() => _SavedExpensesScreenState();
}

class _SavedExpensesScreenState extends State<SavedExpensesScreen> {
  List<FavoriteItem> favorites = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  // Load saved favorites from SQLite.
  Future<void> loadFavorites() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await DatabaseHelper.instance.getFavorites();

      if (!mounted) return;

      setState(() {
        favorites = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading favorites: $e')));
    }
  }

  // Remove a favorite.
  Future<void> removeFavorite(FavoriteItem favorite) async {
    await DatabaseHelper.instance.removeFavorite(favorite.expenseId);

    await loadFavorites();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${favorite.title} removed from favorites')),
    );
  }

  Future<void> addAgain(FavoriteItem favorite) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final expense = Expense(
        title: favorite.title,
        amount: favorite.amount,
        category: favorite.category,
        date: today,
      );

      await DatabaseHelper.instance.insertExpense(expense);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to today')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add expense: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Expenses'), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
          ? const Center(child: Text('No saved expenses yet.'))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final favorite = favorites[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: Text(favorite.title),
                    subtitle: Text(
                      '${favorite.category}\n'
                      'Saved: ${favorite.savedOn}',
                    ),
                    isThreeLine: true,

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${favorite.amount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => addAgain(favorite),
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: Colors.green,
                          ),
                          tooltip: 'Add again',
                        ),
                        IconButton(
                          onPressed: () => removeFavorite(favorite),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          tooltip: 'Remove favorite',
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
