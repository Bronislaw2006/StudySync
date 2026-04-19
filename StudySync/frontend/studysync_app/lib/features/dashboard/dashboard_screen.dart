import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/providers/dashboard_provider.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_background.dart';
import 'dashboard_data_service.dart';
import 'hero_card.dart';
import 'main_sections.dart';
import 'pomodoro_card.dart';
import 'quick_action_card.dart';
import 'stat_card.dart';
import 'top_bar.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(MainSection) onQuickNavigate;

  const DashboardScreen({super.key, required this.onQuickNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? _lastLoadKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.read<AuthController>();
    final loadKey =
        '${auth.isLoggedIn}:${auth.username ?? ''}:${auth.role?.name ?? ''}';
    if (_lastLoadKey == loadKey) {
      return;
    }

    _lastLoadKey = loadKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<DashboardProvider>().loadData(
        isLoggedIn: auth.isLoggedIn,
        username: auth.username,
        role: auth.role,
      );
    });
  }

  Widget _buildStatsGrid(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final DashboardStats? stats = provider.stats;
        final cards = <Widget>[
          DashboardStatCard(
            icon: Icons.note_alt,
            value: provider.loadingStats || stats == null
                ? '--'
                : stats.notesCount.toString(),
            label: 'Total Notes',
            iconColor: Colors.blue,
          ),
          DashboardStatCard(
            icon: Icons.layers,
            value: provider.loadingStats || stats == null
                ? '--'
                : stats.flashcardsCount.toString(),
            label: 'Flashcards',
            iconColor: Colors.orange,
          ),
          DashboardStatCard(
            icon: Icons.group,
            value: provider.loadingStats || stats == null
                ? '--'
                : stats.totalGroups.toString(),
            label: 'Groups',
            iconColor: Colors.purple,
          ),
          DashboardStatCard(
            icon: Icons.bar_chart,
            value: provider.loadingStats || stats == null
                ? '--'
                : '${stats.averageScore.toStringAsFixed(0)}%',
            label: 'Avg Score',
            iconColor: Colors.green,
          ),
        ];

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.isCompactWidth(context) 
                ? 1 
                : Responsive.isMobile(context) ? 2 : Responsive.gridColumns(context),
            mainAxisExtent: Responsive.isDesktop(context) 
                ? 150 
                : Responsive.isTablet(context) 
                    ? 130 
                    : 120,
            crossAxisSpacing: Responsive.padding(context),
            mainAxisSpacing: Responsive.padding(context),
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) => cards[index],
        );
      },
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    final crossAxisCount = Responsive.isCompactWidth(context)
        ? 1
        : Responsive.isMobile(context)
        ? 2
        : 3;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisExtent: Responsive.isDesktop(context) 
            ? 100 
            : Responsive.isTablet(context) 
                ? 90 
                : 86,
        crossAxisSpacing: Responsive.padding(context),
        mainAxisSpacing: Responsive.padding(context),
      ),
      itemCount: 3,
      itemBuilder: (context, index) {
        switch (index) {
          case 0:
            return QuickActionCard(
              icon: Icons.add,
              label: 'Add Note',
              iconColor: Colors.blue,
              onTap: () => widget.onQuickNavigate(MainSection.notes),
            );
          case 1:
            return QuickActionCard(
              icon: Icons.play_arrow,
              label: 'Start Test',
              iconColor: Colors.green,
              onTap: () => widget.onQuickNavigate(MainSection.tests),
            );
          case 2:
            return QuickActionCard(
              icon: Icons.style,
              label: 'Review Cards',
              iconColor: Colors.orange,
              onTap: () => widget.onQuickNavigate(MainSection.flashcards),
            );
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }

  String _formatAnnouncementTime(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hour:$minute';
  }

  Widget _buildAnnouncementsSection(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final colors = context.watch<ThemeController>().colors;
        if (provider.loadingAnnouncements) {
          return Center(child: CircularProgressIndicator(color: colors.accent));
        }

        if (provider.announcements.isEmpty) {
          return Padding(
            padding: EdgeInsets.all(Responsive.padding(context)),
            child: Text(
              'No announcements yet.\nYou will see group updates here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.textSecondary),
            ),
          );
        }

        return Column(
          children: provider.announcements
              .take(5)
              .map(
                (announcement) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.campaign),
                    title: Text(announcement.post.content),
                    subtitle: Text(
                      '${announcement.groupName} - ${_formatAnnouncementTime(announcement.post.createdAt)}',
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;

    return AppBackground(
      padding: Responsive.paddingAll(context),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DashboardTopBar(),
            SizedBox(
              height: Responsive.padding(context, mobile: 24, desktop: 30),
            ),
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: Responsive.h1(context),
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Welcome back! Let's continue learning.",
              style: TextStyle(color: colors.textSecondary),
            ),
            SizedBox(
              height: Responsive.padding(
                context,
                mobile: 20,
                tablet: 24,
                desktop: 32,
              ),
            ),
            const DashboardHeroCard(),
            SizedBox(
              height: Responsive.padding(
                context,
                mobile: 20,
                tablet: 24,
                desktop: 32,
              ),
            ),
            const PomodoroCard(),
            SizedBox(
              height: Responsive.padding(
                context,
                mobile: 24,
                tablet: 32,
                desktop: 40,
              ),
            ),
            Text(
              'Your Stats',
              style: TextStyle(
                fontSize: Responsive.h2(context),
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatsGrid(context),
            SizedBox(
              height: Responsive.padding(
                context,
                mobile: 24,
                tablet: 32,
                desktop: 40,
              ),
            ),
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: Responsive.h2(context),
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildQuickActionsGrid(context),
            SizedBox(
              height: Responsive.padding(
                context,
                mobile: 24,
                tablet: 32,
                desktop: 40,
              ),
            ),
            Text(
              'Recent Announcements',
              style: TextStyle(
                fontSize: Responsive.h2(context),
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildAnnouncementsSection(context),
            SizedBox(height: Responsive.padding(context)),
          ],
        ),
      ),
    );
  }
}
