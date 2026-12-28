import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo);

  final AuthRepository _repo;

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    _user = await _repo.restoreSession();
    _status = _user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repo.login(email, password);
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Login gagal, coba lagi';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// [expired] = true jika dipanggil karena token kedaluwarsa (401)
  Future<void> logout({bool expired = false}) async {
    await _repo.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = expired ? 'Sesi berakhir, silakan login kembali' : null;
    notifyListeners();
  }
}
