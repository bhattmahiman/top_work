class Order {
  int? id;
  String? itemName;
  int? quantity;

  Order({this.id, required this.itemName, required this.quantity});

  Map<String, dynamic> toMap() {
    return {"id": id, "itemName": itemName, "quantity": quantity};
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map["id"] as int,
      itemName: map["itemName"] as String,
      quantity: map["quantity"] as int,
    );
  }
}
