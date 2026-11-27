import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../models/stored_test_model.dart';
import '../../models/test_question_model.dart';
import '../../models/test_result_model.dart';
import '../../services/tests_repository.dart';

class TestRunnerScreen extends StatefulWidget {
  final StoredTest? test;
  final String? groupId;
  final String? testTitle;

  const TestRunnerScreen({super.key, this.test, this.groupId, this.testTitle});

  @override
  State<TestRunnerScreen> createState() => _TestRunnerScreenState();
}

class _TestRunnerScreenState extends State<TestRunnerScreen> {
  late List<TestQuestion> _questions;
  int _current = 0;
  int _score = 0;
  late int _timeLeft;
  late int _totalTime;
  Timer? _timer;
  String? _username;
  bool _testStarted = false;
  bool _testFinished = false;
  final Map<int, int?> _answers = {};

  @override
  void initState() {
    super.initState();
    _questions = widget.test?.questions ?? [];
    _totalTime = (widget.test?.timeMinutes ?? 15) * 60;
    _timeLeft = _totalTime;

    final auth = Provider.of<AuthController>(context, listen: false);
    _username = auth.username;
  }

  void _startTest() {
    if (_questions.isEmpty) {
      return;
    }
    setState(() => _testStarted = true);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 0) {
        _finish();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  String get _formattedTime {
    final minutes = _timeLeft ~/ 60;
    final seconds = _timeLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _finish() async {
    if (_testFinished) {
      return;
    }

    _timer?.cancel();

    var correct = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) {
        correct++;
      }
    }

    if (mounted) {
      setState(() {
        _score = correct;
        _testFinished = true;
      });
    } else {
      _score = correct;
      _testFinished = true;
    }

    await TestsRepository.saveResult(
      TestResult(
        id: const Uuid().v4(),
        date: DateTime.now(),
        score: _score,
        total: _questions.length,
        groupId: widget.groupId,
        username: _username,
        testTitle: widget.test?.title ?? widget.testTitle ?? 'Test',
        testId: widget.test?.id,
        timeTakenSeconds: (_totalTime - _timeLeft).clamp(0, _totalTime),
        timeLimitSeconds: _totalTime,
      ),
    );
  }

  void _selectAnswer(int index) {
    setState(() {
      _answers[_current] = index;
    });
  }

  void _nextQuestion() {
    if (_current < _questions.length - 1) {
      setState(() => _current++);
    } else {
      _finish();
    }
  }

  void _previousQuestion() {
    if (_current > 0) {
      setState(() => _current--);
    }
  }

  void _submitTest() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Submit Test?'),
        content: const Text(
          'Are you sure you want to submit the test? You cannot change your answers after submission.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _finish();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    final palette = context.watch<ThemeController>().palette;

    if (!_testStarted) {
      return _buildStartScreen(colors, palette);
    }
    if (_testFinished) {
      return _buildResultScreen(colors);
    }
    return _buildTestScreen(colors, palette);
  }

  Widget _buildStartScreen(AppThemeColors colors, AppPalette palette) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: palette.heroGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.quiz, size: 64, color: colors.primary),
                        const SizedBox(height: 24),
                        Text(
                          widget.test?.title ?? widget.testTitle ?? 'Test',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${_questions.length} Questions',
                          style: TextStyle(
                            fontSize: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                        Text(
                          '${widget.test?.timeMinutes ?? 15} Minutes',
                          style: TextStyle(
                            fontSize: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: _questions.isEmpty ? null : _startTest,
                          icon: const Icon(Icons.play_arrow),
                          label: Text(
                            _questions.isEmpty
                                ? 'No Questions Available'
                                : 'Start Test',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTestScreen(AppThemeColors colors, AppPalette palette) {
    final question = _questions[_current];
    final selectedAnswer = _answers[_current];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.test?.title ?? 'Test'),
        backgroundColor: colors.surface,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _timeLeft < 60
                      ? Colors.red
                      : palette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer,
                      color: _timeLeft < 60 ? Colors.white : palette.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formattedTime,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _timeLeft < 60 ? Colors.white : palette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _questions.isEmpty ? 0 : (_current + 1) / _questions.length,
            backgroundColor: colors.card,
            valueColor: AlwaysStoppedAnimation(palette.primary),
            minHeight: 6,
          ),
          Padding(
            padding: Responsive.paddingAll(
              context,
              mobile: 12,
              tablet: 16,
              desktop: 16,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 8,
              spacing: 12,
              children: [
                Text(
                  'Question ${_current + 1} of ${_questions.length}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(
                      question.difficulty,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    question.difficulty.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getDifficultyColor(question.difficulty),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: Responsive.paddingAll(
                context,
                mobile: 12,
                tablet: 16,
                desktop: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        question.question,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(question.options.length, (index) {
                    final isSelected = selectedAnswer == index;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: isSelected
                            ? palette.primary.withValues(alpha: 0.1)
                            : colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => _selectAnswer(index),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? palette.primary
                                    : colors.card,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? palette.primary
                                        : colors.card,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      String.fromCharCode(65 + index),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    question.options[index],
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: palette.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Container(
            padding: Responsive.paddingAll(
              context,
              mobile: 12,
              tablet: 16,
              desktop: 16,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 12,
              children: [
                if (_current > 0)
                  OutlinedButton.icon(
                    onPressed: _previousQuestion,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                  ),
                if (_current < _questions.length - 1)
                  ElevatedButton.icon(
                    onPressed: selectedAnswer != null ? _nextQuestion : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: selectedAnswer != null ? _submitTest : null,
                    icon: const Icon(Icons.check),
                    label: const Text('Submit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.success,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen(AppThemeColors colors) {
    final percentage = _questions.isNotEmpty
        ? (_score / _questions.length * 100).round()
        : 0;

    late final String message;
    late final IconData icon;
    late final Color color;

    if (percentage >= 80) {
      message = 'Excellent!';
      icon = Icons.emoji_events;
      color = Colors.amber;
    } else if (percentage >= 60) {
      message = 'Good Job!';
      icon = Icons.thumb_up;
      color = Colors.green;
    } else if (percentage >= 40) {
      message = 'Keep Practicing!';
      icon = Icons.trending_up;
      color = Colors.orange;
    } else {
      message = 'Need Improvement';
      icon = Icons.school;
      color = Colors.red;
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.2), colors.background],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 80, color: color),
                        const SizedBox(height: 24),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'You scored',
                          style: TextStyle(
                            fontSize: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_score / ${_questions.length}',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        Text(
                          '$percentage%',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Done'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getDifficultyColor(QuestionDifficulty difficulty) {
    switch (difficulty) {
      case QuestionDifficulty.easy:
        return Colors.green;
      case QuestionDifficulty.medium:
        return Colors.orange;
      case QuestionDifficulty.hard:
        return Colors.red;
    }
  }
}
