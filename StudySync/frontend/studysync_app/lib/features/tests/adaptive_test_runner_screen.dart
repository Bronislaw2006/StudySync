import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/auth/auth_controller.dart';
import '../../models/stored_test_model.dart';
import '../../models/test_question_model.dart';
import '../../models/test_result_model.dart';
import '../../services/tests_repository.dart';

class AdaptiveTestRunnerScreen extends StatefulWidget {
  final StoredTest test;
  final String? groupId;

  const AdaptiveTestRunnerScreen({
    super.key,
    required this.test,
    this.groupId,
  });

  @override
  State<AdaptiveTestRunnerScreen> createState() =>
      _AdaptiveTestRunnerScreenState();
}

class _AdaptiveTestRunnerScreenState extends State<AdaptiveTestRunnerScreen> {
  late List<TestQuestion> _easyPool;
  late List<TestQuestion> _mediumPool;
  late List<TestQuestion> _hardPool;
  TestQuestion? _currentQuestion;
  int _questionsAnswered = 0;
  int _score = 0;
  int _timeLeft = 0;
  int _elapsedSeconds = 0;
  int _questionStartSeconds = 0;
  Timer? _timer;
  Timer? _perQuestionTimer;
  String? _username;
  final Map<String, int> _correctByDiff = {};
  QuestionDifficulty _currentDifficulty = QuestionDifficulty.medium;
  bool? _lastCorrect;
  int _lastResponseSeconds = 0;
  bool _isFinished = false;

  static const int _quickThreshold = 8;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthController>(context, listen: false);
    _username = auth.username;
    _partitionPools();
    _timeLeft = widget.test.timeMinutes * 60;
    _pickNextQuestion();
    if (_currentQuestion != null) {
      _startTimers();
    }
  }

  void _partitionPools() {
    _easyPool = widget.test.questions
        .where((question) => question.difficulty == QuestionDifficulty.easy)
        .toList()
      ..shuffle();
    _mediumPool = widget.test.questions
        .where((question) => question.difficulty == QuestionDifficulty.medium)
        .toList()
      ..shuffle();
    _hardPool = widget.test.questions
        .where((question) => question.difficulty == QuestionDifficulty.hard)
        .toList()
      ..shuffle();
  }

  TestQuestion? _popFromPool(QuestionDifficulty difficulty) {
    List<TestQuestion> pool;
    if (difficulty == QuestionDifficulty.easy) {
      pool = _easyPool;
    } else if (difficulty == QuestionDifficulty.medium) {
      pool = _mediumPool;
    } else {
      pool = _hardPool;
    }

    if (pool.isEmpty) {
      return null;
    }
    return pool.removeAt(0);
  }

  void _pickNextQuestion() {
    TestQuestion? question;
    if (_lastCorrect == null) {
      question = _popFromPool(QuestionDifficulty.medium) ??
          _popFromPool(QuestionDifficulty.easy) ??
          _popFromPool(QuestionDifficulty.hard);
      _currentDifficulty = question?.difficulty ?? QuestionDifficulty.medium;
    } else {
      if (_lastCorrect!) {
        if (_currentDifficulty == QuestionDifficulty.hard ||
            _lastResponseSeconds > _quickThreshold) {
          question = _popFromPool(QuestionDifficulty.medium) ??
              _popFromPool(QuestionDifficulty.easy) ??
              _popFromPool(QuestionDifficulty.hard);
        } else if (_lastResponseSeconds <= _quickThreshold &&
            _currentDifficulty != QuestionDifficulty.hard) {
          question = _popFromPool(QuestionDifficulty.hard) ??
              _popFromPool(QuestionDifficulty.medium) ??
              _popFromPool(QuestionDifficulty.easy);
        } else {
          question = _popFromPool(_currentDifficulty) ??
              _popFromPool(QuestionDifficulty.medium) ??
              _popFromPool(QuestionDifficulty.easy) ??
              _popFromPool(QuestionDifficulty.hard);
        }
      } else {
        question = _popFromPool(QuestionDifficulty.easy) ??
            _popFromPool(QuestionDifficulty.medium) ??
            _popFromPool(QuestionDifficulty.hard);
      }
      _currentDifficulty = question?.difficulty ?? QuestionDifficulty.medium;
    }

    setState(() {
      _currentQuestion = question;
      _questionStartSeconds = 0;
    });
  }

  void _startTimers() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 0) {
        _finish();
        return;
      }
      setState(() {
        _timeLeft--;
        _elapsedSeconds++;
      });
    });
    _perQuestionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _questionStartSeconds++);
    });
  }

  Future<void> _finish() async {
    if (_isFinished) return;
    _isFinished = true;
    _timer?.cancel();
    _perQuestionTimer?.cancel();

    await TestsRepository.saveResult(
      TestResult(
        id: const Uuid().v4(),
        date: DateTime.now(),
        score: _score,
        total: _questionsAnswered,
        groupId: widget.groupId,
        username: _username,
        testTitle: widget.test.title,
        testId: widget.test.id,
        timeTakenSeconds: _elapsedSeconds,
        timeLimitSeconds: widget.test.timeMinutes * 60,
        correctByDifficulty: Map.from(_correctByDiff),
      ),
    );

    if (!mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Test completed! Score: $_score/$_questionsAnswered'),
      ),
    );
  }

  void _answer(int index) {
    if (_currentQuestion == null) {
      return;
    }

    final question = _currentQuestion!;
    final correct = index == question.correctIndex;
    if (correct) {
      _score++;
      _correctByDiff[question.difficulty.name] =
          (_correctByDiff[question.difficulty.name] ?? 0) + 1;
    }

    _lastCorrect = correct;
    _lastResponseSeconds = _questionStartSeconds;
    _questionsAnswered++;

    final totalAvailable = _easyPool.length + _mediumPool.length + _hardPool.length;
    if (totalAvailable == 0) {
      _finish();
      return;
    }

    _pickNextQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _perQuestionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;

    if (question == null) {
      return const Scaffold(
        body: Center(
          child: Text('No questions available'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.test.title} • Time: $_timeLeft s'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: widget.test.timeMinutes == 0
                    ? 0
                    : _timeLeft / (widget.test.timeMinutes * 60),
                minHeight: 6,
              ),
              const SizedBox(height: 16),
              Text(
                'Question ${_questionsAnswered + 1} • ${question.difficulty.name} • Score: $_score',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: List.generate(
                    question.options.length,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ElevatedButton(
                        onPressed: () => _answer(index),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          alignment: Alignment.centerLeft,
                        ),
                        child: Text(question.options[index]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
