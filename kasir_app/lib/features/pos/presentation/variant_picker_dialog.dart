import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../menu/domain/menu.dart';

class VariantPickerResult {
  VariantPickerResult({required this.quantity, required this.selectedVariants, this.note});
  final int quantity;
  final List<MenuVariant> selectedVariants;
  final String? note;
}

Future<VariantPickerResult?> showVariantPickerDialog(BuildContext context, Menu menu) {
  return showModalBottomSheet<VariantPickerResult>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _VariantPickerSheet(menu: menu),
  );
}

class _VariantPickerSheet extends StatefulWidget {
  const _VariantPickerSheet({required this.menu});
  final Menu menu;

  @override
  State<_VariantPickerSheet> createState() => _VariantPickerSheetState();
}

class _VariantPickerSheetState extends State<_VariantPickerSheet> {
  final Map<int, MenuVariant> _selections = {};
  final _noteController = TextEditingController();
  int _quantity = 1;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _canSubmit => widget.menu.variantGroups
      .where((g) => g.isRequired)
      .every((g) => _selections.containsKey(g.id));

  double get _unitPrice =>
      widget.menu.price + _selections.values.fold(0.0, (sum, v) => sum + v.priceAdjustment);

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop(VariantPickerResult(
      quantity: _quantity,
      selectedVariants: _selections.values.toList(),
      note: _noteController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.menu.name, style: Theme.of(context).textTheme.titleLarge),
            Text(formatRupiah(widget.menu.price), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            for (final group in widget.menu.variantGroups) ...[
              Text(
                group.name + (group.isRequired ? ' *' : ''),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              ...group.variants.map((variant) => RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(variant.name),
                    subtitle: variant.priceAdjustment != 0
                        ? Text('+${formatRupiah(variant.priceAdjustment)}')
                        : null,
                    value: variant.id,
                    groupValue: _selections[group.id]?.id,
                    onChanged: (_) => setState(() => _selections[group.id] = variant),
                  )),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Catatan (opsional)', hintText: 'mis. tanpa cabai'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.outlined(
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('$_quantity', style: Theme.of(context).textTheme.titleLarge),
                ),
                IconButton.outlined(
                  onPressed: () => setState(() => _quantity++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _canSubmit ? _submit : null,
              child: Text('Tambah • ${formatRupiah(_unitPrice * _quantity)}'),
            ),
          ],
        ),
      ),
    );
  }
}
