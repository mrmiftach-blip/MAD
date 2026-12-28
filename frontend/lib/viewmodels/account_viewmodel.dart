import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/account_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/account_repository.dart';

/// Daftar akun (khusus Super User: tambah, ubah, nonaktifkan, ganti password)
class AccountViewModel extends ChangeNotifier {
  AccountViewModel(this._repo);

  final AccountRepository _repo;

  List<AccountModel> _items = [];
  String _keyword = '';
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Akun yang nama atau email-nya cocok dengan kata pencarian
  List<AccountModel> get items => _items
      .where((a) =>
          a.name.toLowerCase().contains(_keyword) || a.email.toLowerCase().contains(_keyword))
      .toList();

  void search(String text) {
    _keyword = text.trim().toLowerCase();
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.list();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  // Fungsi di bawah mengembalikan pesan error, atau null jika berhasil.

  Future<String?> create({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) =>
      _save(() => _repo.create(name: name, email: email, password: password, role: role));

  Future<String?> update(int id,
          {required String name, required UserRole role, required bool isActive}) =>
      _save(() => _repo.update(id, name: name, role: role, isActive: isActive));

  Future<String?> changePassword(int id, String password) async {
    try {
      await _repo.changePassword(id, password);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> _save(Future<void> Function() action) async {
    try {
      await action();
    } on ApiException catch (e) {
      return e.message;
    }
    await load();
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
