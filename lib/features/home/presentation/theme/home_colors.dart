import 'package:flutter/material.dart';

/// All colors used exclusively in the Home Screen.
/// Centralised here so swapping the palette requires only one file change.
abstract class HomeColors {
  // ── Brand / Primary ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF5B6BE8);       // Blue
  static const Color primaryLight = Color(0xFFEEF0FD);  // Pale blue

  // ── Backgrounds ────────────────────────────────────────────────────────────
  static const Color scaffold = Color(0xFFF4F6FB);
  static const Color cardBackground = Colors.white;
  static const Color avatarBackground = Color(0xFFE8EAF6);

  // ── Text ───────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1D2E);
  static const Color textSecondary = Color(0xFF9FA5C0);

  // ── Accents ────────────────────────────────────────────────────────────────
  static const Color starYellow = Color(0xFFFFC107);
  static const Color badgeOrange = Color(0xFFFF8C00);
  static const Color progressBarBackground = Color(0xFFE5E8F0);

  // ── Daily Challenge gradient ────────────────────────────────────────────────
  static const Color challengeGradientStart = Color(0xFF6A82FB);
  static const Color challengeGradientEnd = Color(0xFF8FA8F8);

  // ── Bottom Nav ──────────────────────────────────────────────────────────────
  static const Color navIconInactive = Color(0xFFB0B7C3);
  static const Color navIconActive = primary;

  // ── Icon button border ──────────────────────────────────────────────────────
  static const Color iconBorder = Color(0xFFE5E8F0);
}
