class ApiException implements Exception {
  final int? statusCode;
  final String message;

  /// Error per field dari server, mis. {"raw_ph": "di luar range"}
  final Map<String, String> fieldErrors;

  ApiException(this.message, {this.statusCode, this.fieldErrors = const {}});

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}
