import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/platform/file_action_service.dart';
import '../../core/constants/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_background.dart';
import '../../models/groups_model.dart';
import '../../models/test_result_model.dart';
import '../../services/groups_repository.dart';
import '../../services/tests_repository.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<TestResult> _results = [];
  List<StudyGroup> _groups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        TestsRepository.getHistory(),
        GroupsRepository.getGroups(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _results = results[0] as List<TestResult>;
        _groups = results[1] as List<StudyGroup>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load analytics')),
      );
    }
  }

  Future<void> _exportCsv(List<TestResult> results, String testTitle) async {
    final csv = await TestsRepository.exportResultsToCsv(results, testTitle);
    final filename =
        '${testTitle.replaceAll(RegExp(r'[^\w]'), '_')}_results.csv';
    final exported = await platformFileActions.exportTextFile(
      filename: filename,
      content: csv,
      mimeType: 'text/csv',
    );
    if (exported) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('CSV exported')));
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV export is not available on this platform.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    final auth = context.watch<AuthController>();

    if (_loading) {
      return Center(
        child: CircularProgressIndicator(color: colors.textPrimary),
      );
    }

    return AppBackground(
      padding: Responsive.paddingAll(
        context,
        mobile: 12,
        tablet: 20,
        desktop: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'View test results and performance charts.',
              style: TextStyle(color: colors.textSecondary),
            ),
            const SizedBox(height: 32),
            if (_results.isNotEmpty) ...[
              _buildSectionTitle('My Results', colors),
              const SizedBox(height: 16),
              _buildPersonalResults(colors, auth.username),
              const SizedBox(height: 32),
            ],
            if (_results.isNotEmpty) ...[
              _buildSectionTitle('Score Distribution', colors),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: _buildBarChart(colors, auth.username),
              ),
              const SizedBox(height: 32),
            ],
            if (_results.isNotEmpty) ...[
              _buildSectionTitle('Performance Overview', colors),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _buildPieChart(colors, auth.username),
              ),
              const SizedBox(height: 32),
            ],
            if ((auth.isTeacher || auth.isAdmin) && _groups.isNotEmpty) ...[
              _buildSectionTitle('Group Test Results', colors),
              const SizedBox(height: 16),
              _buildGroupResultsAndExport(colors, auth),
            ],
            if (_results.isEmpty) _buildEmptyState(colors),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppThemeColors colors) {
    return Card(
      color: colors.card,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No test results yet.',
            style: TextStyle(color: colors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, AppThemeColors colors) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: colors.textPrimary,
      ),
    );
  }

  Widget _buildPersonalResults(AppThemeColors colors, String? username) {
    final myResults = _results
        .where(
          (result) => result.username != null && result.username == username,
        )
        .toList();
    if (myResults.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: colors.card,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: myResults.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, index) {
          final result = myResults[index];
          final pct = result.total > 0
              ? (result.score / result.total * 100)
              : 0.0;
          return ListTile(
            title: Text(
              result.testTitle ?? 'Test ${index + 1}',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              '${result.score}/${result.total} (${pct.toStringAsFixed(0)}%) • ${result.date.toLocal().toString().substring(0, 16)}',
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
            trailing: CircularProgressIndicator(
              value: pct / 100,
              strokeWidth: 3,
            ),
          );
        },
      ),
    );
  }

  Widget _buildBarChart(AppThemeColors colors, String? username) {
    final filtered = username != null
        ? _results.where((result) => result.username == username).toList()
        : _results;
    final scores = filtered
        .map(
          (result) => result.total > 0
              ? (result.score / result.total * 100).round()
              : 0,
        )
        .toList();
    if (scores.isEmpty) {
      return const SizedBox.shrink();
    }

    final buckets = <int, int>{};
    for (var i = 0; i <= 100; i += 20) {
      buckets[i] = scores.where((score) => score >= i && score < i + 20).length;
    }

    final spots = buckets.entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value.toDouble()))
        .toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (scores.length.toDouble() * 1.2).clamp(4, double.infinity),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}%',
                style: TextStyle(color: colors.textSecondary, fontSize: 10),
              ),
              reservedSize: 28,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(color: colors.textSecondary, fontSize: 10),
              ),
              reservedSize: 28,
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        barGroups: spots
            .map(
              (spot) => BarChartGroupData(
                x: spot.x.toInt(),
                barRods: [
                  BarChartRodData(
                    toY: spot.y,
                    color: colors.primary,
                    width: 16,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
                showingTooltipIndicators: [0],
              ),
            )
            .toList(),
      ),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildPieChart(AppThemeColors colors, String? username) {
    final filtered = username != null
        ? _results.where((result) => result.username == username).toList()
        : _results;
    var correct = 0.0;
    var total = 0.0;
    for (final result in filtered) {
      correct += result.score;
      total += result.total;
    }
    if (total == 0) {
      return const SizedBox.shrink();
    }

    final wrong = total - correct;
    final sections = [
      PieChartSectionData(
        value: correct,
        title: '${(correct / total * 100).toStringAsFixed(0)}%',
        color: colors.accent,
        radius: 60,
      ),
      PieChartSectionData(
        value: wrong,
        title: wrong > 0 ? '${(wrong / total * 100).toStringAsFixed(0)}%' : '',
        color: Colors.red.shade300,
        radius: 60,
      ),
    ];

    return PieChart(
      PieChartData(sections: sections, sectionsSpace: 2, centerSpaceRadius: 30),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildGroupResultsAndExport(
    AppThemeColors colors,
    AuthController auth,
  ) {
    final teacherGroups = auth.isAdmin
        ? _groups
        : _groups
              .where((group) => group.teacherUsername == auth.username)
              .toList();

    return Column(
      children: teacherGroups.map((group) {
        return FutureBuilder<List<TestResult>>(
          future: TestsRepository.getResultsForGroup(group.id),
          builder: (context, snapshot) {
            final results = snapshot.data ?? [];
            if (results.isEmpty) {
              return const SizedBox.shrink();
            }

            final testIds = results
                .map((result) => result.testId)
                .whereType<String>()
                .toSet();
            return Card(
              color: colors.card,
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(
                  group.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${results.length} attempts',
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
                children: [
                  ...testIds.map((testId) {
                    final testResults = results
                        .where((result) => result.testId == testId)
                        .toList();
                    final testTitle = testResults.first.testTitle ?? 'Test';
                    return ListTile(
                      title: Text(testTitle),
                      subtitle: Text(
                        '${testResults.length} students',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () => _exportCsv(testResults, testTitle),
                        tooltip: 'Export CSV',
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
