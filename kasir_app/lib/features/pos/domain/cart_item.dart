import '../../menu/domain/menu.dart';

class CartItem {
  CartItem({
    required this.id,
    required this.menu,
    required this.quantity,
    required this.selectedVariants,
    this.note,
  });

  final int id;
  final Menu menu;
  final int quantity;
  final List<MenuVariant> selectedVariants;
  final String? note;

  double get unitPrice =>
      menu.price + selectedVariants.fold(0.0, (sum, v) => sum + v.priceAdjustment);

  double get subtotal => unitPrice * quantity;

  CartItem copyWith({int? quantity, String? note}) => CartItem(
        id: id,
        menu: menu,
        quantity: quantity ?? this.quantity,
        selectedVariants: selectedVariants,
        note: note ?? this.note,
      );

  Map<String, dynamic> toOrderPayload() => {
        'menu_id': menu.id,
        'quantity': quantity,
        if (note != null && note!.isNotEmpty) 'note': note,
        if (selectedVariants.isNotEmpty) 'variant_ids': selectedVariants.map((v) => v.id).toList(),
      };
}
