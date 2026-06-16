import 'package:errantconnect_mobile/app/theme/app_colors.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/utils/status_tone.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/status_badge.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/wallet_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final walletDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final ds = ref.watch(walletRemoteDatasourceProvider);
  final wallet = await ds.getWallet();
  final transactions = await ds.getTransactions();
  final withdrawals = await ds.getWithdrawals();
  return {
    'wallet': wallet,
    'transactions': transactions,
    'withdrawals': withdrawals
  };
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
  bool _polling = false;

  Future<void> _topUp() async {
    final topUpId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AmountSheet(
        title: 'Top up wallet',
        actionLabel: 'Send M-Pesa prompt',
        mode: _AmountMode.topUp,
      ),
    );
    if (topUpId == null || !mounted) return;
    setState(() => _activeTopUpId = topUpId);
    ref.invalidate(walletDataProvider);
  }

  Future<void> _withdraw(double balance) async {
    final ok = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AmountSheet(
        title: 'Withdraw funds',
        actionLabel: 'Request withdrawal',
        mode: _AmountMode.withdraw,
        maxAmount: balance,
      ),
    );
    if (ok == null || !mounted) return;
    ref.invalidate(walletDataProvider);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(walletDataProvider);
    final theme = Theme.of(context);

    return data.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(walletDataProvider)),
      data: (payload) {
        final wallet = payload['wallet'] as Map<String, dynamic>;
        final transactions =
            payload['transactions'] as List<Map<String, dynamic>>;
        final withdrawals =
            payload['withdrawals'] as List<Map<String, dynamic>>;
        final balance = (wallet['balance'] as num?)?.toDouble() ?? 0;

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(walletDataProvider),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _BalanceCard(
                balance: balance,
                onTopUp: _topUp,
                onWithdraw: balance >= 100 ? () => _withdraw(balance) : null,
              ),
              if (_activeTopUpId != null) ...[
                const SizedBox(height: 12),
                _PendingTopUpBanner(
                  polling: _polling,
                  onCheck: _checkTopUp,
                ),
              ],
              const SizedBox(height: 24),
              _SectionHeader(
                  icon: Icons.receipt_long_outlined, title: 'Transactions'),
              const SizedBox(height: 8),
              if (transactions.isEmpty)
                const EmptyState(
                    title: 'No transactions',
                    message: 'Wallet activity will appear here.')
              else
                ...transactions.map((tx) => _TransactionTile(tx: tx)),
              const SizedBox(height: 24),
              _SectionHeader(
                  icon: Icons.account_balance_outlined, title: 'Withdrawals'),
              const SizedBox(height: 8),
              if (withdrawals.isEmpty)
                const EmptyState(
                    title: 'No withdrawals',
                    message: 'Withdrawal requests will appear here.')
              else
                ...withdrawals.map((w) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: theme.colorScheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      Formatters.currency(
                                          (w['amount'] as num?) ?? 0),
                                      style: theme.textTheme.titleMedium),
                                  Text(_formatDate(w['createdAt'] as String?),
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            StatusBadge(
                              label: humanizeStatus(w['status'] as String?),
                              tone: toneForStatus(w['status'] as String?),
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }

  Future<void> _checkTopUp() async {
    if (_activeTopUpId == null) return;
    setState(() => _polling = true);
    try {
      final result = await ref
          .read(walletRemoteDatasourceProvider)
          .queryTopUp(_activeTopUpId!);
      final status = result['status'] as String? ?? '';
      ref.invalidate(walletDataProvider);
      if (!mounted) return;
      if (status == 'COMPLETED') {
        setState(() => _activeTopUpId = null);
        AppToast.success('Top-up confirmed');
      } else if (status == 'FAILED') {
        setState(() => _activeTopUpId = null);
        AppToast.error('Top-up failed. Please try again.');
      } else {
        AppToast.info('Top-up still pending…');
      }
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _polling = false);
    }
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard(
      {required this.balance, required this.onTopUp, this.onWithdraw});

  final double balance;
  final VoidCallback onTopUp;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet,
                  color: Colors.white.withValues(alpha: 0.9), size: 20),
              const SizedBox(width: 8),
              Text('Available balance',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            Formatters.currency(balance),
            style: const TextStyle(
                color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onTopUp,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Top up'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onWithdraw,
                  icon: const Icon(Icons.arrow_outward, size: 18),
                  label: const Text('Withdraw'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.4),
                    side:
                        BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ),
            ],
          ),
          if (onWithdraw == null) ...[
            const SizedBox(height: 8),
            Text('Minimum KES 100 required to withdraw',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
          ],
        ],
      ),
    );
  }
}

