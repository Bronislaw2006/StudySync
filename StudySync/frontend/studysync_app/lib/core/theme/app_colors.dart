import 'package:flutter/material.dart';

class AppColors {
  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;

  const AppColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
  });

  // 🌙 DARK THEME COLORS
  static const dark = AppColors(
    background: Color(0xFF0E1320),
    surface: Color(0xFF1A1F2E),
    card: Color(0xFF1A1F2E),
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
  );

  // ☀️ LIGHT THEME COLORS
  static const light = AppColors(
    background: Color(0xFFF5F7FB),
    surface: Colors.white,
    card: Colors.white,
    textPrimary: Color(0xFF1A1F2E),
    textSecondary: Color(0xFF5F6B7A),
  );
}
