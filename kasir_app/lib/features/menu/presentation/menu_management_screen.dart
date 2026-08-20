import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../ingredients/presentation/ingredients_screen.dart';
import '../domain/menu.dart';
import 'category_management_screen.dart';
import 'menu_form_screen.dart';
import 'menu_providers.dart';

class MenuManagementScreen extends ConsumerWidget {
  const MenuManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menusAsync = ref.watch(menusManagementProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Menu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Kategori',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoryManagementScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.set_meal_outlined),
            tooltip: 'Kelola Bahan',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const IngredientsScreen()),
            ),
          ),
        ],
      ),
      body: menusAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat menu: $e')),
        data: (menus) {
          if (menus.isEmpty) {
            return const Center(child: Text('Belum ada menu. Tekan + untuk menambah.'));
          }

          final byCategory = <String, List<Menu>>{};
          for (final menu in menus) {
            byCategory.putIfAbsent(menu.categoryName, () => []).add(menu);
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(menusManagementProvider),
            child: ListView(
              children: [
                for (final entry in byCategory.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      entry.key.isEmpty ? 'Tanpa kategori' : entry.key,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey),
                    ),
                  ),
                  for (final menu in entry.value)
                    ListTile(
                      title: Text(menu.name),
                      subtitle: Text(
                        menu.tracksStock ? '${formatRupiah(menu.price)} • Stok ${menu.stock}' : formatRupiah(menu.price),
                      ),
                      trailing: Icon(
                        menu.isActive ? Icons.check_circle : Icons.remove_circle_outline,
                        color: menu.isActive ? Colors.green : Colors.grey,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => MenuFormScreen(menu: menu)),
                      ),
                    ),
                  const Divider(height: 1),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MenuFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
