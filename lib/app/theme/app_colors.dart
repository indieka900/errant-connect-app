import 'package:flutter/material.dart';

/// Color tokens mirrored from the ErrandConnect web app (emerald / forest
/// "trusted marketplace" palette). HSL values from the site's CSS variables are
/// converted to hex here so the mobile app shares one visual language.
class AppColors {
  // ── Brand (emerald) ──────────────────────────────────────────────────────
  /// `--primary: 152 64% 32%` — the brand emerald used for primary actions.
  static const Color primary = Color(0xFF047857); // emerald-700
  static const Color primaryDark = Color(0xFF065F46); // emerald-800
  static const Color primaryLight = Color(0xFF10B981); // emerald-500
  static const Color accent = Color(0xFF34D399); // emerald-400

  /// Dark gradient used on the website auth brand panel.
  static const Color brandGradientTop = Color(0xFF071510);
  static const Color brandGradientMid = Color(0xFF0D2E18);
  static const Color brandGradientBottom = Color(0xFF0A2418);

  // ── Surfaces ─────────────────────────────────────────────────────────────
  /// `--background: 60 20% 98%` — warm off-white.
  static const Color background = Color(0xFFF9FAF6);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF1F3EE); // `--muted`

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F1A14); // `--foreground`
  static const Color textSecondary = Color(0xFF6B7280); // gray-500
  static const Color textTertiary = Color(0xFF9CA3AF); // gray-400

  // ── Lines & status ───────────────────────────────────────────────────────
  static const Color border = Color(0xFFE3E8E0); // `--border`
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF22C55E);
  static const Color info = Color(0xFF3B82F6);

  // ── Dark mode ────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0C1712);
  static const Color darkSurface = Color(0xFF121F18);
  static const Color darkSurfaceMuted = Color(0xFF1A2A20);
  static const Color darkTextPrimary = Color(0xFFE6EAE3);
  static const Color darkTextSecondary = Color(0xFF8A958C);
  static const Color darkBorder = Color(0xFF24332A);
}
