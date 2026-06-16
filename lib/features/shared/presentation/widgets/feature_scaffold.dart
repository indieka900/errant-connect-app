import 'package:flutter/material.dart';
import 'package:errantconnect_mobile/app/theme/app_text_styles.dart';

/// Reusable screen scaffold for feature pages with optional TODO marker.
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
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: floatingActionButton,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isTodo)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('TODO: Full mobile workflow — API layer scaffolded.'),
            ),
          if (subtitle != null) ...[
            Text(subtitle!, style: AppTextStyles.bodySecondary),
            const SizedBox(height: 16),
          ],
          if (child != null) child!,
        ],
      ),
    );
  }
}