//settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/widgets/app_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  List<PaletteStyle> _paletteOptionsForRole(UserRole? role) {
    final premiumOptions = [
      PaletteStyle.neonCyberpunk,
      PaletteStyle.pastelDream,
      PaletteStyle.midnightGold,
      PaletteStyle.synthwave,
      PaletteStyle.neonSunset,
      PaletteStyle.quantumBlue,
      PaletteStyle.crimsonShadow,
    ];

    switch (role) {
      case UserRole.teacher:
        return [
          PaletteStyle.teacherCalm,
          PaletteStyle.teacherWarm,
          PaletteStyle.oceanTeal,
          PaletteStyle.forestGreen,
          ...premiumOptions,
        ];
      case UserRole.admin:
        return [
          PaletteStyle.adminPrecise,
          PaletteStyle.adminNeutral,
          PaletteStyle.corporateBlue,
          PaletteStyle.modernPurple,
          ...premiumOptions,
        ];
      case UserRole.student:
      default:
        return [
          PaletteStyle.studentEnergetic,
          PaletteStyle.studentFocused,
          PaletteStyle.corporateBlue,
          PaletteStyle.sunsetOrange,
          ...premiumOptions,
        ];
    }
  }

  String _paletteLabel(PaletteStyle style) {
    switch (style) {
      case PaletteStyle.studentEnergetic:
        return 'Energetic';
      case PaletteStyle.studentFocused:
        return 'Focused';
      case PaletteStyle.teacherCalm:
        return 'Calm';
      case PaletteStyle.teacherWarm:
        return 'Warm';
      case PaletteStyle.adminPrecise:
        return 'Precise';
      case PaletteStyle.adminNeutral:
        return 'Neutral';
      case PaletteStyle.corporateBlue:
        return 'Corporate Blue';
      case PaletteStyle.modernPurple:
        return 'Modern Purple';
      case PaletteStyle.oceanTeal:
        return 'Ocean Teal';
      case PaletteStyle.sunsetOrange:
        return 'Sunset Orange';
      case PaletteStyle.forestGreen:
        return 'Forest Green';
      case PaletteStyle.neonCyberpunk:
        return 'Neon Cyberpunk';
      case PaletteStyle.pastelDream:
        return 'Pastel Dream';
      case PaletteStyle.midnightGold:
        return 'Midnight Gold';
      case PaletteStyle.synthwave:
        return 'Synthwave';
      case PaletteStyle.neonSunset:
        return 'Neon Sunset';
      case PaletteStyle.quantumBlue:
        return 'Quantum Blue';
      case PaletteStyle.crimsonShadow:
        return 'Crimson Shadow';
    }
  }

  String _backgroundLabel(BackgroundStyle style) {
    switch (style) {
      case BackgroundStyle.solid:
        return 'Solid';
      case BackgroundStyle.softGradient:
        return 'Soft Gradient';
      case BackgroundStyle.gridGlow:
        return 'Grid Glow';
      case BackgroundStyle.mesh:
        return 'Mesh';
      case BackgroundStyle.aurora:
        return 'Aurora 3D';
      case BackgroundStyle.cyberpunk:
        return 'Cyberpunk';
      case BackgroundStyle.neon3D:
        return 'Neon 3D';
      case BackgroundStyle.matrix3D:
        return 'Matrix 3D';
      case BackgroundStyle.liquid3D:
        return 'Liquid 3D';
    }
  }

  AppPalette _paletteForStyle(PaletteStyle style) {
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

  Widget _paletteSwatch(AppPalette palette) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(palette.primary),
        const SizedBox(width: 6),
        _dot(palette.accent),
        const SizedBox(width: 6),
        _dot(palette.success),
      ],
    );
  }

  Widget _dot(Color color) {
    return Container(
      height: 10,
      width: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final auth = context.watch<AuthController>();
    final colors = theme.colors;
    final palette = theme.palette;
    final paletteOptions = _paletteOptionsForRole(auth.role);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: AppBackground(
        padding: Responsive.paddingAll(
          context,
          mobile: 12,
          tablet: 20,
          desktop: 32,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Background Style',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: BackgroundStyle.values.map((style) {
                          return ChoiceChip(
                            label: Text(_backgroundLabel(style)),
                            selected: theme.backgroundStyle == style,
                            onSelected: (_) => theme.setBackgroundStyle(style),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Role Palette',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: paletteOptions.map((style) {
                          final palette = _paletteForStyle(style);
                          return ChoiceChip(
                            label: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              children: [
                                Text(_paletteLabel(style)),
                                _paletteSwatch(palette),
                              ],
                            ),
                            selected: theme.paletteStyle == style,
                            onSelected: (_) => theme.setPaletteStyle(style),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Preferences',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Dark Mode'),
                      value: theme.isDark,
                      onChanged: (_) => theme.toggleTheme(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        auth.isAdmin ? Icons.security : Icons.person,
                      ),
                      title: const Text('Account'),
                      subtitle: Text(
                        auth.isAdmin
                            ? 'Administrator'
                            : auth.isTeacher
                            ? 'Teacher'
                            : 'Student',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await auth.logout();
                  if (!context.mounted) return;
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
