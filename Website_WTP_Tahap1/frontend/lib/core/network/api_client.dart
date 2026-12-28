import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';

/// HTTP client tunggal untuk semua request ke backend.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _token;

  /// Dipanggil ketika server membalas 401 (token kedaluwarsa)
  void Function()? onUnauthorized;

  set token(String? value) => _token = value;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path, [Map<String, String?>? query]) {
    final q = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && v.isNotEmpty) q[k] = v;
    });
    return Uri.parse('${AppConfig.apiBaseUrl}$path')
        .replace(queryParameters: q.isEmpty ? null : q);
  }

  Future<dynamic> get(String path, {Map<String, String?>? query}) =>
      _send(() => _client.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, Object body) => _send(() =>
      _client.post(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> put(String path, Object body) => _send(() =>
      _client.put(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> delete(String path) =>
      _send(() => _client.delete(_uri(path), headers: _headers));

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response res;
    try {
      res = await request().timeout(AppConfig.requestTimeout);
    } on TimeoutException {
      throw ApiException('Server tidak merespon, periksa koneksi internet');
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server');
    }

    final body = res.body.isEmpty ? null : _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    if (res.statusCode == 401 && _token != null) onUnauthorized?.call();

    final map = body is Map<String, dynamic> ? body : const <String, dynamic>{};
    final errors = <String, String>{};
    if (map['errors'] is Map) {
      (map['errors'] as Map).forEach((k, v) => errors['$k'] = '$v');
    }
    throw ApiException(
      map['message']?.toString() ?? 'Terjadi kesalahan (${res.statusCode})',
      statusCode: res.statusCode,
      fieldErrors: errors,
    );
  }

  dynamic _tryDecode(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }
}
