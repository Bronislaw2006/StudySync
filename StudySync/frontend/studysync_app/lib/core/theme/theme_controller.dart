//theme_controller.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

class ThemeController extends ChangeNotifier {
  static const _themeKey = 'app_theme_type';
  static const _backgroundKey = 'app_background_style';
  static const _paletteKey = 'app_palette_style';

  AppThemeType _currentTheme = AppThemeType.glass;
  BackgroundStyle _backgroundStyle = BackgroundStyle.mesh;
  PaletteStyle _paletteStyle = PaletteStyle.modernPurple;
  bool _initialized = false;

  bool get isInitialized => _initialized;
  AppThemeType get currentThemeType => _currentTheme;
  AppTheme get theme => _mapTheme(_currentTheme);
  BackgroundStyle get backgroundStyle => _backgroundStyle;
  PaletteStyle get paletteStyle => _paletteStyle;
  AppPalette get palette => _mapPalette(_paletteStyle);
  
  // Colors getter for dashboard and other widgets
  AppThemeColors get colors => AppThemeColors.fromTheme(theme, palette);

  // Dark mode check
  bool get isDark => _currentTheme == AppThemeType.dark || 
                     _currentTheme == AppThemeType.amoled ||
                     _currentTheme == AppThemeType.glass;

  ThemeMode get themeMode =>
      _currentTheme == AppThemeType.light ||
              _currentTheme == AppThemeType.teacher ||
              _currentTheme == AppThemeType.student ||
              _currentTheme == AppThemeType.admin
          ? ThemeMode.light
          : ThemeMode.dark;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themeKey);
    final savedBackground = prefs.getString(_backgroundKey);
    final savedPalette = prefs.getString(_paletteKey);

    if (saved != null) {
      _currentTheme = AppThemeType.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeType.dark,
      );
    }
    if (savedBackground != null) {
      _backgroundStyle = BackgroundStyle.values.firstWhere(
        (e) => e.name == savedBackground,
        orElse: () => BackgroundStyle.softGradient,
      );
    }
    if (savedPalette != null) {
      _paletteStyle = PaletteStyle.values.firstWhere(
        (e) => e.name == savedPalette,
        orElse: () => PaletteStyle.studentEnergetic,
      );
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> setTheme(AppThemeType type) async {
    _currentTheme = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, type.name);
    notifyListeners();
  }

  Future<void> setBackgroundStyle(BackgroundStyle style) async {
    _backgroundStyle = style;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backgroundKey, style.name);
    notifyListeners();
  }

  Future<void> setPaletteStyle(PaletteStyle style) async {
    _paletteStyle = style;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paletteKey, style.name);
    notifyListeners();
  }

  /// Toggle between light and dark theme
  Future<void> toggleTheme() async {
    if (isDark) {
      await setTheme(AppThemeType.light);
    } else {
      await setTheme(AppThemeType.dark);
    }
  }

  AppTheme _mapTheme(AppThemeType type) {
    switch (type) {
      case AppThemeType.light:
        return AppTheme.light;
      case AppThemeType.dark:
        return AppTheme.dark;
      case AppThemeType.amoled:
        return AppTheme.amoled;
      case AppThemeType.teacher:
        return AppTheme.teacher;
      case AppThemeType.student:
        return AppTheme.student;
      case AppThemeType.admin:
        return AppTheme.admin;
      case AppThemeType.glass:
        return AppTheme.glass;
    }
  }

  AppPalette _mapPalette(PaletteStyle style) {
    switch (style) {
      case PaletteStyle.studentEnergetic:
        return AppPalette.studentEnergetic;
      case PaletteStyle.studentFocused:
        return AppPalette.studentFocused;
      case PaletteStyle.teacherCalm:
        return AppPalette.teacherCalm;
      case PaletteStyle.teacherWarm:
        return AppPalette.teacherWarm;
      case PaletteStyle.adminPrecise:
        return AppPalette.adminPrecise;
      case PaletteStyle.adminNeutral:
        return AppPalette.adminNeutral;
      case PaletteStyle.corporateBlue:
        return AppPalette.corporateBlue;
      case PaletteStyle.modernPurple:
        return AppPalette.modernPurple;
      case PaletteStyle.oceanTeal:
        return AppPalette.oceanTeal;
      case PaletteStyle.sunsetOrange:
        return AppPalette.sunsetOrange;
      case PaletteStyle.forestGreen:
        return AppPalette.forestGreen;
      case PaletteStyle.neonCyberpunk:
        return AppPalette.neonCyberpunk;
      case PaletteStyle.pastelDream:
        return AppPalette.pastelDream;
      case PaletteStyle.midnightGold:
        return AppPalette.midnightGold;
      case PaletteStyle.synthwave:
        return AppPalette.synthwave;
      case PaletteStyle.neonSunset:
        return AppPalette.neonSunset;
      case PaletteStyle.quantumBlue:
        return AppPalette.quantumBlue;
      case PaletteStyle.crimsonShadow:
        return AppPalette.crimsonShadow;
    }
  }
}
