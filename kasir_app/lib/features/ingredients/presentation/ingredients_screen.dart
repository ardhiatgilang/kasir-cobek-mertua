import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/ingredient.dart';
import 'ingredient_form_dialog.dart';

final ingredientsManagementProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(ingredientRepositoryProvider).list(includeInactive: true),
);

class IngredientsScreen extends ConsumerWidget {
  const IngredientsScreen({super.key});

  Future<void> _addIngredient(BuildContext context, WidgetRef ref) async {
    final result = await showIngredientFormDialog(context);
    if (result == null) return;

    try {
      await ref.read(ingredientRepositoryProvider).create(
            name: result.name,
            unit: result.unit,
            stock: result.stock,
          );
      ref.invalidate(ingredientsManagementProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _editIngredient(BuildContext context, WidgetRef ref, Ingredient ingredient) async {
    final result = await showIngredientFormDialog(context, existing: ingredient);
    if (result == null) return;

    try {
      await ref.read(ingredientRepositoryProvider).update(
            ingredient.id,
            name: result.name,
            unit: result.unit,
            isActive: result.isActive,
            stock: result.stock,
          );
      ref.invalidate(ingredientsManagementProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ingredientsAsync = ref.watch(ingredientsManagementProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Bahan')),
      body: ingredientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat bahan: $e')),
        data: (ingredients) {
          if (ingredients.isEmpty) {
            return const Center(child: Text('Belum ada bahan. Tekan + untuk menambah.'));
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(ingredientsManagementProvider),
            child: ListView.separated(
              itemCount: ingredients.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final ingredient = ingredients[index];
                return ListTile(
                  title: Text(ingredient.name),
                  subtitle: Text('Stok saat ini: ${ingredient.stock} ${ingredient.unit}'),
                  trailing: Icon(
                    ingredient.isActive ? Icons.check_circle : Icons.remove_circle_outline,
                    color: ingredient.isActive ? Colors.green : Colors.grey,
                  ),
                  onTap: () => _editIngredient(context, ref, ingredient),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addIngredient(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
