import 'package:flutter/material.dart';

import '../domain/menu.dart';

class StockAdjustResult {
  StockAdjustResult({required this.type, required this.quantityChange, this.note});
  final String type;
  final int quantityChange;
  final String? note;
}

Future<StockAdjustResult?> showStockAdjustDialog(BuildContext context, Menu menu) {
  return showDialog<StockAdjustResult>(
    context: context,
    builder: (context) => _StockAdjustDialog(menu: menu),
  );
}

class _StockAdjustDialog extends StatefulWidget {
  const _StockAdjustDialog({required this.menu});
  final Menu menu;

  @override
  State<_StockAdjustDialog> createState() => _StockAdjustDialogState();
}

class _StockAdjustDialogState extends State<_StockAdjustDialog> {
  String _type = 'refill';
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final rawQuantity = int.tryParse(_quantityController.text);
    if (rawQuantity == null || rawQuantity == 0) return;

    final quantityChange = _type == 'refill' ? rawQuantity.abs() : rawQuantity;

    Navigator.of(context).pop(StockAdjustResult(
      type: _type,
      quantityChange: quantityChange,
      note: _noteController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Stok: ${widget.menu.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Stok saat ini: ${widget.menu.stock}'),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'refill', label: Text('Isi Ulang')),
              ButtonSegment(value: 'adjustment', label: Text('Koreksi')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _quantityController,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            decoration: InputDecoration(
              labelText: _type == 'refill' ? 'Jumlah tambahan' : 'Perubahan (+/-)',
              helperText: _type == 'adjustment' ? 'Gunakan tanda minus untuk mengurangi' : null,
            ),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
