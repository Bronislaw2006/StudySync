import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Added import
import '../../core/theme/theme_controller.dart'; // Added import
import 'top_bar.dart';
import 'hero_card.dart';
import 'stat_card.dart';
import 'quick_action_card.dart';
import 'recent_activity_item.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(int) onQuickNavigate;

  const DashboardScreen({
    super.key,
    required this.onQuickNavigate,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    // Access dynamic colors from ThemeController
    final colors = context.watch<ThemeController>().colors;

    return Container(
      color: colors.background, // Replaced 0xFF0E1320
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DashboardTopBar(),
            const SizedBox(height: 30),
            
            // Header Section
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary, // Replaced Colors.white
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Welcome back! Let's continue learning.",
              style: TextStyle(color: colors.textSecondary), // Replaced Colors.white70
            ),
            const SizedBox(height: 24),
            
            const DashboardHeroCard(),
            const SizedBox(height: 24),

            // STATS CARDS ROW
            const Row(
              children: [
                Expanded(
                  child: DashboardStatCard(
                    icon: Icons.note_alt,
                    value: '24',
                    label: 'Total Notes',
                    iconColor: Colors.blue,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: DashboardStatCard(
                    icon: Icons.layers,
                    value: '12',
                    label: 'Flashcards',
                    iconColor: Colors.orange,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: DashboardStatCard(
                    icon: Icons.bar_chart,
                    value: '87%',
                    label: 'Avg Score',
                    iconColor: Colors.green,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: DashboardStatCard(
                    icon: Icons.local_fire_department,
                    value: '5 Days',
                    label: 'Study Streak',
                    iconColor: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary, // Replaced Colors.white
              ),
            ),
            const SizedBox(height: 16),

            // QUICK ACTIONS ROW (Updated Navigation Indices)
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.add,
                    label: 'Add Note',
                    iconColor: Colors.blue,
                    onTap: () => widget.onQuickNavigate(1), // Notes
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.play_arrow,
                    label: 'Start Test',
                    iconColor: Colors.green,
                    onTap: () => widget.onQuickNavigate(3), // Tests
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.style,
                    label: 'Review Cards',
                    iconColor: Colors.orange,
                    onTap: () => widget.onQuickNavigate(2), // Flashcards
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary, // Replaced Colors.white
              ),
            ),
            const SizedBox(height: 16),

            // RECENT ACTIVITY LIST
            const Column(
              children: [
                RecentActivityItem(
                  icon: Icons.note_add,
                  title: 'New note added',
                  subtitle: 'Data Structures — 2 mins ago',
                  iconColor: Colors.blue,
                ),
                SizedBox(height: 12),
                RecentActivityItem(
                  icon: Icons.timer,
                  title: 'Test completed',
                  subtitle: 'Algorithms Quiz — 15 mins ago',
                  iconColor: Colors.green,
                ),
                SizedBox(height: 12),
                RecentActivityItem(
                  icon: Icons.style,
                  title: 'Flashcards reviewed',
                  subtitle: 'Operating Systems — 1 hour ago',
                  iconColor: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}