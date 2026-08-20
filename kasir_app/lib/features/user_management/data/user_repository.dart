import '../../../core/network/api_client.dart';
import '../domain/user_account.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<UserAccount>> list() async {
    final response = await _api.get('/users');
    return (response['data'] as List)
        .map((e) => UserAccount.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<UserAccount> create({
    required String name,
    required String username,
    required String password,
    required String role,
    String? phone,
  }) async {
    final response = await _api.post('/users', data: {
      'name': name,
      'username': username,
      'password': password,
      'role': role,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    });
    return UserAccount.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<UserAccount> updateStatus(int userId, bool isActive) async {
    final response = await _api.patch('/users/$userId/status', data: {'is_active': isActive});
    return UserAccount.fromJson(response['data'] as Map<String, dynamic>);
  }
}
