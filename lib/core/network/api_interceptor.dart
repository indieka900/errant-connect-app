import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/errors/app_exception.dart';
import 'package:errantconnect_mobile/core/storage/secure_storage_service.dart';

class ApiInterceptor extends Interceptor {
  ApiInterceptor({required Dio dio, required SecureStorageService storage})
      : _dio = dio,
        _storage = storage;

  final Dio _dio;
  final SecureStorageService _storage;
  bool _isRefreshing = false;

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final path = err.requestOptions.path;

    if (status == 401 &&
        !path.contains('/auth/refresh') &&
        !path.contains('/auth/login')) {
      try {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final token = await _storage.getAccessToken();
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $token';
          final response = await _dio.fetch(opts);
          return handler.resolve(response);
        }
      } catch (_) {
        await _storage.clearSession();
      }
    }

    handler.next(err);
  }

  Future<bool> _refreshToken() async {
    if (_isRefreshing) return false;
    _isRefreshing = true;
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'Authorization': null}),
      );

      final data = response.data as Map<String, dynamic>;
      await _storage.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return true;
    } finally {
      _isRefreshing = false;
    }
  }
}

String parseApiError(DioException error) {
  final data = error.response?.data;
  if (data is Map<String, dynamic>) {
    final message = data['message'];
    if (message is String) return message;
    if (message is List) return message.join(', ');
  }
  final uri = error.requestOptions.uri;
  if (error.type == DioExceptionType.connectionError) {
    return 'Could not connect to $uri. Check that the API server is running and that API_BASE_URL is reachable from this device.';
  }
  if (error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout) {
    return 'The request to $uri timed out. Check the API server and network connection.';
  }
  return error.message ?? 'Something went wrong';
}

Never throwApiException(DioException error) {
  throw AppException(parseApiError(error),
      statusCode: error.response?.statusCode);
}
