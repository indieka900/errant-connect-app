import 'dart:io';

import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/utils/upload_helper.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/requester/tasks/data/datasources/task_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/application_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/payment_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

final taskDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  return ref.watch(taskRemoteDatasourceProvider).getTask(id);
});

final taskApplicationsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, taskId) async {
  return ref.watch(applicationRemoteDatasourceProvider).forTask(taskId);
});

final taskHelperMatchesProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, taskId) async {
  return ref.watch(taskRemoteDatasourceProvider).getHelperMatches(taskId);
});

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _applyMessage = TextEditingController();
  final _applyPrice = TextEditingController();
  final _mpesaPhone = TextEditingController();
  final _reportReason = TextEditingController();
  final _reportDescription = TextEditingController();

  @override
  void dispose() {
    _applyMessage.dispose();
    _applyPrice.dispose();
    _mpesaPhone.dispose();
    _reportReason.dispose();
    _reportDescription.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(taskDetailProvider(widget.taskId));
    ref.invalidate(taskApplicationsProvider(widget.taskId));
    ref.invalidate(taskHelperMatchesProvider(widget.taskId));
  }

  Future<void> _apply(Map<String, dynamic> task) async {
    final price = double.tryParse(_applyPrice.text.trim());
    await ref.read(applicationRemoteDatasourceProvider).apply(
      widget.taskId,
      proposedPrice: price,
      message: _applyMessage.text.trim().isEmpty ? null : _applyMessage.text.trim(),
    );
    _refresh();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application submitted')));
  }

  Future<void> _fundEscrow() async {
    await ref.read(paymentRemoteDatasourceProvider).initiateEscrow(
      taskId: widget.taskId,
      phoneNumber: _mpesaPhone.text.trim(),
    );
    _refresh();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('M-Pesa prompt sent')));
  }

  Future<void> _submitProof(Map<String, dynamic> task) async {
    final files = await ImagePicker().pickMultiImage();
    if (files.isEmpty) return;
    final proofTypes = (task['requiredProofTypes'] as List?)?.cast<String>() ?? ['PHOTO'];
    for (final file in files) {
      final url = await uploadPrivateFile(ref, File(file.path));
      await ref.read(taskRemoteDatasourceProvider).submitProof(widget.taskId, {
        'proofType': proofTypes.first,
        'fileUrl': url,
      });
    }
    _refresh();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Proof submitted')));
  }

  Future<void> _reportTask() async {
    await ref.read(sharedRemoteDatasourceProvider).createReport({
      'targetType': 'TASK',
      'targetId': widget.taskId,
      'reason': _reportReason.text.trim(),
      'description': _reportDescription.text.trim(),
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report submitted')));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final task = ref.watch(taskDetailProvider(widget.taskId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Report task'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _reportReason, decoration: const InputDecoration(labelText: 'Reason')),
                    TextField(controller: _reportDescription, maxLines: 3, decoration: const InputDecoration(labelText: 'Details')),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  FilledButton(onPressed: () { Navigator.pop(ctx); _reportTask(); }, child: const Text('Submit')),
                ],
              ),
            ),
          ),
        ],
      ),
      body: task.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: _refresh),
        data: (data) {
          final isOwner = user?.id == data['createdById'];
          final isHelper = user?.id == data['assignedHelperId'];
          final status = data['status'] as String? ?? 'OPEN';
          final applications = ref.watch(taskApplicationsProvider(widget.taskId));
          final matches = isOwner ? ref.watch(taskHelperMatchesProvider(widget.taskId)) : const AsyncValue.data(<Map<String, dynamic>>[]);

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(child: Text(data['title'] as String? ?? 'Task', style: Theme.of(context).textTheme.headlineSmall)),
                    StatusBadge(label: status, tone: StatusTone.info),
                  ],
                ),
                const SizedBox(height: 8),
                Text(Formatters.currency((data['budget'] as num?) ?? 0), style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Text(data['description'] as String? ?? ''),
                const SizedBox(height: 16),
                if (isOwner && (status == 'OPEN' || status == 'PENDING')) ...[
                  Text('Applications', style: Theme.of(context).textTheme.titleMedium),
                  applications.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text(e.toString()),
                    data: (apps) => Column(
                      children: apps.map((app) {
                        final helperId = app['helperUserId'] as String?;
                        final matchPct = matches.maybeWhen(
                          data: (m) => m.firstWhere((x) => x['helperUserId'] == helperId, orElse: () => {})['matchPercentage'],
                          orElse: () => null,
                        );
                        return Card(
                          child: ListTile(
                            title: Text('Helper ${helperId?.substring(0, 6) ?? ''}'),
                            subtitle: Text('${app['status']} · ${Formatters.currency((app['proposedPrice'] as num?) ?? data['budget'] as num? ?? 0)}${matchPct != null ? ' · Match $matchPct%' : ''}'),
                            trailing: app['status'] == 'PENDING'
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.check, color: Colors.green),
                                        onPressed: () async {
                                          await ref.read(applicationRemoteDatasourceProvider).accept(app['id'] as String);
                                          _refresh();
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close, color: Colors.red),
                                        onPressed: () async {
                                          await ref.read(applicationRemoteDatasourceProvider).reject(app['id'] as String);
                                          _refresh();
                                        },
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                if (!isOwner && !isHelper && status == 'OPEN' && user?.canHelp == true) ...[
                  TextField(controller: _applyPrice, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Proposed price')),
                  TextField(controller: _applyMessage, decoration: const InputDecoration(labelText: 'Message')),
                  FilledButton(onPressed: () => _apply(data), child: const Text('Apply')),
                ],
                if (isOwner && status == 'PENDING') ...[
                  TextField(controller: _mpesaPhone, decoration: const InputDecoration(labelText: 'M-Pesa phone')),
                  FilledButton(onPressed: _fundEscrow, child: const Text('Fund escrow')),
                ],
                if (isHelper && status == 'ASSIGNED')
                  FilledButton(
                    onPressed: () => ref.read(taskRemoteDatasourceProvider).updateTaskStatus(widget.taskId, 'IN_PROGRESS').then((_) => _refresh()),
                    child: const Text('Start task'),
                  ),
                if (isHelper && status == 'IN_PROGRESS')
                  FilledButton(onPressed: () => _submitProof(data), child: const Text('Submit proof')),
                if (isOwner && status == 'SUBMITTED')
                  FilledButton(
                    onPressed: () => ref.read(taskRemoteDatasourceProvider).updateTaskStatus(widget.taskId, 'COMPLETED').then((_) => _refresh()),
                    child: const Text('Approve & release payment'),
                  ),
                if ((isOwner || isHelper) && ['SUBMITTED', 'IN_PROGRESS', 'ASSIGNED', 'DISPUTED'].contains(status))
                  OutlinedButton(onPressed: () => context.push('/tasks/${widget.taskId}/dispute'), child: const Text('Open dispute')),
                const SizedBox(height: 12),
                Text('Proofs: ${(data['proofs'] as List?)?.length ?? 0}'),
              ],
            ),
          );
        },
      ),
    );
  }
}