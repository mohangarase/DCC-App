import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String appName = 'DCC';
  static const String fullName = 'Dakshita Computer Center';
  static const String supportPhone = '+919999999999';
  static const String supportWhatsApp = '919999999999';

  /// Uses 10.0.2.2 for Android emulator, localhost for Flutter Web/Desktop,
  /// and can be overridden via `--dart-define=API_BASE_URL=http://<LAN_IP>:5000/api`
  static String get baseUrl {
    const envUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (envUrl.isNotEmpty) return envUrl;
    if (kIsWeb) return 'http://localhost:5000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  static String get serverRootUrl => baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

  static String resolveMediaUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$serverRootUrl$path';
  }
}
