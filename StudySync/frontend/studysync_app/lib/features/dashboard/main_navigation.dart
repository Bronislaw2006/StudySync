import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/theme/theme_controller.dart';
import '../flashcards/flashcards_screen.dart';
import '../groups/groups_screen.dart';
import '../notes/notes_screen.dart';
import '../settings/settings_screen.dart';
import '../tests/tests_screen.dart';
import 'dashboard_screen.dart';
import 'main_sections.dart';
import 'progress_screen.dart';
import 'sidebar.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final ValueNotifier<MainSection> _selectedSectionNotifier =
      ValueNotifier(MainSection.dashboard);
  UserRole? _lastRole;
  List<_SectionConfig> _sections = const [];

  void _navigateTo(MainSection section) {
    _selectedSectionNotifier.value = section;
  }

  List<_SectionConfig> _buildSections(AuthController auth) {
    if (auth.isAdmin) {
      return [
        _SectionConfig(
          section: MainSection.dashboard,
          page: DashboardScreen(onQuickNavigate: _navigateTo),
          label: 'Dashboard',
        ),
        const _SectionConfig(section: MainSection.notes, page: NotesScreen(), label: 'Notes'),
        const _SectionConfig(section: MainSection.flashcards, page: FlashcardsScreen(), label: 'Flashcards'),
        const _SectionConfig(section: MainSection.tests, page: TestsScreen(), label: 'Tests'),
        const _SectionConfig(section: MainSection.groups, page: GroupsScreen(), label: 'Groups'),
        const _SectionConfig(section: MainSection.progress, page: ProgressScreen(), label: 'Analytics'),
        const _SectionConfig(section: MainSection.settings, page: SettingsScreen(), label: 'Settings'),
      ];
    }

    if (auth.isTeacher) {
      return [
        _SectionConfig(
          section: MainSection.dashboard,
          page: DashboardScreen(onQuickNavigate: _navigateTo),
          label: 'Dashboard',
        ),
        const _SectionConfig(section: MainSection.notes, page: NotesScreen(), label: 'Manage Notes'),
        const _SectionConfig(section: MainSection.flashcards, page: FlashcardsScreen(), label: 'Flashcards'),
        const _SectionConfig(section: MainSection.tests, page: TestsScreen(), label: 'Create Tests'),
        const _SectionConfig(section: MainSection.groups, page: GroupsScreen(), label: 'Groups'),
        const _SectionConfig(section: MainSection.progress, page: ProgressScreen(), label: 'Analytics'),
        const _SectionConfig(section: MainSection.settings, page: SettingsScreen(), label: 'Settings'),
      ];
    }

    return [
      _SectionConfig(
        section: MainSection.dashboard,
        page: DashboardScreen(onQuickNavigate: _navigateTo),
        label: 'Dashboard',
      ),
      const _SectionConfig(section: MainSection.notes, page: NotesScreen(), label: 'Notes'),
      const _SectionConfig(section: MainSection.flashcards, page: FlashcardsScreen(), label: 'Flashcards'),
      const _SectionConfig(section: MainSection.tests, page: TestsScreen(), label: 'Tests'),
      const _SectionConfig(section: MainSection.groups, page: GroupsScreen(), label: 'Groups'),
      const _SectionConfig(section: MainSection.progress, page: ProgressScreen(), label: 'Progress'),
      const _SectionConfig(section: MainSection.settings, page: SettingsScreen(), label: 'Settings'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (_lastRole != auth.role || _sections.isEmpty) {
      _lastRole = auth.role;
      _sections = _buildSections(auth);
      if (!_sections.any((section) => section.section == _selectedSectionNotifier.value)) {
        _selectedSectionNotifier.value = _sections.first.section;
      }
    }

    return ValueListenableBuilder<MainSection>(
      valueListenable: _selectedSectionNotifier,
      builder: (context, selectedSection, child) {
        final sections = _sections;
        var current = sections.first;
        for (final section in sections) {
          if (section.section == selectedSection) {
            current = section;
            break;
          }
        }

        final currentIndex = sections.indexOf(current);
        final stackIndex = currentIndex < 0 ? 0 : currentIndex;
        final pages = sections.map((section) => section.page).toList();

        if (Responsive.isMobile(context)) {
          final theme = context.watch<ThemeController>();
          final colors = theme.colors;

          return Scaffold(
            body: SafeArea(
              child: IndexedStack(index: stackIndex, children: pages),
            ),
            bottomNavigationBar: Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colors.textSecondary.withValues(alpha: 0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BottomNavigationBar(
                  currentIndex: stackIndex,
                  onTap: (index) => _navigateTo(sections[index].section),
                  items: sections
                      .map(
                        (section) => BottomNavigationBarItem(
                          icon: Icon(_iconForSection(section.section)),
                          label: section.label,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              DashboardSidebar(
                selectedSection: current.section,
                items: sections
                    .map(
                      (section) => SidebarItemData(
                        section: section.section,
                        label: section.label,
                      ),
                    )
                    .toList(),
                onSectionSelected: _navigateTo,
              ),
              Expanded(
                child: IndexedStack(index: stackIndex, children: pages),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _selectedSectionNotifier.dispose();
    super.dispose();
  }

  IconData _iconForSection(MainSection section) {
    switch (section) {
      case MainSection.dashboard:
        return Icons.dashboard;
      case MainSection.notes:
        return Icons.note;
      case MainSection.flashcards:
        return Icons.style;
      case MainSection.tests:
        return Icons.quiz;
      case MainSection.groups:
        return Icons.group;
      case MainSection.progress:
        return Icons.analytics;
      case MainSection.settings:
        return Icons.settings;
    }
  }
}

class _SectionConfig {
  final MainSection section;
  final Widget page;
  final String label;

  const _SectionConfig({
    required this.section,
    required this.page,
    required this.label,
  });
}
