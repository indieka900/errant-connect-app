import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource(this._dio);

  final Dio _dio;

  Future<({UserModel user, String accessToken, String refreshToken})> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return _parseAuthResponse(response.data!);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<({UserModel user, String accessToken, String refreshToken})> register({
    required String email,
    required String phone,
    required String firstName,
    required String lastName,
    required String password,
    required String role,
    bool? canHelp,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'email': email,
          'phone': phone,
          'firstName': firstName,
          'lastName': lastName,
          'password': password,
          'role': role,
          if (canHelp != null) 'canHelp': canHelp,
        },
      );
      return _parseAuthResponse(response.data!);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<UserModel> me() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      return UserModel.fromJson(response.data!);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> passwordResetOptions(String identifier) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/password-reset/options',
        data: {'identifier': identifier},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> startPasswordReset({
    required String identifier,
    required String channel,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/password-reset/start',
        data: {'identifier': identifier, 'channel': channel},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> verifyPasswordResetOtp({
    required String resetId,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/password-reset/verify-otp',
        data: {'resetId': resetId, 'code': code},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> resetPassword(
      {required String token, required String newPassword}) async {
    try {
      await _dio.post('/auth/reset-password', data: {
        'token': token,
        'newPassword': newPassword,
      });
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> verifyEmail(String token) async {
    try {
      await _dio.post('/auth/verify-email', data: {'token': token});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  ({UserModel user, String accessToken, String refreshToken})
      _parseAuthResponse(
    Map<String, dynamic> data,
  ) {
    final accessToken = data['accessToken'] as String;
    final refreshToken = data['refreshToken'] as String;
    final nestedUser = data['user'];
    final userJson = nestedUser is Map<String, dynamic>
        ? Map<String, dynamic>.from(nestedUser)
        : (Map<String, dynamic>.from(data)
          ..remove('accessToken')
          ..remove('refreshToken'));
    final user = UserModel.fromJson(userJson);
    return (user: user, accessToken: accessToken, refreshToken: refreshToken);
  }
}
