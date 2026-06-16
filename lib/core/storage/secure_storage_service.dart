import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:errantconnect_mobile/core/constants/api_constants.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> saveTokens(
      {required String accessToken, required String refreshToken}) async {
    await write(ApiConstants.accessTokenKey, accessToken);
    await write(ApiConstants.refreshTokenKey, refreshToken);
  }

  Future<String?> getAccessToken() => read(ApiConstants.accessTokenKey);

  Future<String?> getRefreshToken() => read(ApiConstants.refreshTokenKey);

  Future<void> saveUserJson(Map<String, dynamic> user) async {
    await write(ApiConstants.userKey, jsonEncode(user));
  }

  Future<Map<String, dynamic>?> getUserJson() async {
    final raw = await read(ApiConstants.userKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clearSession() async {
    await delete(ApiConstants.accessTokenKey);
    await delete(ApiConstants.refreshTokenKey);
    await delete(ApiConstants.userKey);
  }

  // ── Onboarding ─────────────────────────────────────────────────────────────
  Future<void> setOnboardingSeen() =>
      write(ApiConstants.onboardingSeenKey, 'true');

  Future<bool> hasSeenOnboarding() async =>
      (await read(ApiConstants.onboardingSeenKey)) == 'true';

  // ── Convenience: remember last signed-in email for the login form ──────────
  Future<void> saveLastEmail(String email) =>
      write(ApiConstants.lastEmailKey, email);

  Future<String?> getLastEmail() => read(ApiConstants.lastEmailKey);
}
