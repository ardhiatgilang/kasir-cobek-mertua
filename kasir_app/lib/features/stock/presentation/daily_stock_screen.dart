import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/date_formatter.dart';
import '../../ingredients/domain/ingredient.dart';

final _ingredientsProvider = FutureProvider.autoDispose((ref) => ref.watch(ingredientRepositoryProvider).list());

class DailyStockScreen extends ConsumerStatefulWidget {
  const DailyStockScreen({super.key});

  @override
  ConsumerState<DailyStockScreen> createState() => _DailyStockScreenState();
}

class _DailyStockScreenState extends ConsumerState<DailyStockScreen> {
  final Map<int, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(Ingredient ingredient) {
    return _controllers.putIfAbsent(
      ingredient.id,
      () => TextEditingController(text: '${ingredient.stock}'),
    );
  }

  Future<void> _save(List<Ingredient> ingredients) async {
    final items = <({int ingredientId, int stock})>[];

    for (final ingredient in ingredients) {
      final controller = _controllers[ingredient.id];
      final value = int.tryParse(controller?.text ?? '');
      if (value == null || value < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stok "${ingredient.name}" tidak valid.')),
        );
        return;
      }
      items.add((ingredientId: ingredient.id, stock: value));
    }

    if (items.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(ingredientRepositoryProvider).bulkSetStock(items);
      ref.invalidate(_ingredientsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stok harian berhasil disimpan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ingredientsAsync = ref.watch(_ingredientsProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Harian'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.calendar_today_outlined),
          ),
        ],
      ),
      body: ingredientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat bahan: $e')),
        data: (ingredients) {
          if (ingredients.isEmpty) {
            return const Center(child: Text('Belum ada bahan. Minta Owner menambahkan di Kelola Bahan.'));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(formatDayDate(DateTime.now()), style: Theme.of(context).textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Input stok di awal hari. Stok akan otomatis berkurang saat transaksi.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text('Nama Bahan', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        'Stok Awal',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(
                      width: 64,
                      child: Text('Satuan', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ingredients.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final ingredient = ingredients[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text(ingredient.name)),
                          SizedBox(
                            width: 90,
                            child: TextField(
                              controller: _controllerFor(ingredient),
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                            ),
                          ),
                          SizedBox(
                            width: 64,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(ingredient.unit, style: const TextStyle(color: Colors.grey)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                minimum: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : () => _save(ingredients),
                    child: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('SIMPAN STOK'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
