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

  Future<List<Menu>> menus() async {
    final response = await _api.get('/menus');
    return (response['data'] as List)
        .map((e) => Menu.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
