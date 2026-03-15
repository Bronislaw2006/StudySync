//app_theme.dart
import 'package:flutter/material.dart';

enum AppThemeType {
  light,
  dark,
  amoled,
  teacher,
  student,
  admin,
  glass,
}

enum BackgroundStyle {
  solid,
  softGradient,
  gridGlow,
  mesh,
}

enum PaletteStyle {
  studentEnergetic,
  studentFocused,
  teacherCalm,
  teacherWarm,
  adminPrecise,
  adminNeutral,
  corporateBlue,
  modernPurple,
  oceanTeal,
  sunsetOrange,
  forestGreen,
}

/// Container class for theme colors used in UI widgets
class AppThemeColors {
  final Color background;
  final Color surface;
  final Color card;
  final Color primary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.primary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
  });

  factory AppThemeColors.fromTheme(AppTheme theme, AppPalette palette) {
    return AppThemeColors(
      background: theme.background,
      surface: theme.surface,
      card: theme.card,
      primary: palette.primary,
      accent: palette.accent,
      textPrimary: theme.textPrimary,
      textSecondary: theme.textSecondary,
    );
  }
}

class AppPalette {
  final Color primary;
  final Color accent;
  final Color success;
  final Color warning;
  final Color danger;
  final LinearGradient heroGradient;

  const AppPalette({
    required this.primary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.heroGradient,
  });

  static const studentEnergetic = AppPalette(
    primary: Color(0xFF2D6BFF),
    accent: Color(0xFF00D4FF),
    success: Color(0xFF2EC4B6),
    warning: Color(0xFFFF9F1C),
    danger: Color(0xFFFF4D6D),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF2D6BFF),
        Color(0xFF7A4DFF),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const studentFocused = AppPalette(
    primary: Color(0xFF0A84FF),
    accent: Color(0xFF6AE4FF),
    success: Color(0xFF34C759),
    warning: Color(0xFFFFC857),
    danger: Color(0xFFFF5D5D),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF0A84FF),
        Color(0xFF5E60CE),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const teacherCalm = AppPalette(
    primary: Color(0xFF2E7D32),
    accent: Color(0xFF4DB6AC),
    success: Color(0xFF43A047),
    warning: Color(0xFFFFB74D),
    danger: Color(0xFFE57373),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF2E7D32),
        Color(0xFF4DB6AC),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const teacherWarm = AppPalette(
    primary: Color(0xFF1B5E20),
    accent: Color(0xFF8BC34A),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFB300),
    danger: Color(0xFFE53935),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF1B5E20),
        Color(0xFF8BC34A),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const adminPrecise = AppPalette(
    primary: Color(0xFFB71C1C),
    accent: Color(0xFFFF6B6B),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFFF8F00),
    danger: Color(0xFFD32F2F),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFFB71C1C),
        Color(0xFFEF5350),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const adminNeutral = AppPalette(
    primary: Color(0xFF37474F),
    accent: Color(0xFF607D8B),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFFFA726),
    danger: Color(0xFFEF5350),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF37474F),
        Color(0xFF607D8B),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // New Professional Palettes
  static const corporateBlue = AppPalette(
    primary: Color(0xFF1565C0),
    accent: Color(0xFF42A5F5),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFC107),
    danger: Color(0xFFE53935),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF1565C0),
        Color(0xFF1976D2),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const modernPurple = AppPalette(
    primary: Color(0xFF7B1FA2),
    accent: Color(0xFFBA68C8),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFB300),
    danger: Color(0xFFE53935),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF7B1FA2),
        Color(0xFF9C27B0),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const oceanTeal = AppPalette(
    primary: Color(0xFF00796B),
    accent: Color(0xFF4DB6AC),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFB300),
    danger: Color(0xFFE53935),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF00796B),
        Color(0xFF26A69A),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const sunsetOrange = AppPalette(
    primary: Color(0xFFE65100),
    accent: Color(0xFFFFB74D),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFC107),
    danger: Color(0xFFE53935),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFFE65100),
        Color(0xFFFF9800),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const forestGreen = AppPalette(
    primary: Color(0xFF2E7D32),
    accent: Color(0xFF81C784),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFB300),
    danger: Color(0xFFE53935),
    heroGradient: LinearGradient(
      colors: [
        Color(0xFF2E7D32),
        Color(0xFF43A047),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}

class AppTheme {
  final Color background;
  final Color surface;
  final Color card;
  final Color primary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final LinearGradient? backgroundGradient;

  const AppTheme({
    required this.background,
    required this.surface,
    required this.card,
    required this.primary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    this.backgroundGradient,
  });

  static const light = AppTheme(
    background: Color(0xFFF6F8FC),
    surface: Colors.white,
    card: Colors.white,
    primary: Color(0xFF6D5DF6),
    accent: Color(0xFF00C6FF),
    textPrimary: Color(0xFF1A1F2E),
    textSecondary: Color(0xFF5F6B7A),
  );

  static const dark = AppTheme(
    background: Color(0xFF0E1320),
    surface: Color(0xFF1A1F2E),
    card: Color(0xFF1F2638),
    primary: Color(0xFF8F6BFF),
    accent: Color(0xFF00E0FF),
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
  );

  static const amoled = AppTheme(
    background: Colors.black,
    surface: Color(0xFF121212),
    card: Color(0xFF1C1C1C),
    primary: Colors.deepPurple,
    accent: Colors.cyan,
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
  );

  static const teacher = AppTheme(
    background: Color(0xFFF2F9F6),
    surface: Colors.white,
    card: Colors.white,
    primary: Color(0xFF2E7D32),
    accent: Color(0xFF66BB6A),
    textPrimary: Color(0xFF1B5E20),
    textSecondary: Color(0xFF4CAF50),
  );

  static const student = AppTheme(
    background: Color(0xFFF3F6FD),
    surface: Colors.white,
    card: Colors.white,
    primary: Color(0xFF1565C0),
    accent: Color(0xFF42A5F5),
    textPrimary: Color(0xFF0D47A1),
    textSecondary: Color(0xFF1976D2),
  );

  static const admin = AppTheme(
    background: Color(0xFFFDF2F2),
    surface: Colors.white,
    card: Colors.white,
    primary: Color(0xFFC62828),
    accent: Color(0xFFEF5350),
    textPrimary: Color(0xFFB71C1C),
    textSecondary: Color(0xFFD32F2F),
  );

  static const glass = AppTheme(
    background: Color(0xFFE8ECF4),
    surface: Colors.white70,
    card: Colors.white70,
    primary: Color(0xFF6D5DF6),
    accent: Color(0xFF00C6FF),
    textPrimary: Color(0xFF1A1F2E),
    textSecondary: Color(0xFF5F6B7A),
    backgroundGradient: LinearGradient(
      colors: [
        Color(0xFF6D5DF6),
        Color(0xFF00C6FF),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}
