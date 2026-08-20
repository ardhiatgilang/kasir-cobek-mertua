import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../pos/presentation/pos_screen.dart';
import '../domain/menu.dart';
import 'menu_providers.dart';
import 'recipe_editor_dialog.dart';
import 'stock_adjust_dialog.dart';
import 'variant_group_form_dialog.dart';

class MenuFormScreen extends ConsumerStatefulWidget {
  const MenuFormScreen({super.key, this.menu});

  final Menu? menu;

  @override
  ConsumerState<MenuFormScreen> createState() => _MenuFormScreenState();
}

class _MenuFormScreenState extends ConsumerState<MenuFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.menu?.name ?? '');
  late final _descriptionController = TextEditingController();
  late final _priceController = TextEditingController(text: widget.menu?.price.toStringAsFixed(0) ?? '');
  late final _stockController = TextEditingController(text: widget.menu?.stock?.toString() ?? '');

  late int? _categoryId = widget.menu?.categoryId;
  late bool _tracksStock = widget.menu?.tracksStock ?? false;
  late bool _isActive = widget.menu?.isActive ?? true;
  bool _isSubmitting = false;

  bool get _isEdit => widget.menu != null;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(menuRepositoryProvider);
      final price = double.parse(_priceController.text);
      final stock = _tracksStock ? int.parse(_stockController.text) : null;

      if (_isEdit) {
        await repo.updateMenu(
          widget.menu!.id,
          categoryId: _categoryId!,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          stock: stock,
          isActive: _isActive,
        );
      } else {
        await repo.createMenu(
          categoryId: _categoryId!,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          stock: stock,
        );
      }

      ref.invalidate(menusManagementProvider);
      ref.invalidate(menuListProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _adjustStock() async {
    final result = await showStockAdjustDialog(context, widget.menu!);
    if (result == null) return;

    try {
      await ref.read(menuRepositoryProvider).adjustStock(
            widget.menu!.id,
            type: result.type,
            quantityChange: result.quantityChange,
            note: result.note,
          );
      ref.invalidate(menusManagementProvider);
      ref.invalidate(menuListProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _editRecipe() async {
    final ingredients = await ref.read(ingredientRepositoryProvider).list();
    if (!mounted) return;

    final result = await showRecipeEditorDialog(context, menu: widget.menu!, availableIngredients: ingredients);
    if (result == null) return;

    try {
      await ref.read(menuRepositoryProvider).updateRecipe(widget.menu!.id, result);
      ref.invalidate(menusManagementProvider);
      ref.invalidate(menuListProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _addVariantGroup() async {
    final result = await showVariantGroupFormDialog(context);
    if (result == null) return;

    try {
      await ref.read(menuRepositoryProvider).createVariantGroup(
            widget.menu!.id,
            name: result.name,
            isRequired: result.isRequired,
            variants: result.variants,
          );
      ref.invalidate(menusManagementProvider);
      ref.invalidate(menuListProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesManagementProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Menu' : 'Tambah Menu')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                categoriesAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Gagal memuat kategori: $e'),
                  data: (categories) => DropdownButtonFormField<int>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _categoryId = v),
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nama menu'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Deskripsi (opsional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Wajib diisi';
                    if (double.tryParse(v) == null) return 'Masukkan angka yang valid';
                    return null;
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Lacak stok menu ini'),
                  subtitle: const Text('Nonaktifkan untuk menu yang selalu tersedia (mis. minuman)'),
                  value: _tracksStock,
                  onChanged: _isEdit
                      ? null // stock tracking mode can't be toggled after creation via this simple form
                      : (v) => setState(() => _tracksStock = v),
                ),
                if (_tracksStock && !_isEdit)
                  TextFormField(
                    controller: _stockController,
                    decoration: const InputDecoration(labelText: 'Stok awal'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (!_tracksStock) return null;
                      if (v == null || v.isEmpty) return 'Wajib diisi';
                      if (int.tryParse(v) == null) return 'Masukkan angka bulat';
                      return null;
                    },
                  ),
                if (_isEdit)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aktif'),
                    subtitle: const Text('Menu nonaktif tidak muncul di kasir'),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          ),
          if (_isEdit) ...[
            const Divider(height: 40),
            if (widget.menu!.tracksStock) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Sesuaikan Stok'),
                subtitle: Text('Stok saat ini: ${widget.menu!.stock}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _adjustStock,
              ),
              const Divider(height: 24),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.set_meal_outlined),
              title: const Text('Resep'),
              subtitle: Text(
                widget.menu!.ingredients.isEmpty
                    ? 'Belum diatur — stok bahan tidak akan berkurang otomatis'
                    : widget.menu!.ingredients
                        .map((i) => '${i.quantityPerUnit}${i.unit} ${i.name}')
                        .join(', '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _editRecipe,
            ),
            const Divider(height: 24),
            Text('Grup Varian', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (widget.menu!.variantGroups.isEmpty)
              const Text('Belum ada grup varian.', style: TextStyle(color: Colors.grey))
            else
              for (final group in widget.menu!.variantGroups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${group.name}${group.isRequired ? " (wajib)" : ""}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          for (final v in group.variants)
                            Text('${v.name}${v.priceAdjustment != 0 ? " (+${formatRupiah(v.priceAdjustment)})" : ""}'),
                        ],
                      ),
                    ),
                  ),
                ),
            OutlinedButton.icon(
              onPressed: _addVariantGroup,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Grup Varian'),
            ),
          ],
        ],
      ),
    );
  }
}
