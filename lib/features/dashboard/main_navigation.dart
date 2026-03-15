//main_navigation.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../notes/notes_screen.dart';
import '../flashcards/flashcards_screen.dart';
import '../tests/tests_screen.dart';
import '../settings/settings_screen.dart';
import 'dashboard_screen.dart';
import 'progress_screen.dart';
import 'sidebar.dart';
import '../groups/groups_screen.dart';
import 'main_sections.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final ValueNotifier<MainSection> _selectedSectionNotifier = ValueNotifier(MainSection.dashboard);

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
        const _SectionConfig(
          section: MainSection.notes,
          page: NotesScreen(),
          label: 'Notes',
        ),
        const _SectionConfig(
          section: MainSection.flashcards,
          page: FlashcardsScreen(),
          label: 'Flashcards',
        ),
        const _SectionConfig(
          section: MainSection.tests,
          page: TestsScreen(),
          label: 'Tests',
        ),
        const _SectionConfig(
          section: MainSection.groups,
          page: GroupsScreen(),
          label: 'Groups',
        ),
        const _SectionConfig(
          section: MainSection.progress,
          page: ProgressScreen(),
          label: 'Analytics',
        ),
        const _SectionConfig(
          section: MainSection.settings,
          page: SettingsScreen(),
          label: 'Settings',
        ),
      ];
    } else if (auth.isTeacher) {
      return [
        _SectionConfig(
          section: MainSection.dashboard,
          page: DashboardScreen(onQuickNavigate: _navigateTo),
          label: 'Dashboard',
        ),
        const _SectionConfig(
          section: MainSection.notes,
          page: NotesScreen(),
          label: 'Manage Notes',
        ),
        const _SectionConfig(
          section: MainSection.tests,
          page: TestsScreen(),
          label: 'Create Tests',
        ),
        const _SectionConfig(
          section: MainSection.groups,
          page: GroupsScreen(),
          label: 'Groups',
        ),
        const _SectionConfig(
          section: MainSection.progress,
          page: ProgressScreen(),
          label: 'Analytics',
        ),
        const _SectionConfig(
          section: MainSection.settings,
          page: SettingsScreen(),
          label: 'Settings',
        ),
      ];
    } else {
      return [
        _SectionConfig(
          section: MainSection.dashboard,
          page: DashboardScreen(onQuickNavigate: _navigateTo),
          label: 'Dashboard',
        ),
        const _SectionConfig(
          section: MainSection.notes,
          page: NotesScreen(),
          label: 'Notes',
        ),
        const _SectionConfig(
          section: MainSection.flashcards,
          page: FlashcardsScreen(),
          label: 'Flashcards',
        ),
        const _SectionConfig(
          section: MainSection.tests,
          page: TestsScreen(),
          label: 'Tests',
        ),
        const _SectionConfig(
          section: MainSection.groups,
          page: GroupsScreen(),
          label: 'Groups',
        ),
        const _SectionConfig(
          section: MainSection.progress,
          page: ProgressScreen(),
          label: 'Progress',
        ),
        const _SectionConfig(
          section: MainSection.settings,
          page: SettingsScreen(),
          label: 'Settings',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return ValueListenableBuilder<MainSection>(
      valueListenable: _selectedSectionNotifier,
      builder: (context, selectedSection, child) {
        final sections = _buildSections(auth);
        _SectionConfig current = sections.first;
        for (final s in sections) {
          if (s.section == selectedSection) {
            current = s;
            break;
          }
        }

        if (Responsive.isMobile(context)) {
          final currentIndex = sections.indexOf(current);
          return Scaffold(
            body: SafeArea(child: current.page),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: currentIndex < 0 ? 0 : currentIndex,
              type: BottomNavigationBarType.fixed,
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
          );
        }

        return Scaffold(
          body: Row(
            children: [
              DashboardSidebar(
                selectedSection: current.section,
                items: sections
                    .map(
                      (s) => SidebarItemData(
                        section: s.section,
                        label: s.label,
                      ),
                    )
                    .toList(),
                onSectionSelected: _navigateTo,
              ),
              Expanded(
                child: current.page,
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

