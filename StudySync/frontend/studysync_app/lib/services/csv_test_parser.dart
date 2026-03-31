// csv_test_parser.dart

import 'package:uuid/uuid.dart';

import '../models/test_question_model.dart';

/// CSV format: question, opt1, opt2, opt3, opt4, correctIndex (0-3), difficulty (easy|medium|hard)
/// Example: "What is 2+2?","3","4","5","6",1,"easy"
class CsvTestParser {
  static List<TestQuestion> parse(String csvContent) {
    final lines = csvContent
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();

    final questions = <TestQuestion>[];
    const uuid = Uuid();

    for (final line in lines) {
      final row = _parseCsvLine(line);
      if (row.length < 6) continue;

      final question = row[0].trim();
      if (question.isEmpty) continue;

      final opts = [
        row.length > 1 ? row[1].trim() : '',
        row.length > 2 ? row[2].trim() : '',
        row.length > 3 ? row[3].trim() : '',
        row.length > 4 ? row[4].trim() : '',
      ].where((o) => o.isNotEmpty).toList();

      if (opts.length < 2) continue;

      final correctIndex = int.tryParse(row[5].trim()) ?? 0;
      final clampedIndex = correctIndex.clamp(0, opts.length - 1);

      final diffStr = row.length > 6 ? row[6].trim().toLowerCase() : 'medium';
      QuestionDifficulty diff = QuestionDifficulty.medium;
      if (diffStr == 'easy') diff = QuestionDifficulty.easy;
      if (diffStr == 'hard') diff = QuestionDifficulty.hard;

      questions.add(TestQuestion(
        id: uuid.v4(),
        question: question,
        options: opts,
        correctIndex: clampedIndex,
        difficulty: diff,
      ));
    }

    return questions;
  }

  static List<String> _parseCsvLine(String line) {
    final result = <String>[];
    var i = 0;
    final sb = StringBuffer();

    while (i < line.length) {
      if (line[i] == '"') {
        i++;
        while (i < line.length) {
          if (line[i] == '"') {
            i++;
            if (i < line.length && line[i] == '"') {
              sb.write('"');
              i++;
            } else {
              break;
            }
          } else {
            sb.write(line[i]);
            i++;
          }
        }
        result.add(sb.toString());
        sb.clear();
        while (i < line.length && line[i] == ',') { i++; }
        if (i < line.length && line[i] == ' ') i++;
      } else if (line[i] == ',') {
        result.add(sb.toString());
        sb.clear();
        i++;
      } else {
        sb.write(line[i]);
        i++;
      }
    }
    result.add(sb.toString());
    return result;
  }
} 
