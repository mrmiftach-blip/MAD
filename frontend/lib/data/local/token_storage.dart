import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

/// Menyimpan sesi login (token JWT + user) di perangkat.
/// Web: localStorage, Android/iOS: SharedPreferences/NSUserDefaults.
class TokenStorage {
  static const _kToken = 'labtrack_token';
  static const _kUser = 'labtrack_user';

  Future<void> save(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<(String, UserModel)?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    final userJson = prefs.getString(_kUser);
    if (token == null || userJson == null) return null;
    try {
      return (token, UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>));
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUser);
  }
}
