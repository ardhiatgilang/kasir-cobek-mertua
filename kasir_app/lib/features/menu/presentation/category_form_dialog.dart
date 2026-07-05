import 'package:flutter/material.dart';

import '../domain/menu.dart';

class CategoryFormResult {
  CategoryFormResult({required this.name, required this.sortOrder, required this.isActive});
  final String name;
  final int sortOrder;
  final bool isActive;
}

Future<CategoryFormResult?> showCategoryFormDialog(BuildContext context, {MenuCategory? existing}) {
  return showDialog<CategoryFormResult>(
    context: context,
    builder: (context) => _CategoryFormDialog(existing: existing),
  );
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({this.existing});
  final MenuCategory? existing;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.existing?.name ?? '');
  late final _sortController = TextEditingController(text: '${widget.existing?.sortOrder ?? 0}');
  late bool _isActive = widget.existing?.isActive ?? true;

  @override
  void dispose() {
    _nameController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(CategoryFormResult(
      name: _nameController.text.trim(),
      sortOrder: int.tryParse(_sortController.text) ?? 0,
      isActive: _isActive,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Ubah Kategori' : 'Tambah Kategori'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama kategori'),
              validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sortController,
              decoration: const InputDecoration(labelText: 'Urutan tampil'),
              keyboardType: TextInputType.number,
            ),
            if (isEdit)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktif'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
