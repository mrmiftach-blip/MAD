import '../../core/network/api_client.dart';
import '../local/token_storage.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final TokenStorage _storage;

  Future<UserModel> login(String email, String password) async {
    final res = await _api.post('/auth/login', {
      'email': email.trim().toLowerCase(),
      'password': password,
    }) as Map<String, dynamic>;
    final token = res['token'] as String;
    final user = UserModel.fromJson(res['user'] as Map<String, dynamic>);
    _api.token = token;
    await _storage.save(token, user);
    return user;
  }

  /// Pulihkan sesi tersimpan dan cek ke server apakah token masih berlaku.
  Future<UserModel?> restoreSession() async {
    final saved = await _storage.read();
    if (saved == null) return null;
    _api.token = saved.$1;
    try {
      final res = await _api.get('/auth/me') as Map<String, dynamic>;
      return UserModel.fromJson(res['user'] as Map<String, dynamic>);
    } catch (_) {
      await logout();
      return null;
    }
  }

  Future<void> logout() async {
    _api.token = null;
    await _storage.clear();
  }
}
