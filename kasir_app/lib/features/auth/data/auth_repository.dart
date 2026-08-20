import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/user.dart';

class AuthResult {
  AuthResult({required this.user, required this.activeShiftId});

  final User user;
  final int? activeShiftId;
}

class AuthRepository {
  AuthRepository(this._api, this._tokenStorage);

  final ApiClient _api;
  final TokenStorage _tokenStorage;

  Future<User> login({
    required String username,
    required String password,
    required String deviceName,
  }) async {
    final response = await _api.post('/auth/login', data: {
      'username': username,
      'password': password,
      'device_name': deviceName,
    });

    final data = response['data'] as Map<String, dynamic>;
    await _tokenStorage.save(data['token'] as String);

    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } finally {
      await _tokenStorage.clear();
    }
  }

  Future<AuthResult> me() async {
    final response = await _api.get('/auth/me');
    final data = response['data'] as Map<String, dynamic>;

    return AuthResult(
      user: User.fromJson(data['user'] as Map<String, dynamic>),
      activeShiftId: data['active_shift_id'] as int?,
    );
  }

  Future<bool> hasToken() async => (await _tokenStorage.read()) != null;

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    await _api.patch('/auth/password', data: {
      'current_password': currentPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPassword,
    });
  }
}
