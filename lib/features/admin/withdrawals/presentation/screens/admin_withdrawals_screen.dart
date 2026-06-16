import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminWithdrawalsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(adminRemoteDatasourceProvider).list('/admin/withdrawals');
});

class AdminWithdrawalsScreen extends ConsumerWidget {
  const AdminWithdrawalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final withdrawals = ref.watch(adminWithdrawalsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Withdrawals'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(adminWithdrawalsProvider),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: withdrawals.when(
        loading: () => const LoadingView(message: 'Loading withdrawals...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(adminWithdrawalsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'No withdrawal requests',
              message: 'Helper and requester withdrawals will appear here.',
              icon: Icons.account_balance_wallet_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(adminWithdrawalsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _WithdrawalCard(item: items[i]),
            ),
          );
        },
      ),
    );
  }
}

class _WithdrawalCard extends ConsumerWidget {
  const _WithdrawalCard({required this.item});

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = item['status'] as String? ?? 'PENDING';
    final requestedAt = DateTime.tryParse(item['requestedAt'] as String? ?? '');
    final phone = item['phoneNumber'] as String? ?? 'No phone';
    final receipt = item['mpesaReceiptNumber'] as String?;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    Formatters.currency((item['amount'] as num?) ?? 0),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusBadge(label: status, tone: _tone(status)),
              ],
            ),
            const SizedBox(height: 8),
            Text(phone),
            if (requestedAt != null)
              Text(
                'Requested ${Formatters.date(requestedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (receipt != null && receipt.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Receipt: $receipt'),
              ),
            if (status == 'PENDING') ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(context, ref),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showCompleteDialog(context, ref),
                      icon: const Icon(Icons.check),
                      label: const Text('Complete'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  StatusTone _tone(String status) {
    return switch (status) {
      'COMPLETED' => StatusTone.success,
      'REJECTED' => StatusTone.error,
      'PENDING' => StatusTone.warning,
      _ => StatusTone.info,
    };
  }

  Future<void> _showCompleteDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete withdrawal?'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'M-Pesa receipt (optional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _update(
      ref,
      {
        'status': 'COMPLETED',
        if (controller.text.trim().isNotEmpty)
          'mpesaReceiptNumber': controller.text.trim(),
      },
      'Withdrawal completed',
    );
  }

  Future<void> _showRejectDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: 'Rejected by admin');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject withdrawal?'),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Reason'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _update(
      ref,
      {
        'status': 'REJECTED',
        'rejectionReason': controller.text.trim().isEmpty
            ? 'Rejected by admin'
            : controller.text.trim(),
      },
      'Withdrawal rejected',
    );
  }

  Future<void> _update(
    WidgetRef ref,
    Map<String, dynamic> body,
    String successMessage,
  ) async {
    try {
      await ref
          .read(adminRemoteDatasourceProvider)
          .patch('/admin/withdrawals/${item['id']}', body);
      ref.invalidate(adminWithdrawalsProvider);
      AppToast.success(successMessage);
    } catch (e) {
      AppToast.error(e.toString());
    }
  }
}
