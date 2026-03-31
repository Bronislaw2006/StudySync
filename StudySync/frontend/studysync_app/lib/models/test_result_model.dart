// test_result_model.dart

class TestResult {
  final String id;
  final DateTime date;
  final int score;
  final int total;
  final String? groupId;
  final String? username;
  final String? userEmail;
  final String? testTitle;
  final String? testId;
  final int timeTakenSeconds;
  final int timeLimitSeconds;
  final Map<String, int>? correctByDifficulty;

  TestResult({
    required this.id,
    required this.date,
    required this.score,
    required this.total,
    this.groupId,
    this.username,
    this.userEmail,
    this.testTitle,
    this.testId,
    this.timeTakenSeconds = 0,
    this.timeLimitSeconds = 0,
    this.correctByDifficulty,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'score': score,
      'total': total,
      if (groupId != null) 'groupId': groupId,
      if (username != null) 'username': username,
      if (userEmail != null) 'userEmail': userEmail,
      if (testTitle != null) 'testTitle': testTitle,
      if (testId != null) 'testId': testId,
      'timeTakenSeconds': timeTakenSeconds,
      'timeLimitSeconds': timeLimitSeconds,
      if (correctByDifficulty != null) 'correctByDifficulty': correctByDifficulty,
    };
  }

  factory TestResult.fromMap(Map<String, dynamic> map) {
    final diff = map['correctByDifficulty'];
    return TestResult(
      id: map['id'] ?? '',
      date: DateTime.parse(map['date']),
      score: map['score'],
      total: map['total'],
      groupId: map['groupId'],
      username: map['username'],
      userEmail: map['userEmail'],
      testTitle: map['testTitle'],
      testId: map['testId'],
      timeTakenSeconds: map['timeTakenSeconds'] ?? 0,
      timeLimitSeconds: map['timeLimitSeconds'] ?? 0,
      correctByDifficulty:
          diff is Map ? Map<String, int>.from(diff) : null,
    );
  }
}
