import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sharedRemoteDatasourceProvider = Provider<SharedRemoteDatasource>((ref) {
  return SharedRemoteDatasource(ref.watch(dioProvider));
});

class SharedRemoteDatasource {
  SharedRemoteDatasource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> getLocations() async {
    try {
      final response = await _dio.get<List<dynamic>>('/locations');
      return response.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<UserModel> completeOnboarding({required String locationId}) async {
    try {
      await _dio
          .patch('/users/me/onboarding', data: {'locationId': locationId});
      final me = await _dio.get<Map<String, dynamic>>('/auth/me');
      return UserModel.fromJson(me.data!);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> uploadFile(FormData formData) async {
    try {
      final response =
          await _dio.post<Map<String, dynamic>>('/upload', data: formData);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getTaskCategories() async {
    try {
      final response = await _dio.get<List<dynamic>>('/task-categories');
      return response.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSkills() async {
    try {
      final response = await _dio.get<List<dynamic>>('/skills');
      return response.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSubscriptionPlans() async {
    try {
      final response = await _dio.get<List<dynamic>>('/subscriptions/plans');
      return response.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Current subscription envelope: `{ subscription, plan, latestPayment, queuedSubscriptions }`.
  Future<Map<String, dynamic>> getCurrentSubscription() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/subscriptions/me');
      return response.data ?? {};
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Initiate checkout. Returns a SubscriptionPayment. For `WALLET` it completes
  /// immediately (`status: COMPLETED`); for `MPESA` it is `INITIATED` and must be
  /// polled via [querySubscriptionMpesa].
  Future<Map<String, dynamic>> subscriptionCheckout({
    required String planId,
    required String billingCycle, // 'monthly' | 'annual'
    required String paymentMethod, // 'WALLET' | 'MPESA'
    String? phoneNumber,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/subscriptions/checkout',
        data: {
          'planId': planId,
          'billingCycle': billingCycle,
          'paymentMethod': paymentMethod,
          if (phoneNumber != null && phoneNumber.isNotEmpty)
            'phoneNumber': phoneNumber,
        },
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> querySubscriptionMpesa(String paymentId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/subscriptions/payments/$paymentId/query-mpesa',
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> cancelQueuedSubscription() async {
    try {
      final response =
          await _dio.delete<Map<String, dynamic>>('/subscriptions/queued');
      return response.data ?? {};
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>?> getMyVerification() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>?>('/users/me/verification');
      return response.data;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> submitVerification({
    required String idDocumentUrl,
    required String selfieUrl,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/users/me/verification',
        data: {'idDocumentUrl': idDocumentUrl, 'selfieUrl': selfieUrl},
      );
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> createReport(Map<String, dynamic> body) async {
    try {
      final response =
          await _dio.post<Map<String, dynamic>>('/reports', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async {
    try {
      final response =
          await _dio.patch<Map<String, dynamic>>('/users/me', data: body);
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Map<String, dynamic>> getHelperProfile() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/helper-profiles/me');
      return response.data!;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> getReviewsGiven() async {
    try {
      final response = await _dio
          .get<dynamic>('/reviews/me/given', queryParameters: {'limit': 30});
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

  Future<void> requestPhoneOtp() async {
    try {
      await _dio.post('/auth/phone/request-otp');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> verifyPhoneOtp(String code) async {
    try {
      await _dio.post('/auth/phone/verify', data: {'code': code});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> requestEmailVerification() async {
    try {
      await _dio.post('/auth/email/request-verification');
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

  Future<void> requestAdminTwoFactor() async {
    try {
      await _dio.post('/auth/admin/2fa/request');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> enableAdminTwoFactor(String code) async {
    try {
      await _dio.post('/auth/admin/2fa/enable', data: {'code': code});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> disableAdminTwoFactor() async {
    try {
      await _dio.post('/auth/admin/2fa/disable');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
