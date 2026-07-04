import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cart_item.dart';

class CartController extends StateNotifier<List<CartItem>> {
  CartController() : super([]);

  int _nextId = 0;

  void add(CartItem itemWithoutId) {
    state = [
      ...state,
      CartItem(
        id: _nextId++,
        menu: itemWithoutId.menu,
        quantity: itemWithoutId.quantity,
        selectedVariants: itemWithoutId.selectedVariants,
        note: itemWithoutId.note,
      ),
    ];
  }

  void updateQuantity(int cartItemId, int quantity) {
    if (quantity <= 0) {
      remove(cartItemId);
      return;
    }
    state = [
      for (final item in state)
        if (item.id == cartItemId) item.copyWith(quantity: quantity) else item,
    ];
  }

  void remove(int cartItemId) {
    state = state.where((item) => item.id != cartItemId).toList();
  }

  void clear() {
    state = [];
  }

  double get total => state.fold(0.0, (sum, item) => sum + item.subtotal);

  int get itemCount => state.fold(0, (sum, item) => sum + item.quantity);
}

final cartControllerProvider = StateNotifierProvider<CartController, List<CartItem>>(
  (ref) => CartController(),
);
