import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/responsive.dart';
import '../../core/theme/theme_controller.dart';
import '../settings/settings_screen.dart';

class DashboardTopBar extends StatelessWidget {
  const DashboardTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final colors = theme.colors;
    final palette = theme.palette;
    final isCompact = Responsive.isCompactWidth(context);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search notes, tests, groups...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colors.textSecondary,
                    ),
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: palette.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: palette.primary,
                        size: 20,
                      ),
                    ),
                    filled: true,
                    fillColor: colors.card,
                  ),
                ),
              ),
            ),
            if (!isCompact) ...[
              const SizedBox(width: 16),
              _ActionButtons(theme: theme),
            ],
          ],
        ),
        if (isCompact) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: _ActionButtons(theme: theme),
          ),
        ],
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final ThemeController theme;

  const _ActionButtons({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _TopBarAction(
          icon: theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onPressed: theme.toggleTheme,
        ),
        _TopBarAction(
          icon: Icons.notifications_none_rounded,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notifications coming soon')),
            );
          },
        ),
        _TopBarAction(
          icon: Icons.settings_outlined,
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
          },
        ),
      ],
    );
  }
}

class _TopBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _TopBarAction({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.textSecondary.withValues(alpha: 0.08),
        ),
      ),
      child: IconButton(
        icon: Icon(icon),
        color: colors.textPrimary,
        onPressed: onPressed,
      ),
    );
  }
}
