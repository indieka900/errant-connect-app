import 'dart:io';

import 'package:errantconnect_mobile/core/realtime/realtime_service.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/chat/data/chat_providers.dart';
import 'package:errantconnect_mobile/features/chat/data/models/chat_models.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _send({File? file}) async {
    final text = _controller.text;
    if (text.trim().isEmpty && file == null) return;
    FocusScope.of(context).unfocus();
    _controller.clear();
    await ref
        .read(chatRoomControllerProvider(widget.roomId).notifier)
        .sendMessage(content: text, attachment: file);
    _scrollToBottom();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles();
    final path = result?.files.single.path;
    if (path == null) return;
    final file = File(path);
    final size = await file.length();
    if (size > 50 * 1024 * 1024) {
      AppToast.error('File is too large. Max 50 MB.');
      return;
    }
    await _send(file: file);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatRoomControllerProvider(widget.roomId));
    final rooms = ref.watch(chatRoomsProvider).valueOrNull ?? const [];
    final currentUser = ref.watch(authProvider).user;
    final room = rooms.where((item) => item.id == widget.roomId).firstOrNull;
    final other = room?.otherFor(currentUser?.id);
    final name = other?.displayName ?? 'Conversation';

    ref.listen(chatRoomControllerProvider(widget.roomId), (_, next) {
      if (next.error != null) AppToast.error(next.error!);
    });

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              _subtitle(state.connectionStatus, other?.online == true),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                if (state.loading) {
                  return const LoadingView(message: 'Loading messages...');
                }
                if (state.error != null && state.messages.isEmpty) {
                  return ErrorView(
                    message: state.error!,
                    onRetry: () => ref
                        .read(
                            chatRoomControllerProvider(widget.roomId).notifier)
                        .refresh(),
                  );
                }
                if (state.messages.isEmpty) {
                  return const EmptyState(
                    title: 'No messages yet',
                    message:
                        'Send the first message to start the conversation.',
                    icon: Icons.chat_bubble_outline,
                  );
                }
                _scrollToBottom();
                return RefreshIndicator(
                  onRefresh: () => ref
                      .read(chatRoomControllerProvider(widget.roomId).notifier)
                      .refresh(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                    itemCount: state.messages.length +
                        (state.typingUserIds.isEmpty ? 0 : 1),
                    itemBuilder: (_, i) {
                      if (i >= state.messages.length) {
                        return const _TypingBubble();
                      }
                      final message = state.messages[i];
                      final mine = message.senderId == currentUser?.id;
                      final previous = i > 0 ? state.messages[i - 1] : null;
                      final grouped = previous != null &&
                          previous.senderId == message.senderId;
                      return _MessageBubble(
                        message: message,
                        mine: mine,
                        grouped: grouped,
                        onRetry: message.localStatus ==
                                ChatMessageLocalStatus.failed
                            ? () => ref
                                .read(chatRoomControllerProvider(widget.roomId)
                                    .notifier)
                                .retry(message.id)
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          ),
          _Composer(
            controller: _controller,
            sending: state.sending,
            onChanged: () => ref
                .read(chatRoomControllerProvider(widget.roomId).notifier)
                .setTyping(),
            onAttach: _pickAttachment,
            onSend: () => _send(),
          ),
        ],
      ),
    );
  }

  String _subtitle(RealtimeConnectionStatus status, bool online) {
    return switch (status) {
      RealtimeConnectionStatus.connected => online ? 'Online' : 'Connected',
      RealtimeConnectionStatus.connecting => 'Connecting...',
      RealtimeConnectionStatus.disconnected => 'Offline - sending will retry',
    };
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.grouped,
    this.onRetry,
  });

  final ChatMessageModel message;
  final bool mine;
  final bool grouped;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = message.localStatus;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        margin: EdgeInsets.only(
          top: grouped ? 4 : 12,
          bottom: 2,
          left: mine ? 48 : 0,
          right: mine ? 0 : 48,
        ),
        padding: const EdgeInsets.fromLTRB(13, 9, 13, 7),
        decoration: BoxDecoration(
          color: mine ? theme.colorScheme.primary : theme.colorScheme.surface,
          border:
              mine ? null : Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 5),
            bottomRight: Radius.circular(mine ? 5 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.content.isNotEmpty)
              Text(
                message.content,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: mine
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                  height: 1.35,
                ),
              ),
            if (message.fileUrl != null && message.fileUrl!.isNotEmpty) ...[
              if (message.content.isNotEmpty) const SizedBox(height: 8),
              _AttachmentPreview(
                fileUrl: message.fileUrl!,
                fileName: message.localFileName,
                mine: mine,
              ),
            ],
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Formatters.time(message.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: mine
                        ? theme.colorScheme.onPrimary.withValues(alpha: 0.72)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (mine) ...[
                  const SizedBox(width: 6),
                  Icon(
                    _statusIcon(status, message.readBy.length > 1),
                    size: 14,
                    color: mine
                        ? theme.colorScheme.onPrimary.withValues(alpha: 0.78)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onRetry,
                    child: Text(
                      'Retry',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: mine
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.error,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _statusIcon(ChatMessageLocalStatus status, bool read) {
    return switch (status) {
      ChatMessageLocalStatus.uploading => Icons.cloud_upload_outlined,
      ChatMessageLocalStatus.sending => Icons.schedule,
      ChatMessageLocalStatus.failed => Icons.error_outline,
      ChatMessageLocalStatus.sent => read ? Icons.done_all : Icons.done,
    };
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({
    required this.fileUrl,
    required this.mine,
    this.fileName,
  });

  final String fileUrl;
  final bool mine;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final isImage = RegExp(r'\.(png|jpe?g|gif|webp)$', caseSensitive: false)
        .hasMatch(fileUrl);

    if (isImage && fileUrl.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          fileUrl,
          height: 150,
          width: 220,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _AttachmentChip(
            fileName: fileName,
            mine: mine,
          ),
        ),
      );
    }

    return _AttachmentChip(fileName: fileName, mine: mine);
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.mine, this.fileName});

  final bool mine;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: mine
            ? Colors.white.withValues(alpha: 0.14)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.attach_file,
            size: 18,
            color:
                mine ? theme.colorScheme.onPrimary : theme.colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              fileName ?? 'Attachment',
              style: theme.textTheme.labelMedium?.copyWith(
                color: mine
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 48, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Typing...',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onChanged,
    required this.onAttach,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onChanged;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border:
              Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              onPressed: sending ? null : onAttach,
              icon: const Icon(Icons.attach_file),
              tooltip: 'Attach file',
            ),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                enabled: !sending,
                onChanged: (_) => onChanged(),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 48,
              width: 48,
              child: IconButton.filled(
                onPressed: sending ? null : onSend,
                icon: sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                tooltip: 'Send',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
