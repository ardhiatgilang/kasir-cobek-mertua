class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.unit,
    required this.stock,
    required this.isActive,
    this.quantityPerUnit,
    this.menuVariantId,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as int,
        name: json['name'] as String,
        unit: json['unit'] as String,
        stock: json['stock'] as int,
        isActive: json['is_active'] as bool? ?? true,
        quantityPerUnit: json['quantity_per_unit'] as int?,
        menuVariantId: json['menu_variant_id'] as int?,
      );

  final int id;
  final String name;
  final String unit;
  final int stock;
  final bool isActive;
  final int? quantityPerUnit;
  final int? menuVariantId;
}
