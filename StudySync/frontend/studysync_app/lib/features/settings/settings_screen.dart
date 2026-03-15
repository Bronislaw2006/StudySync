import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/auth/auth_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final auth = context.watch<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: theme.isDark,
              onChanged: (_) => theme.toggleTheme(),
            ),

            const Divider(),

            ListTile(
              leading: Icon(
                auth.isAdmin ? Icons.security : Icons.person,
              ),
              title: const Text('Account'),
              subtitle:
                  Text(auth.isAdmin ? 'Administrator' : 'User'),
            ),

            const SizedBox(height: 32),

            /// 🔥 ONLY THIS — NO NAVIGATION
            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: auth.logout,
            ),
          ],
        ),
      ),
    );
  }
}
