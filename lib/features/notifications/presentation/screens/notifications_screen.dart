import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get<Map<String, dynamic>>('/notifications',
      queryParameters: {'page': 1, 'limit': 30});
  final data = response.data?['data'];
  if (data is List) return data.cast<Map<String, dynamic>>();
  return [];
});

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(dioProvider).patch('/notifications/read-all');
              ref.invalidate(notificationsProvider);
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notifications.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(notificationsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
                title: 'No notifications', message: 'You are all caught up.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final n = items[i];
                final createdAt =
                    DateTime.tryParse(n['createdAt'] as String? ?? '');
                return ListTile(
                  title: Text(n['title'] as String? ?? 'Notification'),
                  subtitle: Text(n['message'] as String? ?? ''),
                  trailing: createdAt == null
                      ? null
                      : Text(Formatters.relative(createdAt),
                          style: Theme.of(context).textTheme.bodySmall),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
