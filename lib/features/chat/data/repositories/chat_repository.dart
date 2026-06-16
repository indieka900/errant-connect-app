import 'package:errantconnect_mobile/core/realtime/realtime_service.dart';
import 'package:errantconnect_mobile/core/realtime/realtime_scope.dart';
import 'package:errantconnect_mobile/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:errantconnect_mobile/features/chat/data/models/chat_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    remote: ref.watch(chatRemoteDatasourceProvider),
    realtime: ref.watch(realtimeServiceProvider),
  );
});

class ChatRepository {
  ChatRepository({required this.remote, required this.realtime});

  final ChatRemoteDatasource remote;
  final RealtimeService realtime;

  Stream<RealtimeConnectionStatus> get connectionStatus =>
      realtime.connectionStatus;
  Stream<ChatMessageModel> get messages => realtime.messages;
  Stream<ChatReadEvent> get readReceipts => realtime.readReceipts;
  Stream<ChatTypingEvent> get typingEvents => realtime.typingEvents;
  Stream<Map<String, dynamic>> get roomUpdates => realtime.roomUpdates;

  Future<List<ChatRoomModel>> getRooms() => remote.getRooms();

  Future<List<ChatMessageModel>> getMessages(String roomId) =>
      remote.getMessages(roomId);

  Future<void> markRead(String roomId) async {
    realtime.markRead(roomId);
    await remote.markRead(roomId);
  }

  Future<ChatMessageModel> sendMessage({
    required String roomId,
    required String content,
    String? fileUrl,
  }) async {
    try {
      return await realtime.sendMessage(
        roomId: roomId,
        content: content,
        fileUrl: fileUrl,
      );
    } catch (_) {
      return remote.sendMessage(
        roomId: roomId,
        content: content,
        fileUrl: fileUrl,
      );
    }
  }

  void joinRoom(String roomId) => realtime.joinRoom(roomId);

  void leaveRoom(String roomId) => realtime.leaveRoom(roomId);

  void sendTyping(String roomId, bool isTyping) =>
      realtime.sendTyping(roomId, isTyping);
}
