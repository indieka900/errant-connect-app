import 'package:errantconnect_mobile/app/theme/app_colors.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final subscriptionPlansProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(sharedRemoteDatasourceProvider).getSubscriptionPlans();
});

final currentSubscriptionProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(sharedRemoteDatasourceProvider).getCurrentSubscription();
});

const _planLabels = {
  'FREE': 'Free',
  'BASIC': 'Basic',
  'PRO': 'Pro',
  'VERIFIED_PRO': 'Verified Pro',
};

const _planBadges = {
  'BASIC': 'Popular',
  'VERIFIED_PRO': 'Elite',
};

String _planLabel(String? name) => _planLabels[name] ?? (name ?? 'Plan');

class HelperSubscriptionScreen extends ConsumerStatefulWidget {
  const HelperSubscriptionScreen({super.key});

  @override
  ConsumerState<HelperSubscriptionScreen> createState() =>
      _HelperSubscriptionScreenState();
}

class _HelperSubscriptionScreenState
    extends ConsumerState<HelperSubscriptionScreen> {
  bool _annual = false;

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(subscriptionPlansProvider);
    final current = ref.watch(currentSubscriptionProvider);
    final currentPlanName = current.asData?.value['plan']?['name'] as String?;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription plans')),
      body: plans.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(subscriptionPlansProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(subscriptionPlansProvider),
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.workspace_premium_outlined,
                      size: 56, color: AppColors.textTertiary),
                  SizedBox(height: 12),
                  Center(child: Text('No plans available yet')),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(subscriptionPlansProvider);
              ref.invalidate(currentSubscriptionProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _CurrentPlanBanner(planName: currentPlanName),
                const SizedBox(height: 20),
                _BillingToggle(
                  annual: _annual,
                  onChanged: (v) => setState(() => _annual = v),
                ),
                const SizedBox(height: 16),
                ...items.map((plan) {
                  final isCurrent =
                      (plan['name'] as String?) == currentPlanName;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _PlanCard(
                      plan: plan,
                      annual: _annual,
                      isCurrent: isCurrent,
                      onChoose: () => _openCheckout(plan),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Text(
                  'Plans renew automatically. You can change or cancel anytime. '
                  'Payments are processed securely via M-Pesa or your wallet.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCheckout(Map<String, dynamic> plan) async {
    final name = plan['name'] as String?;
    final price =
        ((_annual ? plan['annualPrice'] : plan['monthlyPrice']) as num?) ?? 0;
    if (name == 'FREE' || price <= 0) {
      AppToast.info(
          'The ${_planLabel(name)} plan is free — no payment needed.');
      return;
    }

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CheckoutSheet(
        plan: plan,
        annual: _annual,
        defaultPhone: ref.read(authProvider).user?.phone ?? '',
      ),
    );

    if (result == true && mounted) {
      ref.invalidate(subscriptionPlansProvider);
      ref.invalidate(currentSubscriptionProvider);
    }
  }
}

class _CurrentPlanBanner extends StatelessWidget {
  const _CurrentPlanBanner({this.planName});

  final String? planName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium, color: Colors.white, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current plan',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  _planLabel(planName),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillingToggle extends StatelessWidget {
  const _BillingToggle({required this.annual, required this.onChanged});

  final bool annual;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Monthly')),
          ButtonSegment(value: true, label: Text('Annual · save')),
        ],
        selected: {annual},
        showSelectedIcon: false,
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.annual,
    required this.isCurrent,
    required this.onChoose,
  });

  final Map<String, dynamic> plan;
  final bool annual;
  final bool isCurrent;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = plan['name'] as String?;
    final badge = _planBadges[name];
    final price =
        ((annual ? plan['annualPrice'] : plan['monthlyPrice']) as num?) ?? 0;
    final features = (plan['features'] as List?)?.cast<String>() ?? const [];
    final isFree = name == 'FREE' || price <= 0;
    final highlight = badge == 'Popular';

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCurrent
              ? theme.colorScheme.primary
              : highlight
                  ? theme.colorScheme.primary.withValues(alpha: 0.5)
                  : theme.colorScheme.outlineVariant,
          width: isCurrent || highlight ? 1.6 : 1,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(_planLabel(name), style: theme.textTheme.titleLarge),
              const SizedBox(width: 8),
              if (badge != null) _Pill(text: badge, highlight: highlight),
              const Spacer(),
              if (isCurrent) _Pill(text: 'Current', highlight: true),
            ],
          ),
          if (plan['description'] != null) ...[
            const SizedBox(height: 4),
            Text(plan['description'] as String,
                style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                isFree ? 'Free' : Formatters.currency(price),
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (!isFree) ...[
                const SizedBox(width: 4),
                Text('/${annual ? 'yr' : 'mo'}',
                    style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
          if (features.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle,
                          size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(f, style: theme.textTheme.bodyMedium)),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 14),
          AppButton(
            label: isCurrent
                ? 'Current plan'
                : isFree
                    ? 'Included'
                    : 'Choose ${_planLabel(name)}',
            variant: highlight && !isCurrent
                ? AppButtonVariant.primary
                : AppButtonVariant.secondary,
            onPressed: (isCurrent || isFree) ? null : onChoose,
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet that confirms a plan purchase. Supports paying from the wallet
/// (instant) or via M-Pesa STK push (polls the backend until the prompt is
/// completed, failed, or times out).
class _CheckoutSheet extends ConsumerStatefulWidget {
  const _CheckoutSheet({
    required this.plan,
    required this.annual,
    required this.defaultPhone,
  });

  final Map<String, dynamic> plan;
  final bool annual;
  final String defaultPhone;

  @override
  ConsumerState<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<_CheckoutSheet> {
  String _method = 'MPESA';
  late final TextEditingController _phone =
      TextEditingController(text: widget.defaultPhone);
  bool _busy = false;
  String? _status;

  static const _maxPolls = 10;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  num get _price =>
      ((widget.annual
          ? widget.plan['annualPrice']
          : widget.plan['monthlyPrice']) as num?) ??
      0;

  Future<void> _confirm() async {
    if (_method == 'MPESA' && _phone.text.trim().isEmpty) {
      AppToast.error('Enter the M-Pesa phone number');
      return;
    }
    setState(() {
      _busy = true;
      _status = _method == 'MPESA'
          ? 'Sending M-Pesa prompt…'
          : 'Processing wallet payment…';
    });

    final ds = ref.read(sharedRemoteDatasourceProvider);
    try {
      final payment = await ds.subscriptionCheckout(
        planId: widget.plan['id'] as String,
        billingCycle: widget.annual ? 'annual' : 'monthly',
        paymentMethod: _method,
        phoneNumber: _method == 'MPESA' ? _phone.text.trim() : null,
      );

      var status = payment['status'] as String? ?? 'INITIATED';
      final paymentId = payment['id'] as String?;

      if (status == 'INITIATED' && paymentId != null) {
        setState(() => _status = 'Waiting for confirmation on your phone…');
        status = await _pollMpesa(ds, paymentId);
      }

      if (!mounted) return;
      if (status == 'COMPLETED') {
        AppToast.success('Subscription activated 🎉');
        Navigator.of(context).pop(true);
      } else if (status == 'INITIATED') {
        AppToast.info(
            'Still pending. We\'ll activate it once payment confirms.');
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _busy = false;
          _status = null;
        });
        AppToast.error('Payment ${status.toLowerCase()}. Please try again.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = null;
      });
      AppToast.error(e.toString());
    }
  }

  Future<String> _pollMpesa(SharedRemoteDatasource ds, String paymentId) async {
    for (var i = 0; i < _maxPolls; i++) {
      await Future<void>.delayed(const Duration(seconds: 4));
      if (!mounted) return 'INITIATED';
      try {
        final res = await ds.querySubscriptionMpesa(paymentId);
        final status = res['status'] as String? ?? 'INITIATED';
        if (status != 'INITIATED') return status;
      } catch (_) {
        // Keep polling; transient errors shouldn't abort the wait.
      }
    }
    return 'INITIATED';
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
          Text('Confirm ${_planLabel(widget.plan['name'] as String?)}',
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${Formatters.currency(_price)} · billed ${widget.annual ? 'annually' : 'monthly'}',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Text('Payment method', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          _MethodTile(
            label: 'M-Pesa',
            subtitle: 'Pay via STK push to your phone',
            icon: Icons.smartphone,
            value: 'MPESA',
            groupValue: _method,
            onTap: _busy ? null : () => setState(() => _method = 'MPESA'),
          ),
          const SizedBox(height: 8),
          _MethodTile(
            label: 'Wallet',
            subtitle: 'Pay instantly from your ErrandConnect balance',
            icon: Icons.account_balance_wallet_outlined,
            value: 'WALLET',
            groupValue: _method,
            onTap: _busy ? null : () => setState(() => _method = 'WALLET'),
          ),
          if (_method == 'MPESA') ...[
            const SizedBox(height: 16),
            TextField(
              controller: _phone,
              enabled: !_busy,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'M-Pesa phone number',
                hintText: '+254...',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
          ],
          if (_status != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(_status!, style: theme.textTheme.bodySmall)),
              ],
            ),
          ],
          const SizedBox(height: 20),
          AppButton(
            label: 'Pay ${Formatters.currency(_price)}',
            loading: _busy,
            onPressed: _confirm,
          ),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.groupValue,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final String value;
  final String groupValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = value == groupValue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.05)
              : null,
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.titleSmall),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.highlight = false});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: highlight ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
