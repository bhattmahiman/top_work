class Expense {
  int? id;
  String title;
  double amount;
  String category;
  String date;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  // Convert Expense object into Map
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'title': title,
      'amount': amount,
      'category': category,
      'date': date,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  // Convert Map into Expense object
  static Expense fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      category: map['category'],
      date: map['date'],
    );
  }

  @override
  String toString() {
    return 'Expense(id: $id, title: $title, amount: $amount, category: $category, date: $date)';
  }
}
