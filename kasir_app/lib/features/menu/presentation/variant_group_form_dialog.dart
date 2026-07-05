import 'package:flutter/material.dart';

class VariantGroupFormResult {
  VariantGroupFormResult({
    required this.name,
    required this.isRequired,
    required this.variants,
  });

  final String name;
  final bool isRequired;
  final List<({String name, double priceAdjustment})> variants;
}

Future<VariantGroupFormResult?> showVariantGroupFormDialog(BuildContext context) {
  return showModalBottomSheet<VariantGroupFormResult>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _VariantGroupFormSheet(),
  );
}

class _VariantEntry {
  _VariantEntry() : nameController = TextEditingController(), priceController = TextEditingController(text: '0');
  final TextEditingController nameController;
  final TextEditingController priceController;
}

class _VariantGroupFormSheet extends StatefulWidget {
  const _VariantGroupFormSheet();

  @override
  State<_VariantGroupFormSheet> createState() => _VariantGroupFormSheetState();
}

class _VariantGroupFormSheetState extends State<_VariantGroupFormSheet> {
  final _nameController = TextEditingController();
  bool _isRequired = true;
  final List<_VariantEntry> _entries = [_VariantEntry()];

  @override
  void dispose() {
    _nameController.dispose();
    for (final entry in _entries) {
      entry.nameController.dispose();
      entry.priceController.dispose();
    }
    super.dispose();
  }

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty &&
      _entries.every((e) => e.nameController.text.trim().isNotEmpty);

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop(VariantGroupFormResult(
      name: _nameController.text.trim(),
      isRequired: _isRequired,
      variants: _entries
          .map((e) => (
                name: e.nameController.text.trim(),
                priceAdjustment: double.tryParse(e.priceController.text) ?? 0,
              ))
          .toList(),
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Tambah Grup Varian', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama grup', hintText: 'mis. Level Pedas'),
              onChanged: (_) => setState(() {}),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Wajib dipilih saat transaksi'),
              value: _isRequired,
              onChanged: (v) => setState(() => _isRequired = v),
            ),
            const SizedBox(height: 8),
            Text('Pilihan Varian', style: Theme.of(context).textTheme.titleSmall),
            for (final entry in _entries) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: entry.nameController,
                      decoration: const InputDecoration(labelText: 'Nama varian'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: entry.priceController,
                      decoration: const InputDecoration(labelText: 'Tambahan harga'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _entries.length > 1
                        ? () => setState(() {
                              entry.nameController.dispose();
                              entry.priceController.dispose();
                              _entries.remove(entry);
                            })
                        : null,
                  ),
                ],
              ),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _entries.add(_VariantEntry())),
                icon: const Icon(Icons.add),
                label: const Text('Tambah pilihan'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _canSubmit ? _submit : null,
              child: const Text('Simpan Grup Varian'),
            ),
          ],
        ),
      ),
    );
  }
}
