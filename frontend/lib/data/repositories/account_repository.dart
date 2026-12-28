import '../../core/network/api_client.dart';
import '../models/account_model.dart';
import '../models/user_model.dart';

/// Kelola akun (server hanya mengizinkan Super User).
class AccountRepository {
  AccountRepository(this._api);
  final ApiClient _api;

  Future<List<AccountModel>> list() async {
    final res = await _api.get('/users') as Map<String, dynamic>;
    return (res['data'] as List)
        .map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> create({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) =>
      _api.post('/users',
          {'name': name, 'email': email, 'password': password, 'role': role.name});

  Future<void> update(int id,
          {required String name, required UserRole role, required bool isActive}) =>
      _api.put('/users/$id', {'name': name, 'role': role.name, 'is_active': isActive});

  Future<void> changePassword(int id, String password) =>
      _api.put('/users/$id/password', {'password': password});
}
