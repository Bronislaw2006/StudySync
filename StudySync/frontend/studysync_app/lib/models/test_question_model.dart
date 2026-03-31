// test_question_model.dart

enum QuestionDifficulty { easy, medium, hard }

class TestQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final QuestionDifficulty difficulty;

  TestQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.difficulty = QuestionDifficulty.medium,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'difficulty': difficulty.name,
    };
  }

  factory TestQuestion.fromMap(Map<String, dynamic> map) {
    return TestQuestion(
      id: map['id'],
      question: map['question'],
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correctIndex'] ?? 0,
      difficulty: _parseDifficulty(map['difficulty']),
    );
  }

  static QuestionDifficulty _parseDifficulty(dynamic v) {
    if (v == null) return QuestionDifficulty.medium;
    final s = v.toString().toLowerCase();
    if (s == 'easy') return QuestionDifficulty.easy;
    if (s == 'hard') return QuestionDifficulty.hard;
    return QuestionDifficulty.medium;
  }
}
