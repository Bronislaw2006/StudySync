import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_background.dart';
import '../../models/stored_test_model.dart';
import '../../services/tests_repository.dart';
import 'adaptive_test_runner_screen.dart';
import 'test_creator_screen.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key});

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  List<StoredTest> _personalTests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthController>();
    final username = auth.username;
    if (username == null) {
      setState(() {
        _personalTests = [];
        _loading = false;
      });
      return;
    }

    try {
      final tests = await TestsRepository.getPersonalTests(username);
      if (mounted) {
        setState(() {
          _personalTests = tests;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load tests')),
        );
      }
    }
  }

  Future<void> _createTest() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TestCreatorScreen()),
    );
    if (ok == true) {
      _load();
    }
  }

  void _takeTest(StoredTest test) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdaptiveTestRunnerScreen(test: test)),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    final auth = context.watch<AuthController>();
    final canCreate = auth.isAdmin || auth.isTeacher || auth.isStudent;

    return AppBackground(
      padding: Responsive.paddingAll(
        context,
        mobile: 12,
        tablet: 20,
        desktop: 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tests',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create your own tests or take existing ones.',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (canCreate) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: _createTest,
                    icon: const Icon(Icons.add),
                    label: const Text('Create Test'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _personalTests.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.quiz,
                                  size: 48,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No personal tests yet.',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  canCreate
                                      ? 'Create a test or take a group test from your groups.'
                                      : 'Join a group to take tests.',
                                  style: TextStyle(color: colors.textSecondary),
                                  textAlign: TextAlign.center,
                                ),
                                if (canCreate) ...[
                                  const SizedBox(height: 24),
                                  ElevatedButton(
                                    onPressed: _createTest,
                                    child: const Text('Create Test'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _personalTests.length,
                    itemBuilder: (_, i) {
                      final test = _personalTests[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(test.title),
                          subtitle: Text(
                            '${test.questions.length} questions • ${test.timeMinutes} min',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => _takeTest(test),
                          ),
                          onTap: () => _takeTest(test),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
