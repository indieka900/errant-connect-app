import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/payment_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final requesterPaymentsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(paymentRemoteDatasourceProvider).myPayments();
});

class RequesterPaymentsScreen extends ConsumerWidget {
  const RequesterPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(requesterPaymentsProvider);
    return RequesterShell(
      title: 'Payments',
      child: payments.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(requesterPaymentsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
                title: 'No payments',
                message: 'Escrow payments will appear here.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(requesterPaymentsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final payment = items[i];
                final task = payment['task'] as Map<String, dynamic>?;
                return Card(
                  child: ListTile(
                    title: Text(task?['title'] as String? ?? 'Payment'),
                    subtitle: Text(
                        Formatters.currency((payment['amount'] as num?) ?? 0)),
                    trailing: StatusBadge(
                        label: payment['status'] as String? ?? '',
                        tone: StatusTone.info),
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
