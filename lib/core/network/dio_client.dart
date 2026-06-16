import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/app/config/app_config.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/storage/secure_storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
    ),
  );

  dio.interceptors.add(ApiInterceptor(dio: dio, storage: storage));
  return dio;
});
