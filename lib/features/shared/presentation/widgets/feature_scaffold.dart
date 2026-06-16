import 'package:errantconnect_mobile/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Reusable screen scaffold for feature pages.
class FeatureScaffold extends StatelessWidget {
  const FeatureScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.child,
    this.floatingActionButton,
    this.isTodo = false,
  });

  final String title;
  final String? subtitle;
  final Widget? child;
  final Widget? floatingActionButton;
  final bool isTodo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (subtitle != null) ...[
              Text(subtitle!, style: AppTextStyles.bodySecondary),
              const SizedBox(height: 16),
            ],
            if (isTodo)
              _PendingFeatureCard(
                title: '$title is being connected',
                message:
                    'The API wiring exists, but the full mobile workflow still needs the final interaction pass.',
              ),
            if (child != null) ...[
              if (isTodo) const SizedBox(height: 16),
              child!,
            ] else if (!isTodo)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Text('No content available yet.',
                    style: theme.textTheme.bodyMedium),
              ),
          ],
        ),
      ),
    );
  }
}

class _PendingFeatureCard extends StatelessWidget {
  const _PendingFeatureCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: theme.colorScheme.secondary.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.construction_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
