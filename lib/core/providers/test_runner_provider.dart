import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../models/test_question_model.dart';
import '../../models/test_result_model.dart';
import '../../services/tests_repository.dart';

class TestRunnerProvider extends ChangeNotifier {
  List<TestQuestion> questions = [];
  int current = 0;
  int score = 0;
  int timeLeft = 0;
  int totalTime = 0;
  bool testStarted = false;
  bool testFinished = false;
  Map<int, int?> answers = {};
  Timer? _timer;

  String? _username;
  String? _groupId;
  String? _testTitle;
  String? _testId;

  void initialize(
    List<TestQuestion> q,
    int minutes,
    String? username, {
    String? groupId,
    String? testTitle,
    String? testId,
  }) {
    questions = q;
    current = 0;
    score = 0;
    totalTime = minutes * 60;
    timeLeft = totalTime;
    testStarted = false;
    testFinished = false;
    answers = {};
    _username = username;
    _groupId = groupId;
    _testTitle = testTitle;
    _testId = testId;
    _timer?.cancel();
    notifyListeners();
  }

  void startTest() {
    if (testStarted || questions.isEmpty) {
      return;
    }

    testStarted = true;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft <= 0) {
        finish();
        return;
      }

      timeLeft--;
      notifyListeners();
    });
  }

  String get formattedTime {
    final minutes = timeLeft ~/ 60;
    final seconds = timeLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> finish() async {
    if (testFinished) {
      return;
    }

    _timer?.cancel();
    int correct = 0;
    for (int i = 0; i < questions.length; i++) {
      if (answers[i] == questions[i].correctIndex) {
        correct++;
      }
    }

    score = correct;
    testFinished = true;
    notifyListeners();

    await TestsRepository.saveResult(
      TestResult(
        id: const Uuid().v4(),
        date: DateTime.now(),
        score: score,
        total: questions.length,
        groupId: _groupId,
        username: _username,
        testTitle: _testTitle ?? 'Test',
        testId: _testId,
        timeTakenSeconds: totalTime - timeLeft,
        timeLimitSeconds: totalTime,
      ),
    );
  }

  void selectAnswer(int index) {
    answers[current] = index;
    notifyListeners();
  }

  void nextQuestion() {
    if (current < questions.length - 1) {
      current++;
      notifyListeners();
      return;
    }

    finish();
  }

  void previousQuestion() {
    if (current <= 0) {
      return;
    }

    current--;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
