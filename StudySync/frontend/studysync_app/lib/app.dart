import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/auth/auth_controller.dart';
import 'core/providers/dashboard_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/main_navigation.dart';

class StudySyncApp extends StatelessWidget {
  const StudySyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeController()..loadTheme(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthController()..loadUser(),
        ),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: Consumer2<ThemeController, AuthController>(
        builder: (context, theme, auth, _) {
          final isReady = theme.isInitialized && auth.isInitialized;
          final baseColors = theme.colors;
          final palette = theme.palette;
          final brightness = theme.isDark ? Brightness.dark : Brightness.light;
          final scheme = ColorScheme.fromSeed(
            seedColor: palette.primary,
            brightness: brightness,
          ).copyWith(
            primary: palette.primary,
            secondary: palette.accent,
            tertiary: palette.success,
            error: palette.danger,
            surface: baseColors.surface,
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: _buildThemeData(
              base: ThemeData.light(useMaterial3: true),
              scheme: scheme,
              baseColors: baseColors,
              palette: palette,
            ),
            darkTheme: _buildThemeData(
              base: ThemeData.dark(useMaterial3: true),
              scheme: scheme,
              baseColors: baseColors,
              palette: palette,
            ),
            home: !isReady
                ? const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : auth.isLoggedIn
                    ? const MainNavigation()
                    : const LoginScreen(),
          );
        },
      ),
    );
  }

  ThemeData _buildThemeData({
    required ThemeData base,
    required ColorScheme scheme,
    required AppThemeColors baseColors,
    required AppPalette palette,
  }) {
    final isDark = base.brightness == Brightness.dark;
    final shadowColor = Colors.black.withValues(alpha: isDark ? 0.32 : 0.09);

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: baseColors.background,
      shadowColor: shadowColor,
      textTheme: GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
        bodyColor: baseColors.textPrimary,
        displayColor: baseColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: baseColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: baseColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: baseColors.card.withValues(alpha: isDark ? 0.9 : 0.94),
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: shadowColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: baseColors.textSecondary.withValues(alpha: isDark ? 0.16 : 0.08),
          ),
        ),
      ),
      dividerColor: baseColors.textSecondary.withValues(alpha: 0.12),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: baseColors.surface,
        contentTextStyle: TextStyle(color: baseColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: baseColors.surface.withValues(alpha: isDark ? 0.82 : 0.95),
        labelStyle: TextStyle(color: baseColors.textSecondary),
        hintStyle: TextStyle(
          color: baseColors.textSecondary.withValues(alpha: 0.88),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: baseColors.textSecondary.withValues(alpha: 0.12),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: baseColors.textSecondary.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: palette.primary.withValues(alpha: 0.8),
            width: 1.4,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: baseColors.textPrimary,
          side: BorderSide(
            color: baseColors.textSecondary.withValues(alpha: 0.18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: baseColors.surface.withValues(alpha: isDark ? 0.96 : 0.94),
        elevation: 0,
        selectedItemColor: palette.primary,
        unselectedItemColor: baseColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: baseColors.surface.withValues(alpha: isDark ? 0.96 : 0.94),
        indicatorColor: palette.primary.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : baseColors.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : baseColors.textSecondary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        selectedColor: palette.primary.withValues(alpha: 0.16),
        backgroundColor: baseColors.surface.withValues(alpha: 0.84),
        side: BorderSide(
          color: baseColors.textSecondary.withValues(alpha: 0.12),
        ),
        labelStyle: TextStyle(color: baseColors.textPrimary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: baseColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
