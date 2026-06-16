import 'dart:async';

import 'package:errantconnect_mobile/app/config/app_config.dart';
import 'package:errantconnect_mobile/features/chat/data/models/chat_models.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

enum RealtimeConnectionStatus { disconnected, connecting, connected }

class RealtimeService {
  io.Socket? _socket;
  String? _token;

  final _connectionController =
      StreamController<RealtimeConnectionStatus>.broadcast();
  final _messageController = StreamController<ChatMessageModel>.broadcast();
  final _roomUpdateController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _readController = StreamController<ChatReadEvent>.broadcast();
  final _typingController = StreamController<ChatTypingEvent>.broadcast();
  final _presenceController = StreamController<PresenceEvent>.broadcast();

  Stream<RealtimeConnectionStatus> get connectionStatus =>
      _connectionController.stream;
  Stream<ChatMessageModel> get messages => _messageController.stream;
  Stream<Map<String, dynamic>> get roomUpdates => _roomUpdateController.stream;
  Stream<ChatReadEvent> get readReceipts => _readController.stream;
  Stream<ChatTypingEvent> get typingEvents => _typingController.stream;
  Stream<PresenceEvent> get presenceEvents => _presenceController.stream;

  bool get isConnected => _socket?.connected == true;

  void connect(String token) {
    if (_token == token && _socket != null) {
      if (_socket!.connected) return;
      _socket!.connect();
      return;
    }

    disconnect();
    _token = token;
    _connectionController.add(RealtimeConnectionStatus.connecting);

    final options = io.OptionBuilder()
        .setTransports(['websocket', 'polling'])
        .setAuth({'token': token})
        .setExtraHeaders({'Authorization': 'Bearer $token'})
        .enableReconnection()
        .setReconnectionAttempts(999999)
        .setReconnectionDelay(700)
        .setReconnectionDelayMax(6000)
        .setTimeout(15000)
        .setAckTimeout(7000)
        .disableAutoConnect()
        .build();

    final socket = io.io(AppConfig.apiBaseUrl, options);
    _socket = socket;

    socket.onConnect((_) {
      _connectionController.add(RealtimeConnectionStatus.connected);
    });
    socket.onDisconnect((_) {
      _connectionController.add(RealtimeConnectionStatus.disconnected);
    });
    socket.onConnectError((_) {
      _connectionController.add(RealtimeConnectionStatus.disconnected);
    });
    socket.onError((_) {
      _connectionController.add(RealtimeConnectionStatus.disconnected);
    });
    socket.on('chat:message', (data) {
      final json = _asMap(data);
      if (json != null) _messageController.add(ChatMessageModel.fromJson(json));
    });
    socket.on('chat:room:update', (data) {
      final json = _asMap(data);
      if (json != null) _roomUpdateController.add(json);
    });
    socket.on('chat:read', (data) {
      final json = _asMap(data);
      if (json != null) _readController.add(ChatReadEvent.fromJson(json));
    });
    socket.on('chat:typing', (data) {
      final json = _asMap(data);
      if (json != null) _typingController.add(ChatTypingEvent.fromJson(json));
    });
    socket.on('presence:update', (data) {
      final json = _asMap(data);
      if (json != null) _presenceController.add(PresenceEvent.fromJson(json));
    });

    socket.connect();
  }

  void joinRoom(String roomId) =>
      _socket?.emit('chat:join', {'roomId': roomId});

  void leaveRoom(String roomId) =>
      _socket?.emit('chat:leave', {'roomId': roomId});

  void markRead(String roomId) =>
      _socket?.emit('chat:read', {'roomId': roomId});

  void sendTyping(String roomId, bool isTyping) {
    _socket?.emit('chat:typing', {'roomId': roomId, 'isTyping': isTyping});
  }

  Future<ChatMessageModel> sendMessage({
    required String roomId,
    required String content,
    String? fileUrl,
  }) async {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      throw StateError('Socket is not connected');
    }

    final data = await socket.timeout(7000).emitWithAckAsync('chat:send', {
      'roomId': roomId,
      'content': content,
      if (fileUrl != null && fileUrl.isNotEmpty) 'fileUrl': fileUrl,
    });
    final json = _asMap(data);
    if (json == null || json['ok'] != true || json['message'] is! Map) {
      throw StateError(json?['error'] as String? ?? 'Socket send failed');
    }
    return ChatMessageModel.fromJson(
      Map<String, dynamic>.from(json['message'] as Map),
    );
  }

  void disconnect() {
    final socket = _socket;
    _socket = null;
    _token = null;
    socket?.dispose();
    _connectionController.add(RealtimeConnectionStatus.disconnected);
  }

  void dispose() {
    disconnect();
    _connectionController.close();
    _messageController.close();
    _roomUpdateController.close();
    _readController.close();
    _typingController.close();
    _presenceController.close();
  }

  Map<String, dynamic>? _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }
}
