import 'package:flutter/material.dart';

Future<String?> showVoidOrderDialog(BuildContext context, String orderNumber) {
  final controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Batalkan $orderNumber?'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(labelText: 'Alasan pembatalan'),
        autofocus: true,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            if (controller.text.trim().isEmpty) return;
            Navigator.of(context).pop(controller.text.trim());
          },
          child: const Text('Batalkan Transaksi'),
        ),
      ],
    ),
  );
}
