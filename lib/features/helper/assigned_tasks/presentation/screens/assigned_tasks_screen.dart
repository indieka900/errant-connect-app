import 'dart:io';

import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/utils/upload_helper.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/requester/tasks/data/datasources/task_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

final assignedTasksProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final result =
      await ref.watch(taskRemoteDatasourceProvider).myTasks(mode: 'helper');
  final data = result['data'];
  if (data is List) return data.cast<Map<String, dynamic>>();
  return [];
});

class AssignedTasksScreen extends ConsumerWidget {
  const AssignedTasksScreen({super.key});

  Future<void> _submitProof(
      BuildContext context, WidgetRef ref, Map<String, dynamic> task) async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage();
    if (files.isEmpty || !context.mounted) return;
    final proofTypes =
        (task['requiredProofTypes'] as List?)?.cast<String>() ?? ['PHOTO'];
    try {
      for (final xfile in files) {
        final url = await uploadPrivateFile(ref, File(xfile.path));
        await ref
            .read(taskRemoteDatasourceProvider)
            .submitProof(task['id'] as String, {
          'proofType': proofTypes.first,
          'fileUrl': url,
        });
      }
      ref.invalidate(assignedTasksProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Proof submitted')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(assignedTasksProvider);
    return HelperShell(
      title: 'Assigned Tasks',
      child: tasks.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(assignedTasksProvider)),
        data: (items) {
          final assigned = items
              .where((t) => ['ASSIGNED', 'IN_PROGRESS', 'SUBMITTED']
                  .contains(t['status']))
              .toList();
          if (assigned.isEmpty) {
            return const EmptyState(
                title: 'No assigned tasks',
                message: 'Apply to tasks to get assignments.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(assignedTasksProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: assigned.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final task = assigned[i];
                final id = task['id'] as String;
                final status = task['status'] as String? ?? '';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                                child: Text(task['title'] as String? ?? 'Task',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium)),
                            StatusBadge(label: status, tone: StatusTone.info),
                          ],
                        ),
                        Text(
                            Formatters.currency((task['budget'] as num?) ?? 0)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton(
                                onPressed: () => context.push('/tasks/$id'),
                                child: const Text('Details')),
                            if (status == 'IN_PROGRESS')
                              FilledButton(
                                onPressed: () =>
                                    _submitProof(context, ref, task),
                                child: const Text('Submit proof'),
                              ),
                            if (status == 'ASSIGNED')
                              FilledButton(
                                onPressed: () async {
                                  await ref
                                      .read(taskRemoteDatasourceProvider)
                                      .updateTaskStatus(id, 'IN_PROGRESS');
                                  ref.invalidate(assignedTasksProvider);
                                },
                                child: const Text('Start'),
                              ),
                          ],
                        ),
                      ],
                    ),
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
