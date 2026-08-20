import '../../../core/network/api_client.dart';
import '../domain/ingredient.dart';

class IngredientRepository {
  IngredientRepository(this._api);

  final ApiClient _api;

  Future<List<Ingredient>> list({bool includeInactive = false}) async {
    final response = await _api.get(
      '/ingredients',
      query: includeInactive ? {'include_inactive': true} : null,
    );
    return (response['data'] as List).map((e) => Ingredient.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Ingredient> create({required String name, required String unit, int stock = 0}) async {
    final response = await _api.post('/ingredients', data: {
      'name': name,
      'unit': unit,
      'stock': stock,
    });
    return Ingredient.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Ingredient> update(
    int id, {
    required String name,
    required String unit,
    required bool isActive,
    int? stock,
  }) async {
    final response = await _api.put('/ingredients/$id', data: {
      'name': name,
      'unit': unit,
      'is_active': isActive,
      'stock': ?stock,
    });
    return Ingredient.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<Ingredient>> bulkSetStock(List<({int ingredientId, int stock})> items) async {
    final response = await _api.post('/ingredients/stock/bulk', data: {
      'items': items.map((e) => {'ingredient_id': e.ingredientId, 'stock': e.stock}).toList(),
    });
    return (response['data'] as List).map((e) => Ingredient.fromJson(e as Map<String, dynamic>)).toList();
  }
}
