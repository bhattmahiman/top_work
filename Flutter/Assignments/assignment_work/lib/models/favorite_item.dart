class FavoriteItem {
  int? id;
  int expenseId;
  String title;
  double amount;
  String category;
  String savedOn;

  FavoriteItem({
    this.id,
    required this.expenseId,
    required this.title,
    required this.amount,
    required this.category,
    required this.savedOn,
  });

  Map<String, dynamic> toMap() {
    return {
      'expense_id': expenseId,
      'title': title,
      'amount': amount,
      'category': category,
      'saved_on': savedOn,
    };
  }

  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      id: map['id'] as int?,
      expenseId: map['expense_id'] as int,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      savedOn: map['saved_on'] as String,
    );
  }
}
