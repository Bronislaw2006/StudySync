import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/test_question_model.dart';
import '../../models/test_result_model.dart';
import '../../services/tests_repository.dart';

class TestRunnerScreen extends StatefulWidget {
  const TestRunnerScreen({super.key});

  @override
  State<TestRunnerScreen> createState() => _TestRunnerScreenState();
}

class _TestRunnerScreenState extends State<TestRunnerScreen> {
  final _questions = [
    TestQuestion(
      id: const Uuid().v4(),
      question: 'Flutter is primarily used for?',
      options: ['Web', 'Mobile', 'Desktop', 'All of the above'],
      correctIndex: 3,
    ),
    TestQuestion(
      id: const Uuid().v4(),
      question: 'Which language does Flutter use?',
      options: ['Java', 'Kotlin', 'Dart', 'Swift'],
      correctIndex: 2,
    ),
  ];

  int _current = 0;
  int _score = 0;
  int _timeLeft = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft == 0) {
        _finish();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    await TestsRepository.saveResult(
      TestResult(
        date: DateTime.now(),
        score: _score,
        total: _questions.length,
      ),
    );
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Test completed! Score: $_score/${_questions.length}',
          ),
        ),
      );
    }
  }

  void _answer(int index) {
    if (index == _questions[_current].correctIndex) {
      _score++;
    }

    if (_current < _questions.length - 1) {
      setState(() => _current++);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_current];

    return Scaffold(
      appBar: AppBar(
        title: Text('Time left: $_timeLeft s'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q.question,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(
              q.options.length,
              (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  onPressed: () => _answer(i),
                  child: Text(q.options[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
