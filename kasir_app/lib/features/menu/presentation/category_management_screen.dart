import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/menu.dart';
import 'category_form_dialog.dart';
import 'menu_providers.dart';

class CategoryManagementScreen extends ConsumerWidget {
  const CategoryManagementScreen({super.key});

  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final result = await showCategoryFormDialog(context);
    if (result == null) return;

    try {
      await ref.read(menuRepositoryProvider).createCategory(name: result.name, sortOrder: result.sortOrder);
      ref.invalidate(categoriesManagementProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _editCategory(BuildContext context, WidgetRef ref, MenuCategory category) async {
    final result = await showCategoryFormDialog(context, existing: category);
    if (result == null) return;

    try {
      await ref.read(menuRepositoryProvider).updateCategory(
            category.id,
            name: result.name,
            sortOrder: result.sortOrder,
            isActive: result.isActive,
          );
      ref.invalidate(categoriesManagementProvider);
      ref.invalidate(menusManagementProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesManagementProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Menu')),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
        data: (categories) => categories.isEmpty
            ? const Center(child: Text('Belum ada kategori.'))
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(categoriesManagementProvider),
                child: ListView.separated(
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return ListTile(
                      title: Text(category.name),
                      subtitle: Text('Urutan ${category.sortOrder}'),
                      trailing: Icon(
                        category.isActive ? Icons.check_circle : Icons.remove_circle_outline,
                        color: category.isActive ? Colors.green : Colors.grey,
                      ),
                      onTap: () => _editCategory(context, ref, category),
                    );
                  },
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addCategory(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
