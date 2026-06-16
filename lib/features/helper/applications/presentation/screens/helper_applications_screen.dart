import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/application_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final helperApplicationsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(applicationRemoteDatasourceProvider).myApplications();
});

class HelperApplicationsScreen extends ConsumerWidget {
  const HelperApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apps = ref.watch(helperApplicationsProvider);
    return HelperShell(
      title: 'My Applications',
      child: apps.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(helperApplicationsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
                title: 'No applications',
                message: 'Browse tasks and apply to get started.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(helperApplicationsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final app = items[i];
                final task = app['task'] as Map<String, dynamic>?;
                final taskId =
                    task?['id'] as String? ?? app['taskId'] as String?;
                return Card(
                  child: ListTile(
                    title: Text(task?['title'] as String? ?? 'Application'),
                    subtitle: Text(
                      '${app['status'] as String? ?? ''} · ${Formatters.currency((app['proposedPrice'] as num?) ?? task?['budget'] as num? ?? 0)}',
                    ),
                    trailing: StatusBadge(
                        label: app['status'] as String? ?? 'PENDING',
                        tone: StatusTone.info),
                    onTap: taskId == null
                        ? null
                        : () => context.push('/tasks/$taskId'),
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
