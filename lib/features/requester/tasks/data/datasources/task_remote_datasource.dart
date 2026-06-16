import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskRemoteDatasourceProvider = Provider<TaskRemoteDatasource>((ref) {
  return TaskRemoteDatasource(ref.watch(dioProvider));
});

class TaskRemoteDatasource {
  TaskRemoteDatasource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getTask(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/tasks/$id');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> browseTasks(
      {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/tasks/browse',
          queryParameters: query);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> myTasks(
      {required String mode, int page = 1}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/tasks/my-tasks',
        queryParameters: {'mode': mode, 'page': page, 'limit': 20},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> body) async {
    try {
      final response =
          await _dio.post<Map<String, dynamic>>('/tasks', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> updateTask(
      String id, Map<String, dynamic> body) async {
    try {
      final response =
          await _dio.patch<Map<String, dynamic>>('/tasks/$id', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> submitProof(
      String taskId, Map<String, dynamic> body) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>('/tasks/$taskId/proofs', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> updateTaskStatus(
      String id, String status) async {
    try {
      final response = await _dio
          .patch<Map<String, dynamic>>('/tasks/$id', data: {'status': status});
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> postponeTask(
      String id, Map<String, dynamic> body) async {
    try {
      final response = await _dio
          .patch<Map<String, dynamic>>('/tasks/$id/postpone', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> cancelTask(String id, {String? reason}) async {
    try {
      final response = await _dio
          .delete<Map<String, dynamic>>('/tasks/$id', data: {'reason': reason});
      return response.data ?? {};
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getHelperMatches(String taskId) async {
    try {
      final response = await _dio.get<List<dynamic>>(
          '/algorithms/tasks/$taskId/helper-matches',
          queryParameters: {'limit': 50});
      return response.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> suggestPrice(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
          '/algorithms/tasks/price-suggestion',
          data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> openDispute(Map<String, dynamic> body) async {
    try {
      final response =
          await _dio.post<Map<String, dynamic>>('/disputes', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getMyDisputes() async {
    try {
      final response =
          await _dio.get<dynamic>('/disputes', queryParameters: {'limit': 50});
      final data = response.data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        return (data['data'] as List).cast<Map<String, dynamic>>();
      }
      if (data is List) return data.cast<Map<String, dynamic>>();
      return [];
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> addDisputeEvidence(
      String disputeId, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
          '/disputes/$disputeId/evidence',
          data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> approveProof(
      String taskId, String proofId) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
          '/tasks/$taskId/proofs/$proofId',
          data: {'approved': true});
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
