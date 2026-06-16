import 'dart:io';

import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/utils/status_tone.dart';
import 'package:errantconnect_mobile/core/utils/upload_helper.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/requester/payments/presentation/screens/requester_payments_screen.dart';
import 'package:errantconnect_mobile/features/requester/tasks/data/datasources/task_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/application_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/payment_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/wallet_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

final taskDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  return ref.watch(taskRemoteDatasourceProvider).getTask(id);
});

final taskApplicationsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, taskId) async {
  return ref.watch(applicationRemoteDatasourceProvider).forTask(taskId);
});

final taskHelperMatchesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, taskId) async {
  return ref.watch(taskRemoteDatasourceProvider).getHelperMatches(taskId);
});

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  bool _busy = false;

  void _refresh() {
    ref.invalidate(taskDetailProvider(widget.taskId));
    ref.invalidate(taskApplicationsProvider(widget.taskId));
    ref.invalidate(taskHelperMatchesProvider(widget.taskId));
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      _refresh();
      if (mounted) AppToast.success(success);
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setStatus(String status, String success) => _run(
      () => ref
          .read(taskRemoteDatasourceProvider)
          .updateTaskStatus(widget.taskId, status),
      success);

  Future<void> _submitProof(Map<String, dynamic> task) async {
    final files = await ImagePicker().pickMultiImage();
    if (files.isEmpty) return;
    final proofTypes =
        (task['requiredProofTypes'] as List?)?.cast<String>() ?? ['PHOTO'];
    await _run(() async {
      for (final file in files) {
        final url = await uploadPrivateFile(ref, File(file.path));
        await ref
            .read(taskRemoteDatasourceProvider)
            .submitProof(widget.taskId, {
          'proofType': proofTypes.first,
          'fileUrl': url,
        });
      }
    }, 'Proof submitted');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final task = ref.watch(taskDetailProvider(widget.taskId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Report task',
            onPressed: _openReportSheet,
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

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _HeaderCard(data: data, status: status),
                const SizedBox(height: 16),
                _DescriptionCard(data: data),
                const SizedBox(height: 16),
                ..._actionSection(data, status,
                    isOwner: isOwner, isHelper: isHelper, user: user),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _actionSection(
    Map<String, dynamic> data,
    String status, {
    required bool isOwner,
    required bool isHelper,
    required dynamic user,
  }) {
    final widgets = <Widget>[];

    // Owner — review applications.
    if (isOwner && (status == 'OPEN' || status == 'PENDING')) {
      widgets.add(_ApplicationsCard(
          taskId: widget.taskId,
          task: data,
          busy: _busy,
          onChanged: _refresh,
          onBusy: (b) => setState(() => _busy = b)));
    }

    // Helper — apply.
    if (!isOwner && !isHelper && status == 'OPEN' && user?.canHelp == true) {
      widgets.add(_ApplyCard(
          taskId: widget.taskId,
          task: data,
          busy: _busy,
          onApplied: _refresh,
          onBusy: (b) => setState(() => _busy = b)));
    }

    // Owner — fund escrow.
    if (isOwner && status == 'PENDING') {
      widgets.add(_FundEscrowCard(
          taskId: widget.taskId,
          busy: _busy,
          onFunded: _refresh,
          onBusy: (b) => setState(() => _busy = b)));
    }

    // Helper — progress.
    if (isHelper && status == 'ASSIGNED') {
      widgets.add(_ActionCard(
        icon: Icons.play_arrow_rounded,
        title: 'Ready to begin?',
        subtitle:
            'Mark this task as in progress so the requester knows you\'ve started.',
        button: AppButton(
            label: 'Start task',
            loading: _busy,
            onPressed: () => _setStatus('IN_PROGRESS', 'Task started')),
      ));
    }
    if (isHelper && status == 'IN_PROGRESS') {
      widgets.add(_ActionCard(
        icon: Icons.upload_file_outlined,
        title: 'Submit your proof',
        subtitle: 'Upload the required photos/receipts to complete the task.',
        button: AppButton(
            label: 'Submit proof',
            loading: _busy,
            onPressed: () => _submitProof(data)),
      ));
    }

    // Owner — approve.
    if (isOwner && status == 'SUBMITTED') {
      widgets.add(_ActionCard(
        icon: Icons.verified_outlined,
        title: 'Proof submitted',
        subtitle:
            'Review the submitted proof and release payment to the helper.',
        button: AppButton(
            label: 'Approve & release payment',
            loading: _busy,
            onPressed: () => _setStatus('COMPLETED', 'Payment released')),
      ));
    }

    // Proofs summary.
    final proofs = (data['proofs'] as List?) ?? const [];
    if (proofs.isNotEmpty) {
      widgets.add(_InfoRowCard(
        icon: Icons.fact_check_outlined,
        label: 'Proofs submitted',
        value: '${proofs.length}',
      ));
    }

    // Dispute.
    if ((isOwner || isHelper) &&
        ['SUBMITTED', 'IN_PROGRESS', 'ASSIGNED', 'DISPUTED'].contains(status)) {
      widgets.add(Padding(
        padding: const EdgeInsets.only(top: 4),
        child: AppButton(
          label: 'Open a dispute',
          variant: AppButtonVariant.secondary,
          icon: Icons.gavel_outlined,
          onPressed: () => context.push('/tasks/${widget.taskId}/dispute'),
        ),
      ));
    }

    return widgets.expand((w) => [w, const SizedBox(height: 12)]).toList()
      ..removeLast();
  }

  Future<void> _openReportSheet() async {
    final reason = TextEditingController();
    final description = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Report this task', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            AppTextField(
                controller: reason,
                label: 'Reason',
                prefixIcon: Icons.label_outline),
            const SizedBox(height: 12),
            AppTextField(
                controller: description,
                label: 'Details',
                prefixIcon: Icons.notes_outlined,
                maxLines: 3),
            const SizedBox(height: 20),
            AppButton(
              label: 'Submit report',
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await ref.read(sharedRemoteDatasourceProvider).createReport({
                    'targetType': 'TASK',
                    'targetId': widget.taskId,
                    'reason': reason.text.trim(),
                    'description': description.text.trim(),
                  });
                  if (mounted) AppToast.success('Report submitted');
                } catch (e) {
                  if (mounted) AppToast.error(e.toString());
                }
              },
            ),
          ],
        ),
      ),
    );
    reason.dispose();
    description.dispose();
  }
}

