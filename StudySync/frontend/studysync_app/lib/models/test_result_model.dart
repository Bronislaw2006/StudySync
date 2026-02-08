class TestResult {
  final DateTime date;
  final int score;
  final int total;

  TestResult({
    required this.date,
    required this.score,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'score': score,
      'total': total,
    };
  }

  factory TestResult.fromMap(Map<String, dynamic> map) {
    return TestResult(
      date: DateTime.parse(map['date']),
      score: map['score'],
      total: map['total'],
    );
  }
}
