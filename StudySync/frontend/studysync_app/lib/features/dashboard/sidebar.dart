import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import 'main_sections.dart';

void _showAdminPanel(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _AdminPanelSheet(),
  );
}

class SidebarItemData {
  final MainSection section;
  final String label;

  const SidebarItemData({
    required this.section,
    required this.label,
  });
}

class DashboardSidebar extends StatelessWidget {
  final MainSection selectedSection;
  final List<SidebarItemData> items;
  final ValueChanged<MainSection> onSectionSelected;

  const DashboardSidebar({
    super.key,
    required this.selectedSection,
    required this.items,
    required this.onSectionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final theme = context.watch<ThemeController>().theme;
    final palette = context.watch<ThemeController>().palette;
    final sidebarWidth = Responsive.getSidebarWidth(context);
    final isIconOnly = Responsive.showIconOnlyNavigation(context);

    return Container(
      width: sidebarWidth,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.backgroundGradient?.colors.first ?? palette.primary,
            palette.primary,
            palette.accent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(12, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: isIconOnly ? 12 : 20),
          Container(
            padding: EdgeInsets.all(isIconOnly ? 10 : 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Icon(
              Icons.school,
              size: Responsive.getIconSize(context, base: 30),
              color: Colors.white,
            ),
          ),
          if (!isIconOnly) ...[
            const SizedBox(height: 12),
            const Text(
              'StudySync',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          const SizedBox(height: 24),
          for (final item in items) _navItem(item, isIconOnly),
          const Spacer(),
          if (auth.isAdmin)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isIconOnly ? 6 : 16,
                vertical: 8,
              ),
              child: isIconOnly
                  ? _adminIconButton(context)
                  : const _AdminPanelButton(),
            ),
          Padding(
            padding: EdgeInsets.all(isIconOnly ? 8 : 16),
            child: isIconOnly
                ? _compactUserInfo(auth, theme)
                : _fullUserInfo(auth, theme),
          ),
        ],
      ),
    );
  }

  Widget _compactUserInfo(AuthController auth, AppTheme theme) {
    return CircleAvatar(
      backgroundColor: Colors.white,
      radius: 16,
      child: Text(
        auth.username?.substring(0, 1).toUpperCase() ?? '?',
        style: TextStyle(color: theme.primary, fontSize: 12),
      ),
    );
  }

  Widget _fullUserInfo(AuthController auth, AppTheme theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            child: Text(
              auth.username?.substring(0, 1).toUpperCase() ?? '?',
              style: TextStyle(color: theme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auth.username ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  auth.isAdmin
                      ? 'Administrator'
                      : auth.isTeacher
                          ? 'Teacher'
                          : 'Student',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _adminIconButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showAdminPanel(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: const Icon(
            Icons.admin_panel_settings,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _navItem(SidebarItemData item, bool isIconOnly) {
    final active = item.section == selectedSection;

    return InkWell(
      onTap: () => onSectionSelected(item.section),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.symmetric(
          horizontal: isIconOnly ? 6 : 16,
          vertical: 4,
        ),
        padding: EdgeInsets.symmetric(
          vertical: isIconOnly ? 10 : 12,
          horizontal: isIconOnly ? 8 : 16,
        ),
        decoration: BoxDecoration(
          color: active ? Colors.white.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? Colors.white.withValues(alpha: 0.22)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment:
              isIconOnly ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            Icon(
              _getIconForSection(item.section),
              color: Colors.white,
              size: 20,
            ),
            if (!isIconOnly) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIconForSection(MainSection section) {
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

class _AdminPanelButton extends StatelessWidget {
  const _AdminPanelButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showAdminPanel(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin Panel',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Manage users & system',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white70,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminPanelSheet extends StatelessWidget {
  const _AdminPanelSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Colors.red.shade700,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin Panel',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'System management and analytics',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _AdminActionCard(
                          icon: Icons.people,
                          title: 'Users',
                          subtitle: 'Manage users',
                          color: Colors.blue,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AdminActionCard(
                          icon: Icons.analytics,
                          title: 'Analytics',
                          subtitle: 'View stats',
                          color: Colors.green,
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AdminActionCard(
                          icon: Icons.quiz,
                          title: 'Tests',
                          subtitle: 'Manage tests',
                          color: Colors.orange,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AdminActionCard(
                          icon: Icons.group,
                          title: 'Groups',
                          subtitle: 'Manage groups',
                          color: Colors.purple,
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'System Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: const [
                          _SystemInfoRow(icon: Icons.people_outline, label: 'Total Users', value: '24'),
                          Divider(),
                          _SystemInfoRow(icon: Icons.quiz_outlined, label: 'Total Tests', value: '15'),
                          Divider(),
                          _SystemInfoRow(icon: Icons.group_outlined, label: 'Active Groups', value: '8'),
                          Divider(),
                          _SystemInfoRow(icon: Icons.check_circle_outline, label: 'Test Submissions', value: '156'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: const [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green,
                            child: Icon(Icons.person_add, color: Colors.white, size: 18),
                          ),
                          title: Text('New user registered'),
                          subtitle: Text('John Doe - 2 min ago'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.quiz, color: Colors.white, size: 18),
                          ),
                          title: Text('New test created'),
                          subtitle: Text('Math Quiz - 15 min ago'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: Icon(Icons.group_add, color: Colors.white, size: 18),
                          ),
                          title: Text('New group joined'),
                          subtitle: Text('Science Class A - 1 hour ago'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AdminActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SystemInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SystemInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 14)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
