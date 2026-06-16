import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/utils/paginated.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentRemoteDatasourceProvider =
    Provider<PaymentRemoteDatasource>((ref) {
  return PaymentRemoteDatasource(ref.watch(dioProvider));
});

class PaymentRemoteDatasource {
  PaymentRemoteDatasource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> myPayments({int page = 1}) async {
    try {
      final response = await _dio.get<dynamic>(
        '/payments/me',
        queryParameters: {'page': page, 'limit': 20},
      );
      return parsePaginatedList(response.data);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> initiateEscrow({
    required String taskId,
    required String phoneNumber,
    double? amount,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/payments/initiate',
        data: {
          'taskId': taskId,
          'phoneNumber': phoneNumber,
          if (amount != null) 'amount': amount,
        },
      );
      return _requirePaymentPayload(response.data, 'initiate escrow');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> queryTaskPayment(String taskId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/payments/task/$taskId/query-mpesa',
      );
      return _requirePaymentPayload(response.data, 'query payment status');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> getTaskPayment(String taskId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/payments/task/$taskId',
      );
      return _requirePaymentPayload(response.data, 'load task payment');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> getPayment(String paymentId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/payments/$paymentId',
      );
      return _requirePaymentPayload(response.data, 'load payment');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Map<String, dynamic> _requirePaymentPayload(
    Map<String, dynamic>? data,
    String action,
  ) {
    if (data == null || data.isEmpty) {
      throw StateError('Could not $action: empty payment response');
    }
    final status = data['status'];
    if (status != null && status is! String) {
      throw StateError('Could not $action: invalid payment status response');
    }
    return data;
  }
}
