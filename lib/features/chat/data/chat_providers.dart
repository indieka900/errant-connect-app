import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/realtime/realtime_service.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/chat/data/models/chat_models.dart';
import 'package:errantconnect_mobile/features/chat/data/repositories/chat_repository.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatRoomsProvider = FutureProvider<List<ChatRoomModel>>((ref) async {
  final repository = ref.watch(chatRepositoryProvider);
  final messageSub = repository.messages.listen((_) => ref.invalidateSelf());
  final roomSub = repository.roomUpdates.listen((_) => ref.invalidateSelf());
  ref.onDispose(messageSub.cancel);
  ref.onDispose(roomSub.cancel);
  return repository.getRooms();
});

final chatRoomControllerProvider = StateNotifierProvider.autoDispose
    .family<ChatRoomNotifier, ChatRoomState, String>((ref, roomId) {
  return ChatRoomNotifier(ref, roomId);
});

int unreadChatCount(List<ChatRoomModel> rooms) {
  return rooms.fold<int>(0, (total, room) => total + room.unreadCount);
}

class ChatRoomState {
  const ChatRoomState({
    this.messages = const [],
    this.loading = true,
    this.sending = false,
    this.error,
    this.typingUserIds = const {},
    this.connectionStatus = RealtimeConnectionStatus.disconnected,
  });

  final List<ChatMessageModel> messages;
  final bool loading;
  final bool sending;
  final String? error;
  final Set<String> typingUserIds;
  final RealtimeConnectionStatus connectionStatus;

  ChatRoomState copyWith({
    List<ChatMessageModel>? messages,
    bool? loading,
    bool? sending,
    String? error,
    bool clearError = false,
    Set<String>? typingUserIds,
    RealtimeConnectionStatus? connectionStatus,
  }) {
    return ChatRoomState(
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      sending: sending ?? this.sending,
      error: clearError ? null : error ?? this.error,
      typingUserIds: typingUserIds ?? this.typingUserIds,
      connectionStatus: connectionStatus ?? this.connectionStatus,
    );
  }
}

class ChatRoomNotifier extends StateNotifier<ChatRoomState> {
  ChatRoomNotifier(this._ref, this.roomId) : super(const ChatRoomState()) {
    _repository = _ref.read(chatRepositoryProvider);
    _repository.joinRoom(roomId);
    _subscriptions = [
      _repository.messages.listen(_handleIncomingMessage),
      _repository.typingEvents.listen(_handleTyping),
      _repository.readReceipts.listen(_handleRead),
      _repository.connectionStatus.listen(
        (status) => state = state.copyWith(connectionStatus: status),
      ),
    ];
    _load();
  }

  final Ref _ref;
  final String roomId;
  late final ChatRepository _repository;
  late final List<StreamSubscription<dynamic>> _subscriptions;
  final Map<String, ({String content, String? fileUrl})> _retryPayloads = {};
  Timer? _typingTimer;

  String? get _currentUserId => _ref.read(authProvider).user?.id;

  Future<void> _load() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final messages = await _repository.getMessages(roomId);
      state = state.copyWith(messages: _sort(messages), loading: false);
      await markRead();
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> refresh() => _load();

  Future<void> markRead() async {
    try {
      await _repository.markRead(roomId);
      _ref.invalidate(chatRoomsProvider);
    } catch (_) {}
  }

