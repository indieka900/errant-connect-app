import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final chatRoomsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get<List<dynamic>>('/chat/rooms');
  return response.data?.cast<Map<String, dynamic>>() ?? [];
});

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(chatRoomsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: rooms.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(chatRoomsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'No conversations yet',
              message: 'Open a task or profile to start chatting.',
              icon: Icons.chat_bubble_outline,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(chatRoomsProvider),
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final room = items[i];
                final id = room['id'] as String;
                final other = room['otherParticipant'] as Map<String, dynamic>?;
                final name = other == null
                    ? 'Conversation'
                    : '${other['firstName'] ?? ''} ${other['lastName'] ?? ''}'.trim();
                return ListTile(
                  leading: ProfileAvatar(url: other?['profilePhoto'] as String?, name: name),
                  title: Text(name),
                  subtitle: Text(room['lastMessage']?['content'] as String? ?? 'No messages yet'),
                  onTap: () => context.push('/chat/$id'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}