import '../../../core/network/api_client.dart';
import '../domain/menu.dart';

class MenuRepository {
  MenuRepository(this._api);

  final ApiClient _api;

  Future<List<MenuCategory>> categories() async {
    final response = await _api.get('/menu-categories');
    return (response['data'] as List)
        .map((e) => MenuCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MenuCategory> createCategory({required String name, int sortOrder = 0}) async {
    final response = await _api.post('/menu-categories', data: {
      'name': name,
      'sort_order': sortOrder,
    });
    return MenuCategory.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<MenuCategory> updateCategory(
    int id, {
    required String name,
    required int sortOrder,
    required bool isActive,
  }) async {
    final response = await _api.put('/menu-categories/$id', data: {
      'name': name,
      'sort_order': sortOrder,
      'is_active': isActive,
    });
    return MenuCategory.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<Menu>> menus({bool? activeOnly}) async {
    final response = await _api.get('/menus', query: {
      if (activeOnly != null) 'is_active': activeOnly,
    });
    return (response['data'] as List)
        .map((e) => Menu.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Menu> createMenu({
    required int categoryId,
    required String name,
    String? description,
    required double price,
    int? stock,
  }) async {
    final response = await _api.post('/menus', data: {
      'category_id': categoryId,
      'name': name,
      if (description != null && description.isNotEmpty) 'description': description,
      'price': price,
      if (stock != null) 'stock': stock,
    });
    return Menu.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Menu> updateMenu(
    int id, {
    required int categoryId,
    required String name,
    String? description,
    required double price,
    int? stock,
    required bool isActive,
  }) async {
    final response = await _api.put('/menus/$id', data: {
      'category_id': categoryId,
      'name': name,
      if (description != null && description.isNotEmpty) 'description': description,
      'price': price,
      if (stock != null) 'stock': stock,
      'is_active': isActive,
    });
    return Menu.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Menu> adjustStock(
    int menuId, {
    required String type,
    required int quantityChange,
    String? note,
  }) async {
    final response = await _api.patch('/menus/$menuId/stock', data: {
      'type': type,
      'quantity_change': quantityChange,
      if (note != null && note.isNotEmpty) 'note': note,
    });
    return Menu.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<Menu>> bulkSetStock(List<({int menuId, int stock})> items) async {
    final response = await _api.post('/menus/stock/bulk', data: {
      'items': items.map((e) => {'menu_id': e.menuId, 'stock': e.stock}).toList(),
    });
    return (response['data'] as List).map((e) => Menu.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Menu> updateRecipe(
    int menuId,
    List<({int ingredientId, int quantityPerUnit, int? menuVariantId})> ingredients,
  ) async {
    final response = await _api.put('/menus/$menuId/recipe', data: {
      'ingredients': ingredients
          .map((e) => {
                'ingredient_id': e.ingredientId,
                'quantity_per_unit': e.quantityPerUnit,
                'menu_variant_id': ?e.menuVariantId,
              })
          .toList(),
    });
    return Menu.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<MenuVariantGroup> createVariantGroup(
    int menuId, {
    required String name,
    required bool isRequired,
    required List<({String name, double priceAdjustment})> variants,
  }) async {
    final response = await _api.post('/menus/$menuId/variant-groups', data: {
      'name': name,
      'is_required': isRequired,
      'variants': variants
          .map((v) => {'name': v.name, 'price_adjustment': v.priceAdjustment})
          .toList(),
    });
    return MenuVariantGroup.fromJson(response['data'] as Map<String, dynamic>);
  }
}
