import 'package:assignment_work/models/expense.dart';

void runExpenseDemo() {
  // Create Expense object
  Expense expense = Expense(
    title: 'Auto fare',
    amount: 85,
    category: 'Travel',
    date: '2026-11-02',
  );

  // Convert object into Map
  Map<String, dynamic> expenseMap = expense.toMap();

  print('Expense Map:');
  print(expenseMap);

  // Convert Map back into Expense object
  Expense newExpense = Expense.fromMap(expenseMap);

  print('Expense Object:');
  print(newExpense);
}
