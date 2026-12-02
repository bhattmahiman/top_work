import 'package:assignment_work/ASSESSMENT/section_D/models/food_order.dart';

import '../database/database_helper.dart';

/// Business-logic layer between the UI and the database.
class OrderService {
  OrderService({DatabaseHelper? helper})
    : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  static const List<Order> _sampleOrders = [
    Order(itemName: 'Margherita Pizza', quantity: 2),
    Order(itemName: 'Veg Burger', quantity: 3),
    Order(itemName: 'Pasta Alfredo', quantity: 1),
    Order(itemName: 'Masala Dosa', quantity: 4),
  ];

  /// Seeds sample data ONLY if the table is empty, so repeated launches
  /// never create duplicates.
  Future<void> seedIfEmpty() async {
    final count = await _helper.countOrders();
    if (count == 0) {
      await _helper.insertOrders(_sampleOrders);
    }
  }

  Future<List<Order>> getOrders() => _helper.getOrders();

  Future<void> updateQuantity(int id, int newQuantity) async {
    await _helper.updateQuantity(id, newQuantity);
  }

  Future<void> deleteOrder(int id) async {
    await _helper.deleteOrder(id);
  }
}
