import 'package:flutter/material.dart';

import 'package:assignment_work/ASSESSMENT/section_D/models/food_order.dart';
import '../services/order_service.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final OrderService _service = OrderService();

  List<Order> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  /// Seeds if needed, then loads the list.
  Future<void> _init() async {
    try {
      await _service.seedIfEmpty();
      await _loadOrders();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to open database: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadOrders() async {
    final orders = await _service.getOrders();
    if (!mounted) return; // widget may be gone after the await
    setState(() {
      _orders = orders;
      _isLoading = false;
      _error = null;
    });
  }

  Future<void> _editQuantity(Order order) async {
    final id = order.id;
    if (id == null) return;

    final newQuantity = await showDialog<int>(
      context: context,
      builder: (_) => _EditQuantityDialog(order: order),
    );

    if (newQuantity == null || newQuantity == order.quantity) return;

    await _service.updateQuantity(id, newQuantity);
    await _loadOrders();
  }

  Future<void> _deleteOrder(Order order) async {
    final id = order.id;
    if (id == null) return;

    await _service.deleteOrder(id);
    await _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Orders')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_orders.isEmpty) {
      return const Center(child: Text('No orders yet.'));
    }

    return ListView.builder(
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(order.itemName),
            subtitle: Text('Quantity: ${order.quantity}'),
            onTap: () => _editQuantity(order),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Delete order',
              onPressed: () => _deleteOrder(order),
            ),
          ),
        );
      },
    );
  }
}

/// Dialog with its own State so the TextEditingController is disposed
/// safely together with the dialog.
class _EditQuantityDialog extends StatefulWidget {
  const _EditQuantityDialog({required this.order});

  final Order order;

  @override
  State<_EditQuantityDialog> createState() => _EditQuantityDialogState();
}

class _EditQuantityDialogState extends State<_EditQuantityDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.order.quantity.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value <= 0) {
      setState(() => _errorText = 'Enter a whole number greater than 0');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update ${widget.order.itemName}'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'New quantity',
          errorText: _errorText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Update')),
      ],
    );
  }
}