  Future<void> sendMessage({String? content, File? attachment}) async {
    final trimmed = content?.trim() ?? '';
    if (trimmed.isEmpty && attachment == null) return;

    final localId =
        'local-${DateTime.now().millisecondsSinceEpoch}-${state.messages.length}';
    final fallbackContent = trimmed.isNotEmpty
        ? trimmed
        : attachment?.path.split(Platform.pathSeparator).last ?? 'Attachment';
    final local = ChatMessageModel(
      id: localId,
      roomId: roomId,
      senderId: _currentUserId ?? '',
      content: fallbackContent,
      fileUrl: attachment?.path,
      readBy: [_currentUserId ?? ''],
      createdAt: DateTime.now(),
      localStatus: attachment == null
          ? ChatMessageLocalStatus.sending
          : ChatMessageLocalStatus.uploading,
      localFileName: attachment?.path.split(Platform.pathSeparator).last,
    );

    state = state.copyWith(
      messages: _sort([...state.messages, local]),
      sending: true,
      clearError: true,
    );

    try {
      String? fileUrl;
      if (attachment != null) {
        fileUrl = await _uploadAttachment(attachment);
        _replaceMessage(
          localId,
          local.copyWith(
            fileUrl: fileUrl,
            localStatus: ChatMessageLocalStatus.sending,
          ),
        );
      }

      final saved = await _repository.sendMessage(
        roomId: roomId,
        content: fallbackContent,
        fileUrl: fileUrl,
      );
      _retryPayloads.remove(localId);
      _replaceMessage(localId, saved);
      _ref.invalidate(chatRoomsProvider);
      _repository.sendTyping(roomId, false);
    } catch (e) {
      _retryPayloads[localId] = (content: fallbackContent, fileUrl: null);
      _replaceMessage(
        localId,
        local.copyWith(localStatus: ChatMessageLocalStatus.failed),
      );
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(sending: false);
    }
  }

  Future<void> retry(String localId) async {
    final payload = _retryPayloads[localId];
    if (payload == null) return;
    _replaceMessageById(
      localId,
      (message) =>
          message.copyWith(localStatus: ChatMessageLocalStatus.sending),
    );
    try {
      final saved = await _repository.sendMessage(
        roomId: roomId,
        content: payload.content,
        fileUrl: payload.fileUrl,
      );
      _retryPayloads.remove(localId);
      _replaceMessage(localId, saved);
      _ref.invalidate(chatRoomsProvider);
    } catch (e) {
      _replaceMessageById(
        localId,
        (message) =>
            message.copyWith(localStatus: ChatMessageLocalStatus.failed),
      );
      state = state.copyWith(error: e.toString());
    }
  }

  void setTyping() {
    _repository.sendTyping(roomId, true);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 900), () {
      _repository.sendTyping(roomId, false);
    });
  }

  Future<String> _uploadAttachment(File file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split(Platform.pathSeparator).last,
      ),
      'visibility': 'PRIVATE',
    });
    final result = await _ref.read(sharedRemoteDatasourceProvider).uploadFile(
          formData,
        );
    final url = result['url'] as String?;
    if (url == null || url.isEmpty) throw StateError('Upload failed');
    return url;
  }

  void _handleIncomingMessage(ChatMessageModel message) {
    if (message.roomId != roomId) return;
    final existing = state.messages.any((item) => item.id == message.id);
    if (existing) return;
    state = state.copyWith(messages: _sort([...state.messages, message]));
    if (message.senderId != _currentUserId) {
      markRead();
    }
  }

  void _handleTyping(ChatTypingEvent event) {
    if (event.roomId != roomId || event.userId == _currentUserId) return;
    final typing = {...state.typingUserIds};
    if (event.isTyping) {
      typing.add(event.userId);
    } else {
      typing.remove(event.userId);
    }
    state = state.copyWith(typingUserIds: typing);
  }

  void _handleRead(ChatReadEvent event) {
    if (event.roomId != roomId) return;
    state = state.copyWith(
      messages: state.messages.map((message) {
        if (message.senderId == event.userId ||
            message.readBy.contains(event.userId)) {
          return message;
        }
        return message.copyWith(readBy: [...message.readBy, event.userId]);
      }).toList(),
    );
  }

  void _replaceMessage(String localId, ChatMessageModel replacement) {
    state = state.copyWith(
      messages: _sort([
        for (final message in state.messages)
          if (message.id != localId && message.id != replacement.id) message,
        replacement,
      ]),
      clearError: true,
    );
  }

  void _replaceMessageById(
    String id,
    ChatMessageModel Function(ChatMessageModel message) update,
  ) {
    state = state.copyWith(
      messages: state.messages
          .map((message) => message.id == id ? update(message) : message)
          .toList(),
    );
  }

  List<ChatMessageModel> _sort(List<ChatMessageModel> messages) {
    return [...messages]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  void disposeRoom() {
    _typingTimer?.cancel();
    _repository.sendTyping(roomId, false);
    _repository.leaveRoom(roomId);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
  }

  @override
  void dispose() {
    disposeRoom();
    super.dispose();
  }
}
