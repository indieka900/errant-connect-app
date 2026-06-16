import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _items = [
    (
      icon: Icons.rocket_launch_outlined,
      title: 'Getting started',
      body: 'Complete phone verification before posting or applying to tasks.',
    ),
    (
      icon: Icons.payments_outlined,
      title: 'Payments',
      body:
          'Fund task escrow with M-Pesa. Wallet top-ups and withdrawals are available from your dashboard.',
    ),
    (
      icon: Icons.verified_user_outlined,
      title: 'Verification',
      body:
          'ID verification unlocks high-value tasks and broader helper coverage. Submit documents from Settings.',
    ),
    (
      icon: Icons.report_problem_outlined,
      title: 'Disputes',
      body:
          'Open a dispute from the task detail screen and upload evidence while the case is reviewed.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          itemCount: _items.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Text(
                'Quick answers for common ErrandConnect workflows.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              );
            }
            final item = _items[index - 1];
            return AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.icon, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          item.body,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
