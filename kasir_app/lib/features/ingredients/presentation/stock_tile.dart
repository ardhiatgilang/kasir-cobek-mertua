import 'package:flutter/material.dart';

import '../domain/ingredient.dart';

/// Compact "name + stock" tile used in dashboard stock-summary grids.
class StockTile extends StatelessWidget {
  const StockTile({super.key, required this.ingredient});
  final Ingredient ingredient;

  IconData get _icon {
    final name = ingredient.name.toLowerCase();
    if (name.contains('ayam')) return Icons.egg_alt_outlined;
    if (name.contains('lele') || name.contains('ikan')) return Icons.set_meal_outlined;
    if (name.contains('tempe') || name.contains('tahu')) return Icons.grid_view_outlined;
    if (name.contains('es') || name.contains('teh') || name.contains('minum')) return Icons.local_drink_outlined;
    return Icons.inventory_2_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(_icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(ingredient.name, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                '${ingredient.stock} ${ingredient.unit}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
