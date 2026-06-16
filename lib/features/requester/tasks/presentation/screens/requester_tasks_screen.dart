import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/requester/tasks/data/datasources/task_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final requesterTasksProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final result =
      await ref.watch(taskRemoteDatasourceProvider).myTasks(mode: 'requester');
  final data = result['data'];
  if (data is List) return data.cast<Map<String, dynamic>>();
  return [];
});

class RequesterTasksScreen extends ConsumerWidget {
  const RequesterTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(requesterTasksProvider);

    return RequesterShell(
      title: 'My Tasks',
      child: tasks.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(requesterTasksProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
                title: 'No tasks yet',
                message: 'Create your first task to get started.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(requesterTasksProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final task = items[i];
                return Card(
                  child: ListTile(
                    title: Text(task['title'] as String? ?? 'Task'),
                    subtitle: Text(
                        Formatters.currency((task['budget'] as num?) ?? 0)),
                    trailing:
                        StatusBadge(label: task['status'] as String? ?? 'OPEN'),
                    onTap: () => context.push('/tasks/${task['id']}'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
