import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/theme_controller.dart';
import 'core/auth/auth_controller.dart';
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
      ],
      child: Consumer2<ThemeController, AuthController>(
        builder: (context, theme, auth, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: ThemeData(useMaterial3: true),
            darkTheme: ThemeData.dark(useMaterial3: true),

            /// 🔥 SINGLE SOURCE OF TRUTH
            home: auth.isLoggedIn
                ? const MainNavigation()
                : const LoginScreen(),
          );
        },
      ),
    );
  }
}
