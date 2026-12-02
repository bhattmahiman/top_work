// import 'package:assignment_work/ASSESSMENT/task_4/database/database_helper.dart';
import 'package:assignment_work/ASSESSMENT/task_4/models/order.dart';
import 'package:assignment_work/ASSESSMENT/task_4/screens/my_orders_screen.dart';
import 'package:assignment_work/ASSESSMENT/task_4/service/order_service.dart';
import 'package:flutter/material.dart';

// import '../services/order_service.dart';

class PlaceOrderScreen extends StatefulWidget {
  const PlaceOrderScreen({super.key});

  @override
  State<PlaceOrderScreen> createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> {
  final _formkey = GlobalKey<FormState>();

  final TextEditingController _itemNameController = TextEditingController();

  final TextEditingController _quantityController = TextEditingController();

  Future<void> submitOrder() async {
    if (_formkey.currentState!.validate()) {
      final order = Order(
        itemName: _itemNameController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
      );

      try {
        await OrderService().insertOrder(order);

        _itemNameController.clear();
        _quantityController.clear();

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MyOrdersScreen()),
        );

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Order saved successfully")));
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Place Order")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formkey,
          child: Column(
            children: [
              TextFormField(
                controller: _itemNameController,
                decoration: InputDecoration(labelText: "Item Name"),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter item name";
                  }
                  return null;
                },
              ),

              SizedBox(height: 15),

              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Quantity"),
                validator: (value) {
                  final quantity = int.tryParse(value ?? "");

                  if (quantity == null || quantity <= 0) {
                    return "Enter a positive integer";
                  }

                  return null;
                },
              ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: submitOrder,
                child: Text("Place Order"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
