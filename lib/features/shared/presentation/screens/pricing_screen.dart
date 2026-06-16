import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/helper/subscriptions/presentation/screens/helper_subscription_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PricingScreen extends ConsumerWidget {
  const PricingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(subscriptionPlansProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pricing')),
      body: plans.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Helper subscription plans', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ...items.map(
              (plan) => Card(
                child: ListTile(
                  title: Text(plan['name'] as String? ?? 'Plan'),
                  subtitle: Text(plan['description'] as String? ?? ''),
                  trailing: Text(Formatters.currency((plan['monthlyPrice'] as num?) ?? 0)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}