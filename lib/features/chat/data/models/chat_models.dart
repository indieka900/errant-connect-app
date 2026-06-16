enum ChatMessageLocalStatus { sent, sending, uploading, failed }

class ChatUserModel {
  const ChatUserModel({
    required this.id,
    this.firstName,
    this.lastName,
    this.profilePhoto,
    this.online = false,
    this.lastSeenAt,
  });

  final String id;
  final String? firstName;
  final String? lastName;
  final String? profilePhoto;
  final bool online;
  final DateTime? lastSeenAt;

  String get displayName {
    final name = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return name.isEmpty ? 'Conversation' : name;
  }

  factory ChatUserModel.fromJson(Map<String, dynamic> json) => ChatUserModel(
        id: json['id'] as String? ?? '',
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        profilePhoto: json['profilePhoto'] as String?,
        online: json['online'] == true,
        lastSeenAt: DateTime.tryParse(json['lastSeenAt'] as String? ?? ''),
      );

  ChatUserModel copyWith({bool? online, DateTime? lastSeenAt}) => ChatUserModel(
        id: id,
        firstName: firstName,
        lastName: lastName,
        profilePhoto: profilePhoto,
        online: online ?? this.online,
        lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      );
}

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    this.fileUrl,
    this.readBy = const [],
    this.sender,
    this.localStatus = ChatMessageLocalStatus.sent,
    this.localFileName,
  });

  final String id;
  final String roomId;
  final String senderId;
  final String content;
  final String? fileUrl;
  final List<String> readBy;
  final DateTime createdAt;
  final ChatUserModel? sender;
  final ChatMessageLocalStatus localStatus;
  final String? localFileName;

  bool get isLocal => id.startsWith('local-');

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final readBy = json['readBy'];
    return ChatMessageModel(
      id: json['id'] as String? ?? '',
      roomId: json['roomId'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      content: json['content'] as String? ?? '',
      fileUrl: json['fileUrl'] as String?,
      readBy: readBy is List ? readBy.map((e) => e.toString()).toList() : [],
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      sender: json['sender'] is Map
          ? ChatUserModel.fromJson(
              Map<String, dynamic>.from(json['sender'] as Map))
          : null,
    );
  }

  ChatMessageModel copyWith({
    String? id,
    String? content,
    String? fileUrl,
    List<String>? readBy,
    ChatMessageLocalStatus? localStatus,
    String? localFileName,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      roomId: roomId,
      senderId: senderId,
      content: content ?? this.content,
      fileUrl: fileUrl ?? this.fileUrl,
      readBy: readBy ?? this.readBy,
      createdAt: createdAt,
      sender: sender,
      localStatus: localStatus ?? this.localStatus,
      localFileName: localFileName ?? this.localFileName,
    );
  }
}

class ChatRoomModel {
  const ChatRoomModel({
    required this.id,
    this.taskId,
    this.participants = const [],
    this.otherParticipant,
    this.lastMessage,
    this.unreadCount = 0,
    this.updatedAt,
  });

  final String id;
  final String? taskId;
  final List<ChatUserModel> participants;
  final ChatUserModel? otherParticipant;
  final ChatMessageModel? lastMessage;
  final int unreadCount;
  final DateTime? updatedAt;

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    final participants = json['participants'];
    return ChatRoomModel(
      id: json['id'] as String? ?? '',
      taskId: json['taskId'] as String?,
      participants: participants is List
          ? participants
              .whereType<Map>()
              .map((e) => ChatUserModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      otherParticipant: json['otherParticipant'] is Map
          ? ChatUserModel.fromJson(
              Map<String, dynamic>.from(json['otherParticipant'] as Map),
            )
          : null,
      lastMessage: json['lastMessage'] is Map
          ? ChatMessageModel.fromJson(
              Map<String, dynamic>.from(json['lastMessage'] as Map),
            )
          : null,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  ChatUserModel? otherFor(String? currentUserId) {
    if (otherParticipant != null) return otherParticipant;
    if (participants.isEmpty) return null;
    return participants.firstWhere(
      (user) => currentUserId == null || user.id != currentUserId,
      orElse: () => participants.first,
    );
  }

  ChatRoomModel copyWith({
    ChatMessageModel? lastMessage,
    int? unreadCount,
    List<ChatUserModel>? participants,
  }) {
    return ChatRoomModel(
      id: id,
      taskId: taskId,
      participants: participants ?? this.participants,
      otherParticipant: otherParticipant,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: updatedAt,
    );
  }
}

class ChatTypingEvent {
  const ChatTypingEvent({
    required this.roomId,
    required this.userId,
    required this.isTyping,
  });

  final String roomId;
  final String userId;
  final bool isTyping;

  factory ChatTypingEvent.fromJson(Map<String, dynamic> json) =>
      ChatTypingEvent(
        roomId: json['roomId'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        isTyping: json['isTyping'] == true,
      );
}

class ChatReadEvent {
  const ChatReadEvent({required this.roomId, required this.userId});

  final String roomId;
  final String userId;

  factory ChatReadEvent.fromJson(Map<String, dynamic> json) => ChatReadEvent(
        roomId: json['roomId'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
      );
}

class PresenceEvent {
  const PresenceEvent({
    required this.userId,
    required this.online,
    this.lastSeenAt,
  });

  final String userId;
  final bool online;
  final DateTime? lastSeenAt;

  factory PresenceEvent.fromJson(Map<String, dynamic> json) => PresenceEvent(
        userId: json['userId'] as String? ?? '',
        online: json['online'] == true,
        lastSeenAt: DateTime.tryParse(json['lastSeenAt'] as String? ?? ''),
      );
}