class _PendingTopUpBanner extends StatelessWidget {
  const _PendingTopUpBanner({required this.polling, required this.onCheck});

  final bool polling;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_top, color: AppColors.warning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text('A top-up is awaiting M-Pesa confirmation.',
                style: TextStyle(color: scheme.onSurface, fontSize: 13)),
          ),
          TextButton(
            onPressed: polling ? null : onCheck,
            child: polling
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Check'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});

  final Map<String, dynamic> tx;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCredit = tx['type'] == 'CREDIT';
    final color = isCredit ? AppColors.success : AppColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(isCredit ? Icons.south_west : Icons.north_east,
                  color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx['description'] as String? ??
                        humanizeStatus(tx['type'] as String?),
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(_formatDate(tx['createdAt'] as String?),
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Text(
              '${isCredit ? '+' : '-'}${Formatters.currency((tx['amount'] as num?) ?? 0)}',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AmountMode { topUp, withdraw }

/// Styled bottom sheet for entering an amount + phone, used by both top-up and
/// withdrawal. Performs the request itself and pops `true` on success.
class _AmountSheet extends ConsumerStatefulWidget {
  const _AmountSheet({
    required this.title,
    required this.actionLabel,
    required this.mode,
    this.maxAmount,
  });

  final String title;
  final String actionLabel;
  final _AmountMode mode;
  final double? maxAmount;

  @override
  ConsumerState<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends ConsumerState<_AmountSheet> {
  final _amount = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      AppToast.error('Enter a valid amount');
      return;
    }
    if (widget.mode == _AmountMode.withdraw &&
        widget.maxAmount != null &&
        amount > widget.maxAmount!) {
      AppToast.error('Amount exceeds your balance');
      return;
    }
    if (_phone.text.trim().isEmpty) {
      AppToast.error('Enter the M-Pesa phone number');
      return;
    }
    setState(() => _busy = true);
    try {
      final ds = ref.read(walletRemoteDatasourceProvider);
      if (widget.mode == _AmountMode.topUp) {
        final topUp =
            await ds.topUp(amount: amount, phoneNumber: _phone.text.trim());
        if (!mounted) return;
        AppToast.success('M-Pesa prompt sent. Approve it on your phone.');
        Navigator.of(context).pop((topUp['id'] as String?) ?? 'pending');
      } else {
        await ds.requestWithdrawal(
            amount: amount, phoneNumber: _phone.text.trim());
        if (!mounted) return;
        AppToast.success('Withdrawal requested');
        Navigator.of(context).pop('ok');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AppToast.error(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(widget.title, style: theme.textTheme.titleLarge),
          if (widget.mode == _AmountMode.withdraw &&
              widget.maxAmount != null) ...[
            const SizedBox(height: 4),
            Text('Available: ${Formatters.currency(widget.maxAmount!)}',
                style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 18),
          AppTextField(
            controller: _amount,
            label: 'Amount (KES)',
            prefixIcon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            enabled: !_busy,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phone,
            label: 'M-Pesa phone number',
            hint: '+254...',
            prefixIcon: Icons.smartphone,
            keyboardType: TextInputType.phone,
            enabled: !_busy,
          ),
          const SizedBox(height: 20),
          AppButton(
              label: widget.actionLabel, loading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}
