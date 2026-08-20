import '../../ingredients/domain/ingredient.dart';

class MenuVariant {
  const MenuVariant({required this.id, required this.name, required this.priceAdjustment});

  factory MenuVariant.fromJson(Map<String, dynamic> json) => MenuVariant(
        id: json['id'] as int,
        name: json['name'] as String,
        priceAdjustment: (json['price_adjustment'] as num).toDouble(),
      );

  final int id;
  final String name;
  final double priceAdjustment;
}

class MenuVariantGroup {
  const MenuVariantGroup({
    required this.id,
    required this.name,
    required this.isRequired,
    required this.variants,
  });

  factory MenuVariantGroup.fromJson(Map<String, dynamic> json) => MenuVariantGroup(
        id: json['id'] as int,
        name: json['name'] as String,
        isRequired: json['is_required'] as bool,
        variants: (json['variants'] as List)
            .map((e) => MenuVariant.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final int id;
  final String name;
  final bool isRequired;
  final List<MenuVariant> variants;
}

class Menu {
  const Menu({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.price,
    required this.stock,
    required this.tracksStock,
    required this.isActive,
    required this.variantGroups,
    this.ingredients = const [],
  });

  factory Menu.fromJson(Map<String, dynamic> json) => Menu(
        id: json['id'] as int,
        categoryId: json['category_id'] as int,
        categoryName: json['category_name'] as String? ?? '',
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
        stock: json['stock'] as int?,
        tracksStock: json['tracks_stock'] as bool,
        isActive: json['is_active'] as bool,
        variantGroups: (json['variant_groups'] as List? ?? [])
            .map((e) => MenuVariantGroup.fromJson(e as Map<String, dynamic>))
            .toList(),
        ingredients: (json['ingredients'] as List? ?? [])
            .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
  final double price;
  final int? stock;
  final bool tracksStock;
  final bool isActive;
  final List<MenuVariantGroup> variantGroups;
  final List<Ingredient> ingredients;

  bool get isOutOfStock => tracksStock && (stock ?? 0) <= 0;
}

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.isActive,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) => MenuCategory(
        id: json['id'] as int,
        name: json['name'] as String,
        sortOrder: json['sort_order'] as int? ?? 0,
        isActive: json['is_active'] as bool? ?? true,
      );

  final int id;
  final String name;
  final int sortOrder;
  final bool isActive;
}
