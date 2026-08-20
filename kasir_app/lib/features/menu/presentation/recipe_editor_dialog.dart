import 'package:flutter/material.dart';

import '../../ingredients/domain/ingredient.dart';
import '../domain/menu.dart';

class RecipeLine {
  RecipeLine({required this.ingredient, required this.quantityPerUnit, this.menuVariantId});
  final Ingredient ingredient;
  int quantityPerUnit;
  int? menuVariantId;
}

Future<List<({int ingredientId, int quantityPerUnit, int? menuVariantId})>?> showRecipeEditorDialog(
  BuildContext context, {
  required Menu menu,
  required List<Ingredient> availableIngredients,
}) {
  final lines = <RecipeLine>[
    for (final ing in menu.ingredients)
      RecipeLine(
        ingredient: availableIngredients.firstWhere((a) => a.id == ing.id, orElse: () => ing),
        quantityPerUnit: ing.quantityPerUnit ?? 1,
        menuVariantId: ing.menuVariantId,
      ),
  ];

  // Flattened list of every selectable variant across this menu's variant
  // groups, so a recipe line can be scoped to "only when this variant is
  // chosen" (e.g. Ayam vs Lele) instead of always applying.
  final variantOptions = <({int id, String label})>[
    for (final group in menu.variantGroups)
      for (final variant in group.variants) (id: variant.id, label: '${group.name}: ${variant.name}'),
  ];

  return showDialog<List<({int ingredientId, int quantityPerUnit, int? menuVariantId})>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final pickedIds = lines.map((l) => l.ingredient.id).toSet();
        final remaining = availableIngredients.where((a) => !pickedIds.contains(a.id)).toList();

        return AlertDialog(
          title: Text('Resep ${menu.name}'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (lines.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Belum ada bahan di resep ini.', style: TextStyle(color: Colors.grey)),
                    ),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(line.ingredient.name)),
                              SizedBox(
                                width: 64,
                                child: TextFormField(
                                  initialValue: '${line.quantityPerUnit}',
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  decoration: const InputDecoration(isDense: true),
                                  onChanged: (v) => line.quantityPerUnit = int.tryParse(v) ?? line.quantityPerUnit,
                                ),
                              ),
                              SizedBox(
                                width: 56,
                                child: Text(line.ingredient.unit, style: const TextStyle(color: Colors.grey)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                onPressed: () => setState(() => lines.remove(line)),
                              ),
                            ],
                          ),
                          if (variantOptions.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: DropdownButtonFormField<int?>(
                                initialValue: line.menuVariantId,
                                isDense: true,
                                decoration: const InputDecoration(
                                  labelText: 'Berlaku untuk varian',
                                  isDense: true,
                                ),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('Semua (selalu terpakai)')),
                                  for (final v in variantOptions)
                                    DropdownMenuItem(value: v.id, child: Text(v.label)),
                                ],
                                onChanged: (v) => setState(() => line.menuVariantId = v),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (remaining.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Bahan'),
                        onPressed: () async {
                          final picked = await showDialog<Ingredient>(
                            context: context,
                            builder: (context) => SimpleDialog(
                              title: const Text('Pilih Bahan'),
                              children: remaining
                                  .map((ing) => SimpleDialogOption(
                                        onPressed: () => Navigator.of(context).pop(ing),
                                        child: Text('${ing.name} (${ing.unit})'),
                                      ))
                                  .toList(),
                            ),
                          );
                          if (picked != null) {
                            setState(() => lines.add(RecipeLine(ingredient: picked, quantityPerUnit: 1)));
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
            FilledButton(
              onPressed: () => Navigator.of(context).pop([
                for (final line in lines)
                  (ingredientId: line.ingredient.id, quantityPerUnit: line.quantityPerUnit, menuVariantId: line.menuVariantId),
              ]),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    ),
  );
}
