class FoodItem {
  String name;
  double price;
  String description;

  FoodItem({
    required this.name,
    required this.price,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {'name': name, 'price': price, 'description': description};
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      description: map['description'] as String,
    );
  }
}
