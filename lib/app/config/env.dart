import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  /// Android emulator → host machine localhost.
  /// iOS simulator: http://127.0.0.1:3000
  /// Physical device: use your machine LAN IP.
  static const String _dartDefinedApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get apiBaseUrl {
    final dotenvValue =
        dotenv.isInitialized ? dotenv.env['API_BASE_URL']?.trim() : null;
    if (dotenvValue != null && dotenvValue.isNotEmpty) {
      return dotenvValue;
    }
    if (_dartDefinedApiBaseUrl.isNotEmpty) {
      return _dartDefinedApiBaseUrl;
    }
    return 'http://10.0.2.2:3000';
  }

  static const String appName = 'ErrandConnect';
}
