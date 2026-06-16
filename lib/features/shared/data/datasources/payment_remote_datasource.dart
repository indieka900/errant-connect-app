import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/utils/paginated.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentRemoteDatasourceProvider = Provider<PaymentRemoteDatasource>((ref) {
  return PaymentRemoteDatasource(ref.watch(dioProvider));
});

class PaymentRemoteDatasource {
  PaymentRemoteDatasource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> myPayments({int page = 1}) async {
    try {
      final response = await _dio.get<dynamic>(
        '/payments/my',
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
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> queryTaskPayment(String taskId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>('/payments/task/$taskId/query-mpesa');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}