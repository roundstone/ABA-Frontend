import 'package:flutter/material.dart';

/// Naijahands Brand Color Palette (Brand Identity Guide P.05, P.08, P.11).
class AppColors {
  // Brand Colors — Anchor (Green), Highlight (Yellow), Accent (Orange)
  static const Color primary = Color(0xFF018F0A); // Anchor Naija Green
  static const Color primaryDark = Color(0xFF016B07); // Deep Brand Green
  static const Color secondary = Color(0xFFF5DF00); // Highlight Yellow
  static const Color accentOrange = Color(0xFFF95A00); // Energy Orange

  // Background & Surface — Breathe (Neutral)
  static const Color background = Color(0xFFFAF9F5); // Warm Neutral Off-White
  static const Color surface = Color(0xFFFFFFFF); // Crisp White
  static const Color surface2 = Color(0xFFF1F3F2); // Soft Neutral Surface

  // Text & Content
  static const Color onPrimary = Colors.white;
  static const Color onBackground = Color(0xFF1E1E1E); // Brand Charcoal Ink
  static const Color onSurface = Color(0xFF1E1E1E); // Brand Charcoal Ink
  static const Color grey = Color(0xFF5B6472); // Muted Text
  static const Color textSecondary = Color(0xFF5B6472);
  static const Color textSubtle = Color(0xFF8A93A0);
  static const Color border = Color(0xFFE3E6EB);
  static const Color formBg = Color(0xFFF1F3F2);

  // Status Colors
  static const Color error = Color(0xFFB42318);
  static const Color success = Color(0xFF018F0A);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF175CD3);
  static const Color outline = Color(0xFFE3E6EB);

  // Dark Theme Colors (Brand Identity Guide P.01–02)
  static const Color darkBackground = Color(0xFF0A140B); // Deep Forest Black
  static const Color darkSurface = Color(0xFF141F15);
  static const Color darkBorder = Color(0xFF243326);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB4C0B5);
  static const Color darkFormBg = Color(0xFF1C291D);
  static const Color darkError = Color(0xFFCF6679);
  static const Color darkSuccess = Color(0xFF22C55E);
  static const Color darkWarning = Color(0xFFF5DF00);
}
