// stored_test_model.dart

import 'test_question_model.dart';

class StoredTest {
  final String id;
  final String title;
  final String creatorUsername;
  final String? creatorEmail;
  final String? groupId;
  final List<TestQuestion> questions;
  final int timeMinutes;
  final DateTime createdAt;
  final bool allowStudentViewResults;
  final bool allowStudentViewClassCharts;
  final String source;  // 'manual' | 'csv'

  StoredTest({
    required this.id,
    required this.title,
    required this.creatorUsername,
    this.creatorEmail,
    this.groupId,
    required this.questions,
    required this.timeMinutes,
    required this.createdAt,
    this.allowStudentViewResults = true,
    this.allowStudentViewClassCharts = true,
    this.source = 'manual',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'creatorUsername': creatorUsername,
      'creatorEmail': creatorEmail,
      'groupId': groupId,
      'questions': questions.map((q) => q.toMap()).toList(),
      'timeMinutes': timeMinutes,
      'createdAt': createdAt.toIso8601String(),
      'allowStudentViewResults': allowStudentViewResults,
      'allowStudentViewClassCharts': allowStudentViewClassCharts,
      'source': source,
    };
  }

  factory StoredTest.fromMap(Map<String, dynamic> map) {
    final qList = map['questions'];
    return StoredTest(
      id: map['id'],
      title: map['title'],
      creatorUsername: map['creatorUsername'] ?? '',
      creatorEmail: map['creatorEmail'],
      groupId: map['groupId'],
      questions: qList is List
          ? (qList)
              .map((e) => TestQuestion.fromMap(e as Map<String, dynamic>))
              .toList()
          : <TestQuestion>[],
      timeMinutes: map['timeMinutes'] ?? 15,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      allowStudentViewResults: map['allowStudentViewResults'] ?? true,
      allowStudentViewClassCharts: map['allowStudentViewClassCharts'] ?? true,
      source: map['source'] ?? 'manual',
    );
  }
}
