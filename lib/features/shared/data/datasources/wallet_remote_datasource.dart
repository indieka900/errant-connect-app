import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/utils/paginated.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final walletRemoteDatasourceProvider = Provider<WalletRemoteDatasource>((ref) {
  return WalletRemoteDatasource(ref.watch(dioProvider));
});

class WalletRemoteDatasource {
  WalletRemoteDatasource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getWallet() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/wallet');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getTransactions({int limit = 50}) async {
    try {
      final response = await _dio.get<dynamic>('/wallet/transactions',
          queryParameters: {'limit': limit});
      return parsePaginatedList(response.data);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getWithdrawals({int limit = 20}) async {
    try {
      final response = await _dio.get<dynamic>('/wallet/withdrawals',
          queryParameters: {'limit': limit});
      return parsePaginatedList(response.data);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> topUp(
      {required double amount, required String phoneNumber}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/wallet/top-up',
        data: {'amount': amount, 'phoneNumber': phoneNumber},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> queryTopUp(String topUpId) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>('/wallet/top-ups/$topUpId/query-mpesa');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> requestWithdrawal({
    required double amount,
    required String phoneNumber,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/wallet/withdrawal-request',
        data: {'amount': amount, 'phoneNumber': phoneNumber},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
