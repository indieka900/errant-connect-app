import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/utils/paginated.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final applicationRemoteDatasourceProvider =
    Provider<ApplicationRemoteDatasource>((ref) {
  return ApplicationRemoteDatasource(ref.watch(dioProvider));
});

class ApplicationRemoteDatasource {
  ApplicationRemoteDatasource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> apply(String taskId,
      {double? proposedPrice, String? message}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/applications/tasks/$taskId',
        data: {
          if (proposedPrice != null) 'proposedPrice': proposedPrice,
          if (message != null && message.isNotEmpty) 'message': message,
        },
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> myApplications({int page = 1}) async {
    try {
      final response = await _dio.get<dynamic>(
        '/applications/my',
        queryParameters: {'page': page, 'limit': 20},
      );
      return parsePaginatedList(response.data);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> forTask(String taskId) async {
    try {
      final response = await _dio.get<dynamic>('/applications/tasks/$taskId');
      return parsePaginatedList(response.data);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> accept(String applicationId) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>('/applications/$applicationId/accept');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> reject(String applicationId) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>('/applications/$applicationId/reject');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> createOffer(String applicationId,
      {required double amount, String? message}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/applications/$applicationId/offers',
        data: {'amount': amount, if (message != null) 'message': message},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getOffers(String applicationId) async {
    try {
      final response =
          await _dio.get<List<dynamic>>('/applications/$applicationId/offers');
      return response.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> respondOffer(
      String offerId, String status) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/applications/offers/$offerId/respond',
        data: {'status': status},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
