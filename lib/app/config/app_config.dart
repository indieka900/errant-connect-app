import 'package:errantconnect_mobile/app/config/env.dart';

class AppConfig {
  static String get apiBaseUrl => Env.apiBaseUrl;
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const int defaultPageSize = 20;
}
