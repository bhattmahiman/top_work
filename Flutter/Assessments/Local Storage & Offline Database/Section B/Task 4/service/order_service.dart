import 'package:assignment_work/ASSESSMENT/task_4/database/database_helper.dart';
import 'package:assignment_work/ASSESSMENT/task_4/models/order.dart';

class OrderService {
  Future<int> insertOrder(Order order) async {
    final db = await DatabaseHelper.database;

    return await db.insert("orders", order.toMap());
  }

  Future<List<Order>> getAllOrders() async {
    final db = await DatabaseHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      "orders",
      orderBy: "id DESC",
    );

    return List.generate(maps.length, (index) {
      return Order.fromMap(maps[index]);
    });
  }

  Future<int> deleteOrder(int id) async {
    final db = await DatabaseHelper.database;

    return await db.delete("orders", where: 'id = ?', whereArgs: [id]);
  }
}
