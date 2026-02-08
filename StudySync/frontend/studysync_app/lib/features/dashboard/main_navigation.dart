import 'package:flutter/material.dart';

import '../notes/notes_screen.dart';
import '../flashcards/flashcards_screen.dart';
import '../tests/tests_screen.dart';
import '../settings/settings_screen.dart'; // ✅ ADD THIS
import 'dashboard_screen.dart';
import 'progress_screen.dart';
import 'sidebar.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  void _navigateTo(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onQuickNavigate: _navigateTo), // 0
      const NotesScreen(),                           // 1
      const FlashcardsScreen(),                      // 2
      const TestsScreen(),                           // 3
      const ProgressScreen(),                        // 4
      const SettingsScreen(),                        // 5 ✅ FIX
    ];

    return Scaffold(
      body: Row(
        children: [
          DashboardSidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: _navigateTo,
          ),
          Expanded(
            child: pages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
