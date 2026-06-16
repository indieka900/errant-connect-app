import 'package:errantconnect_mobile/core/storage/secure_storage_service.dart';
import 'package:errantconnect_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasource(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    remote: ref.watch(authRemoteDatasourceProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

class AuthRepository {
  AuthRepository(
      {required AuthRemoteDatasource remote,
      required SecureStorageService storage})
      : _remote = remote,
        _storage = storage;

  final AuthRemoteDatasource _remote;
  final SecureStorageService _storage;

  Future<UserModel> login(
      {required String email, required String password}) async {
    final result = await _remote.login(email: email, password: password);
    await _persistSession(result.user, result.accessToken, result.refreshToken);
    await _storage.saveLastEmail(email);
    return result.user;
  }

  Future<bool> hasSeenOnboarding() => _storage.hasSeenOnboarding();

  Future<void> markOnboardingSeen() => _storage.setOnboardingSeen();

  Future<String?> lastEmail() => _storage.getLastEmail();

  Future<UserModel> register({
    required String email,
    required String phone,
    required String firstName,
    required String lastName,
    required String password,
    required String role,
    bool? canHelp,
  }) async {
    final result = await _remote.register(
      email: email,
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      password: password,
      role: role,
      canHelp: canHelp,
    );
    await _persistSession(result.user, result.accessToken, result.refreshToken);
    return result.user;
  }

  Future<UserModel?> restoreSession() async {
    final token = await _storage.getAccessToken();
    if (token == null) return null;
    try {
      final user = await _remote.me();
      await _storage.saveUserJson(user.toJson());
      return user;
    } catch (_) {
      await _storage.clearSession();
      return null;
    }
  }

  Future<void> logout() async {
    final refresh = await _storage.getRefreshToken();
    if (refresh != null) {
      try {
        await _remote.logout(refresh);
      } catch (_) {}
    }
    await _storage.clearSession();
  }

  Future<void> _persistSession(
      UserModel user, String access, String refresh) async {
    await _storage.saveTokens(accessToken: access, refreshToken: refresh);
    await _storage.saveUserJson(user.toJson());
  }

  Future<Map<String, dynamic>> passwordResetOptions(String identifier) =>
      _remote.passwordResetOptions(identifier);

  Future<Map<String, dynamic>> startPasswordReset({
    required String identifier,
    required String channel,
  }) =>
      _remote.startPasswordReset(identifier: identifier, channel: channel);

  Future<Map<String, dynamic>> verifyPasswordResetOtp({
    required String resetId,
    required String code,
  }) =>
      _remote.verifyPasswordResetOtp(resetId: resetId, code: code);

  Future<void> resetPassword(
          {required String token, required String newPassword}) =>
      _remote.resetPassword(token: token, newPassword: newPassword);

  Future<void> verifyEmail(String token) => _remote.verifyEmail(token);

  Future<UserModel> me() async {
    final user = await _remote.me();
    await _storage.saveUserJson(user.toJson());
    return user;
  }
}
