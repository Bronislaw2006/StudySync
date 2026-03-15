// progress_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_background.dart';
import '../../models/stored_test_model.dart';
import '../../models/test_result_model.dart';
import '../../models/groups_model.dart';
import '../../services/groups_repository.dart';
import '../../services/tests_repository.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<TestResult> _results = [];
  List<StoredTest> _tests = [];
  List<StudyGroup> _groups = [];
  bool _loading = true;
  String? _selectedTestId;
  String? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthController>();
    final results = await TestsRepository.getHistory();
    final tests = await TestsRepository.getStoredTests();
    final groups = await GroupsRepository.getGroups();

    if (mounted) {
      setState(() {
        _results = results;
        _tests = tests;
        _groups = groups;
        _loading = false;
      });
    }
  }

  Future<void> _exportCsv(List<TestResult> results, String testTitle) async {
    final csv = await TestsRepository.exportResultsToCsv(results, testTitle);
    final filename = '${testTitle.replaceAll(RegExp(r'[^\w]'), '_')}_results.csv';
    final file = await TestsRepository.saveCsvToFile(csv, filename);
    if (file != null && await file.exists()) {
      OpenFile.open(file.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV exported')),
        );
      }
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
      padding: const EdgeInsets.all(24),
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

            // Personal results (everyone sees own)
            if (_results.isNotEmpty) ...[
              _buildSectionTitle('My Results', colors),
              const SizedBox(height: 16),
              _buildPersonalResults(colors, auth.username),
              const SizedBox(height: 32),
            ],

            // Bar chart - score distribution
            if (_results.isNotEmpty) ...[
              _buildSectionTitle('Score Distribution', colors),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: _buildBarChart(colors, auth.username),
              ),
              const SizedBox(height: 32),
            ],

            // Pie chart - performance
            if (_results.isNotEmpty) ...[
              _buildSectionTitle('Performance Overview', colors),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _buildPieChart(colors, auth.username),
              ),
              const SizedBox(height: 32),
            ],

            // Teacher/Admin: Group test results & CSV export
            if ((auth.isTeacher || auth.isAdmin) && _groups.isNotEmpty) ...[
              _buildSectionTitle('Group Test Results', colors),
              const SizedBox(height: 16),
              _buildGroupResultsAndExport(colors, auth),
            ],
          ],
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
        .where((r) => r.username != null && r.username == username)
        .toList();
    if (myResults.isEmpty) return const SizedBox.shrink();

    return Card(
      color: colors.card,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: myResults.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final r = myResults[i];
          final pct = r.total > 0 ? (r.score / r.total * 100) : 0.0;
          return ListTile(
            title: Text(
              r.testTitle ?? 'Test ${i + 1}',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              '${r.score}/${r.total} (${pct.toStringAsFixed(0)}%) • ${r.date.toLocal().toString().substring(0, 16)}',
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
        ? _results.where((r) => r.username == username).toList()
        : _results;
    final scores = filtered
        .map((r) => r.total > 0 ? (r.score / r.total * 100).round() : 0)
        .toList();
    if (scores.isEmpty) return const SizedBox.shrink();

    final buckets = <int, int>{};
    for (var i = 0; i <= 100; i += 20) {
      buckets[i] = scores.where((s) => s >= i && s < i + 20).length;
    }

    final spots = buckets.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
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
              getTitlesWidget: (v, meta) => Text(
                '${v.toInt()}%',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 10,
                ),
              ),
              reservedSize: 28,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) => Text(
                v.toInt().toString(),
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 10,
                ),
              ),
              reservedSize: 28,
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        barGroups: spots
            .map(
              (s) => BarChartGroupData(
                x: s.x.toInt(),
                barRods: [
                  BarChartRodData(
                    toY: s.y,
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
        ? _results.where((r) => r.username == username).toList()
        : _results;
    var correct = 0.0;
    var total = 0.0;
    for (final r in filtered) {
      correct += r.score;
      total += r.total;
    }
    if (total == 0) return const SizedBox.shrink();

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
      PieChartData(
        sections: sections,
        sectionsSpace: 2,
        centerSpaceRadius: 30,
      ),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildGroupResultsAndExport(AppThemeColors colors, AuthController auth) {
    final teacherGroups = auth.isAdmin
        ? _groups
        : _groups.where((g) => g.teacherUsername == auth.username).toList();

    return Column(
      children: teacherGroups.map((g) {
        return FutureBuilder<List<TestResult>>(
          future: TestsRepository.getResultsForGroup(g.id),
          builder: (context, snap) {
            final results = snap.data ?? [];
            if (results.isEmpty) return const SizedBox.shrink();

            final testIds = results.map((r) => r.testId).whereType<String>().toSet();
            return Card(
              color: colors.card,
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(
                  g.name,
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
                    final testResults =
                        results.where((r) => r.testId == testId).toList();
                    final testTitle =
                        testResults.first.testTitle ?? 'Test';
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
                        onPressed: () =>
                            _exportCsv(testResults, testTitle),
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
