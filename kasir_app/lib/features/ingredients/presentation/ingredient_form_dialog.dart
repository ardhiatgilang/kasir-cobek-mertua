import 'package:flutter/material.dart';

import '../domain/ingredient.dart';

class IngredientFormResult {
  const IngredientFormResult({
    required this.name,
    required this.unit,
    required this.stock,
    required this.isActive,
  });
  final String name;
  final String unit;
  final int stock;
  final bool isActive;
}

Future<IngredientFormResult?> showIngredientFormDialog(BuildContext context, {Ingredient? existing}) {
  final isEdit = existing != null;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: existing?.name ?? '');
  final unitController = TextEditingController(text: existing?.unit ?? '');
  final stockController = TextEditingController(text: '${existing?.stock ?? 0}');
  final isActiveNotifier = ValueNotifier<bool>(existing?.isActive ?? true);

  return showDialog<IngredientFormResult>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(isEdit ? 'Ubah Bahan' : 'Tambah Bahan'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Bahan'),
              autofocus: true,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: unitController,
              decoration: const InputDecoration(labelText: 'Satuan', hintText: 'mis. potong, ekor, porsi, gelas'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: stockController,
              decoration: InputDecoration(
                labelText: isEdit ? 'Stok Saat Ini (koreksi manual)' : 'Stok Awal',
                helperText: isEdit ? 'Ubah hanya jika perlu mengoreksi jumlah stok.' : null,
              ),
              keyboardType: TextInputType.number,
              validator: (v) => (int.tryParse(v ?? '') == null) ? 'Masukkan angka yang valid' : null,
            ),
            if (isEdit)
              ValueListenableBuilder<bool>(
                valueListenable: isActiveNotifier,
                builder: (context, isActive, _) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktif'),
                  value: isActive,
                  onChanged: (v) => isActiveNotifier.value = v,
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.of(context).pop(IngredientFormResult(
              name: nameController.text.trim(),
              unit: unitController.text.trim(),
              stock: int.parse(stockController.text),
              isActive: isActiveNotifier.value,
            ));
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
