// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// import '../database/database_helper.dart';
// import '../models/food_order.dart';
// import '../services/order_service.dart';

// /// Dialog to enter a new quantity. Pops with the new int, or null on cancel.
// class QuantityDialog extends StatefulWidget {
//   final FoodOrder order;
//   const QuantityDialog({super.key, required this.order});

//   @override
//   State<QuantityDialog> createState() => _QuantityDialogState();
// }

// class _QuantityDialogState extends State<QuantityDialog> {
//   final _formKey = GlobalKey<FormState>();
//   late final TextEditingController _controller;

//   @override
//   void initState() {
//     super.initState();
//     _controller = TextEditingController(text: widget.order.quantity.toString());
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   String? _validate(String? value) {
//     final n = int.tryParse((value ?? '').trim());
//     if (n == null) return 'Enter a whole number';
//     if (!OrderService.isValidQuantity(n)) {
//       return 'Enter 1 to ${DatabaseHelper.maxQuantity}';
//     }
//     return null;
//   }

//   void _submit() {
//     if (_formKey.currentState!.validate()) {
//       Navigator.of(context).pop(int.parse(_controller.text.trim()));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text('Update ${widget.order.itemName}'),
//       content: Form(
//         key: _formKey,
//         child: TextFormField(
//           controller: _controller,
//           autofocus: true,
//           keyboardType: TextInputType.number,
//           inputFormatters: [
//             FilteringTextInputFormatter.digitsOnly,
//             LengthLimitingTextInputFormatter(3),
//           ],
//           decoration: const InputDecoration(labelText: 'New quantity'),
//           validator: _validate,
//           onFieldSubmitted: (_) => _submit(),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.of(context).pop(),
//           child: const Text('Cancel'),
//         ),
//         FilledButton(onPressed: _submit, child: const Text('Save')),
//       ],
//     );
//   }
// }
