import 'package:flutter/material.dart';
import 'package:errantconnect_mobile/app/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(
      {super.key, required this.label, this.tone = StatusTone.neutral});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusTone.success => (
          AppColors.success.withValues(alpha: 0.12),
          AppColors.success
        ),
      StatusTone.warning => (
          AppColors.warning.withValues(alpha: 0.12),
          AppColors.warning
        ),
      StatusTone.error => (
          AppColors.error.withValues(alpha: 0.12),
          AppColors.error
        ),
      StatusTone.info => (
          AppColors.primaryLight.withValues(alpha: 0.12),
          AppColors.primary
        ),
      StatusTone.neutral => (AppColors.border, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

enum StatusTone { success, warning, error, info, neutral }
