/// Represents a single row of the `orders` table.
class Order {
  /// Null until the row has been inserted (SQLite assigns the id).
  final int? id;
  final String itemName;
  final int quantity;

  const Order({this.id, required this.itemName, required this.quantity});

  /// Converts this order to a map for sqflite.
  /// The id is omitted when null so AUTOINCREMENT can assign it.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'item_name': itemName,
      'quantity': quantity,
    };
  }

  /// Builds an [Order] from a database row.
  factory Order.fromMap(Map<String, Object?> map) {
    return Order(
      id: map['id'] as int?,
      itemName: map['item_name'] as String,
      quantity: map['quantity'] as int,
    );
  }

  Order copyWith({int? id, String? itemName, int? quantity}) {
    return Order(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
    );
  }
}