// ── Header ───────────────────────────────────────────────────────────────────
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.data, required this.status});

  final Map<String, dynamic> data;
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category =
        (data['category'] as Map<String, dynamic>?)?['name'] as String?;
    final location = data['location'] as Map<String, dynamic>?;
    final locationLabel = location == null
        ? null
        : [location['town'], location['county']]
            .where((e) => e != null)
            .join(', ');
    final deadlineRaw = data['deadline'] as String?;
    final deadline =
        deadlineRaw == null ? null : DateTime.tryParse(deadlineRaw);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(data['title'] as String? ?? 'Task',
                    style: theme.textTheme.titleLarge),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                  label: humanizeStatus(status), tone: toneForStatus(status)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            Formatters.currency((data['budget'] as num?) ?? 0),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (category != null)
                _Chip(icon: Icons.category_outlined, label: category),
              if (locationLabel != null && locationLabel.isNotEmpty)
                _Chip(icon: Icons.location_on_outlined, label: locationLabel),
              if (deadline != null)
                _Chip(
                    icon: Icons.event_outlined,
                    label: 'Due ${Formatters.date(deadline)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = data['description'] as String? ?? '';
    final proofTypes =
        (data['requiredProofTypes'] as List?)?.cast<String>() ?? const [];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Description', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            description.isEmpty ? 'No description provided.' : description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          if (proofTypes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Required proof', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: proofTypes
                  .map((p) => _Chip(
                      icon: Icons.verified_outlined, label: humanizeStatus(p)))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Generic action card ──────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.button,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: theme.textTheme.bodySmall),
          const SizedBox(height: 14),
          button,
        ],
      ),
    );
  }
}

class _InfoRowCard extends StatelessWidget {
  const _InfoRowCard(
      {required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

// ── Apply (helper) ───────────────────────────────────────────────────────────
class _ApplyCard extends ConsumerStatefulWidget {
  const _ApplyCard(
      {required this.taskId,
      required this.task,
      required this.busy,
      required this.onApplied,
      required this.onBusy});

  final String taskId;
  final Map<String, dynamic> task;
  final bool busy;
  final VoidCallback onApplied;
  final ValueChanged<bool> onBusy;

  @override
  ConsumerState<_ApplyCard> createState() => _ApplyCardState();
}

class _ApplyCardState extends ConsumerState<_ApplyCard> {
  final _price = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    widget.onBusy(true);
    try {
      await ref.read(applicationRemoteDatasourceProvider).apply(
            widget.taskId,
            proposedPrice: double.tryParse(_price.text.trim()),
            message: _message.text.trim().isEmpty ? null : _message.text.trim(),
          );
      if (mounted) AppToast.success('Application submitted');
      widget.onApplied();
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      widget.onBusy(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Apply for this task', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Set your price and add a short pitch to stand out.',
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 14),
          AppTextField(
            controller: _price,
            label: 'Proposed price (KES)',
            prefixIcon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            enabled: !widget.busy,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _message,
            label: 'Message (optional)',
            prefixIcon: Icons.chat_outlined,
            maxLines: 3,
            enabled: !widget.busy,
          ),
          const SizedBox(height: 16),
          AppButton(
              label: 'Submit application',
              loading: widget.busy,
              onPressed: _apply),
        ],
      ),
    );
  }
}

