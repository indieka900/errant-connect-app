import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/wallet_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final walletDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final ds = ref.watch(walletRemoteDatasourceProvider);
  final wallet = await ds.getWallet();
  final transactions = await ds.getTransactions();
  final withdrawals = await ds.getWithdrawals();
  return {'wallet': wallet, 'transactions': transactions, 'withdrawals': withdrawals};
});

String _formatDate(String? raw) {
  if (raw == null) return '';
  final parsed = DateTime.tryParse(raw);
  return parsed == null ? raw : Formatters.dateTime(parsed);
}

class WalletContent extends ConsumerStatefulWidget {
  const WalletContent({super.key});

  @override
  ConsumerState<WalletContent> createState() => _WalletContentState();
}

class _WalletContentState extends ConsumerState<WalletContent> {
  String? _activeTopUpId;

  Future<void> _topUpDialog() async {
    final amountController = TextEditingController();
    final phoneController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Top up wallet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (KES)')),
            TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'M-Pesa phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send prompt')),
        ],
      ),
    );
    if (result != true || !mounted) return;
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) return;
    final ds = ref.read(walletRemoteDatasourceProvider);
    final topUp = await ds.topUp(amount: amount, phoneNumber: phoneController.text.trim());
    setState(() => _activeTopUpId = topUp['id'] as String?);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('M-Pesa prompt sent')));
    }
  }

  Future<void> _withdrawDialog(double balance) async {
    final amountController = TextEditingController();
    final phoneController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Withdraw'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: amountController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Amount (max ${Formatters.currency(balance)})')),
            TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'M-Pesa phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Request')),
        ],
      ),
    );
    if (result != true || !mounted) return;
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) return;
    await ref.read(walletRemoteDatasourceProvider).requestWithdrawal(amount: amount, phoneNumber: phoneController.text.trim());
    ref.invalidate(walletDataProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Withdrawal requested')));
    }
  }

  Future<void> _checkTopUp() async {
    if (_activeTopUpId == null) return;
    final result = await ref.read(walletRemoteDatasourceProvider).queryTopUp(_activeTopUpId!);
    final status = result['status'] as String? ?? '';
    ref.invalidate(walletDataProvider);
    if (!mounted) return;
    if (status == 'COMPLETED') {
      setState(() => _activeTopUpId = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Top-up confirmed')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Top-up status: $status')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(walletDataProvider);
    return data.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(walletDataProvider)),
      data: (payload) {
        final wallet = payload['wallet'] as Map<String, dynamic>;
        final transactions = payload['transactions'] as List<Map<String, dynamic>>;
        final withdrawals = payload['withdrawals'] as List<Map<String, dynamic>>;
        final balance = (wallet['balance'] as num?)?.toDouble() ?? 0;

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(walletDataProvider),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Balance', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(Formatters.currency(balance), style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: FilledButton(onPressed: _topUpDialog, child: const Text('Top up'))),
                        const SizedBox(width: 8),
                        Expanded(child: OutlinedButton(onPressed: balance >= 100 ? () => _withdrawDialog(balance) : null, child: const Text('Withdraw'))),
                      ],
                    ),
                    if (_activeTopUpId != null) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _checkTopUp,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Check M-Pesa status'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Transactions', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (transactions.isEmpty)
                const EmptyState(title: 'No transactions', message: 'Wallet activity will appear here.')
              else
                ...transactions.map(
                  (tx) => Card(
                    child: ListTile(
                      title: Text(tx['description'] as String? ?? tx['type'] as String? ?? 'Transaction'),
                      subtitle: Text(_formatDate(tx['createdAt'] as String?)),
                      trailing: Text(
                        '${tx['type'] == 'CREDIT' ? '+' : '-'}${Formatters.currency((tx['amount'] as num?) ?? 0)}',
                        style: TextStyle(color: tx['type'] == 'CREDIT' ? Colors.green : Colors.red),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text('Withdrawals', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (withdrawals.isEmpty)
                const EmptyState(title: 'No withdrawals', message: 'Withdrawal requests will appear here.')
              else
                ...withdrawals.map(
                  (w) => Card(
                    child: ListTile(
                      title: Text(Formatters.currency((w['amount'] as num?) ?? 0)),
                      subtitle: Text(w['status'] as String? ?? ''),
                      trailing: Text(_formatDate(w['createdAt'] as String?)),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}