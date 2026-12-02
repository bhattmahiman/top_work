import 'package:assignment_work/ASSESSMENT/task_4/database/database_helper.dart';
import 'package:assignment_work/ASSESSMENT/task_4/service/order_service.dart';
import 'package:flutter/material.dart';

import '../models/order.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  List<Order> orders = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  // Fetch orders from SQLite
  Future<void> fetchOrders() async {
    try {
      final data = await OrderService().getAllOrders();

      if (!mounted) return;

      setState(() {
        orders = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to fetch orders: $e")));
    }
  }

  // Delete order from SQLite
  Future<void> deleteOrder(int id) async {
    try {
      await OrderService().deleteOrder(id);

      if (!mounted) return;

      setState(() {
        orders.removeWhere((order) => order.id == id);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Order deleted successfully")));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to delete order: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Orders"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? Center(
              child: Text("No orders found", style: TextStyle(fontSize: 18)),
            )
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepOrange,
                      child: Icon(Icons.fastfood, color: Colors.white),
                    ),

                    title: Text(
                      "${order.itemName}",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Text("Quantity: ${order.quantity}"),

                    trailing: IconButton(
                      onPressed: () {
                        deleteOrder(order.id!);
                      },
                      icon: Icon(Icons.delete, color: Colors.red),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
