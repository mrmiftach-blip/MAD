import 'package:flutter/foundation.dart';

/// Konfigurasi aplikasi.
///
/// URL API bisa diatur saat build/run:
///   flutter run --dart-define=API_BASE_URL=https://api-anda.com/api
class AppConfig {
  AppConfig._();

  static const String appName = 'LabTrack_Pro';

  static const String _fromEnv = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_fromEnv.isNotEmpty) return _fromEnv;
    // Default untuk development lokal:
    // - Web / iOS simulator: localhost
    // - Android emulator   : 10.0.2.2 (= localhost komputer)
    if (kIsWeb) {
      // Versi rilis dibuka dari website WTP, jadi API ada di domain yang sama
      return kReleaseMode ? '${Uri.base.origin}/api' : 'http://localhost:3000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static const Duration requestTimeout = Duration(seconds: 20);
}
