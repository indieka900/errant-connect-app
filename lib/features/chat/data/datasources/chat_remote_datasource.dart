import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/network/api_interceptor.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/features/chat/data/models/chat_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatRemoteDatasourceProvider = Provider<ChatRemoteDatasource>((ref) {
  return ChatRemoteDatasource(ref.watch(dioProvider));
});

class ChatRemoteDatasource {
  ChatRemoteDatasource(this._dio);

  final Dio _dio;

  Future<List<ChatRoomModel>> getRooms() async {
    try {
      final response = await _dio.get<dynamic>('/chat/rooms');
      final data = _normaliseList(response.data);
      return data.map(ChatRoomModel.fromJson).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<ChatRoomModel> getOrCreateRoom({
    required String otherUserId,
    String? taskId,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/chat/room',
        data: {
          'otherUserId': otherUserId,
          if (taskId != null) 'taskId': taskId,
        },
      );
      return ChatRoomModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<ChatMessageModel>> getMessages(
    String roomId, {
    int limit = 80,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/chat/room/$roomId/messages',
        queryParameters: {'limit': limit},
      );
      final data = _normaliseList(response.data);
      return data.map(ChatMessageModel.fromJson).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<ChatMessageModel> sendMessage({
    required String roomId,
    required String content,
    String? fileUrl,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/chat/message',
        data: {
          'roomId': roomId,
          'content': content,
          if (fileUrl != null && fileUrl.isNotEmpty) 'fileUrl': fileUrl,
        },
      );
      return ChatMessageModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> markRead(String roomId) async {
    try {
      await _dio.patch('/chat/room/$roomId/read');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  List<Map<String, dynamic>> _normaliseList(dynamic data) {
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map<String, dynamic> && data['data'] is List) {
      return (data['data'] as List).cast<Map<String, dynamic>>();
    }
    return const [];
  }
}
