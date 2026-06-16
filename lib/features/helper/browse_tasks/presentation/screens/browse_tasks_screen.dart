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

final browseTasksProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final ds = ref.watch(taskRemoteDatasourceProvider);
  final result = await ds.browseTasks(query: {'page': 1, 'limit': 20});
  final data = result['data'];
  if (data is List) return data.cast<Map<String, dynamic>>();
  return [];
});

class BrowseTasksScreen extends ConsumerWidget {
  const BrowseTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(browseTasksProvider);

    return HelperShell(
      title: 'Browse Tasks',
      child: tasks.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(browseTasksProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
                title: 'No open tasks',
                message: 'Check back soon for new opportunities.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(browseTasksProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final task = items[i];
                final id = task['id'] as String;
                return Card(
                  child: ListTile(
                    title: Text(task['title'] as String? ?? 'Task'),
                    subtitle: Text(
                      '${task['category']?['name'] ?? 'General'} · ${Formatters.currency((task['budget'] as num?) ?? 0)}',
                    ),
                    trailing: StatusBadge(
                        label: task['status'] as String? ?? 'OPEN',
                        tone: StatusTone.info),
                    onTap: () => context.push('/tasks/$id'),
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
