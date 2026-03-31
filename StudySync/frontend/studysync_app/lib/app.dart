import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/theme/theme_controller.dart';
import 'core/auth/auth_controller.dart';
import 'core/providers/dashboard_provider.dart';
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
          final isReady =
              theme.isInitialized && auth.isInitialized;
          final baseColors = theme.colors;
          final brightness = theme.isDark
              ? Brightness.dark
              : Brightness.light;
          final scheme = ColorScheme.fromSeed(
            seedColor: theme.palette.primary,
            brightness: brightness,
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: scheme,
              scaffoldBackgroundColor: baseColors.background,
              textTheme: GoogleFonts.spaceGroteskTextTheme(
                ThemeData.light().textTheme,
              ),
              cardTheme: CardThemeData(
                color: baseColors.card,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: baseColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: theme.palette.primary,
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: baseColors.background,
              textTheme: GoogleFonts.spaceGroteskTextTheme(
                ThemeData.dark().textTheme,
              ),
              cardTheme: CardThemeData(
                color: baseColors.card,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: baseColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
              ),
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
}