// ── Fund escrow (owner) ──────────────────────────────────────────────────────
class _FundEscrowCard extends ConsumerStatefulWidget {
  const _FundEscrowCard(
      {required this.taskId,
      required this.busy,
      required this.onFunded,
      required this.onBusy});

  final String taskId;
  final bool busy;
  final VoidCallback onFunded;
  final ValueChanged<bool> onBusy;

  @override
  ConsumerState<_FundEscrowCard> createState() => _FundEscrowCardState();
}

class _FundEscrowCardState extends ConsumerState<_FundEscrowCard> {
  final _phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    _phone.text = ref.read(authProvider).user?.phone ?? '';
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _fund() async {
    if (_phone.text.trim().isEmpty) {
      AppToast.error('Enter the M-Pesa phone number');
      return;
    }
    widget.onBusy(true);
    try {
      await ref.read(paymentRemoteDatasourceProvider).initiateEscrow(
            taskId: widget.taskId,
            phoneNumber: _phone.text.trim(),
          );
      if (mounted) AppToast.success('M-Pesa prompt sent');
      ref.invalidate(requesterPaymentsProvider);
      ref.invalidate(walletDataProvider);
      widget.onFunded();
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      widget.onBusy(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                  child:
                      Text('Fund escrow', style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 6),
          Text('Secure the budget in escrow so your assigned helper can start.',
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phone,
            label: 'M-Pesa phone number',
            hint: '+254...',
            prefixIcon: Icons.smartphone,
            keyboardType: TextInputType.phone,
            enabled: !widget.busy,
          ),
          const SizedBox(height: 16),
          AppButton(
              label: 'Fund escrow', loading: widget.busy, onPressed: _fund),
        ],
      ),
    );
  }
}

// ── Applications (owner) ─────────────────────────────────────────────────────
class _ApplicationsCard extends ConsumerWidget {
  const _ApplicationsCard(
      {required this.taskId,
      required this.task,
      required this.busy,
      required this.onChanged,
      required this.onBusy});

  final String taskId;
  final Map<String, dynamic> task;
  final bool busy;
  final VoidCallback onChanged;
  final ValueChanged<bool> onBusy;

  Future<void> _decide(WidgetRef ref, String appId, bool accept) async {
    onBusy(true);
    try {
      final ds = ref.read(applicationRemoteDatasourceProvider);
      if (accept) {
        await ds.accept(appId);
      } else {
        await ds.reject(appId);
      }
      AppToast.success(
          accept ? 'Application accepted' : 'Application rejected');
      onChanged();
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      onBusy(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final applications = ref.watch(taskApplicationsProvider(taskId));
    final matches = ref.watch(taskHelperMatchesProvider(taskId));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Applications', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          applications.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text(e.toString(),
                style: TextStyle(color: theme.colorScheme.error)),
            data: (apps) {
              if (apps.isEmpty) {
                return Text('No applications yet.',
                    style: theme.textTheme.bodySmall);
              }
              return Column(
                children: apps.map((app) {
                  final helperId = app['helperUserId'] as String?;
                  final appStatus = app['status'] as String? ?? 'PENDING';
                  final matchPct = matches.maybeWhen(
                    data: (m) => m.firstWhere(
                      (x) => x['helperUserId'] == helperId,
                      orElse: () => const {},
                    )['matchPercentage'],
                    orElse: () => null,
                  );
                  final price = (app['proposedPrice'] as num?) ??
                      (task['budget'] as num?) ??
                      0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              theme.colorScheme.primary.withValues(alpha: 0.15),
                          foregroundColor: theme.colorScheme.primary,
                          child: Text(
                              (helperId ?? '?').substring(0, 1).toUpperCase()),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(Formatters.currency(price),
                                  style: theme.textTheme.titleSmall),
                              Text(
                                '${humanizeStatus(appStatus)}${matchPct != null ? ' · $matchPct% match' : ''}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (appStatus == 'PENDING')
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: busy
                                    ? null
                                    : () => _decide(
                                        ref, app['id'] as String, false),
                                icon: const Icon(Icons.close),
                                color: theme.colorScheme.error,
                                tooltip: 'Reject',
                              ),
                              IconButton.filled(
                                onPressed: busy
                                    ? null
                                    : () =>
                                        _decide(ref, app['id'] as String, true),
                                icon: const Icon(Icons.check),
                                tooltip: 'Accept',
                              ),
                            ],
                          )
                        else
                          StatusBadge(
                              label: humanizeStatus(appStatus),
                              tone: toneForStatus(appStatus)),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
