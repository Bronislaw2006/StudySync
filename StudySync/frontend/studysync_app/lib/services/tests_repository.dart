// tests_repository.dart

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/stored_test_model.dart';
import '../models/test_result_model.dart';

class TestsRepository {
  static const _testsKey = 'stored_tests_v1';
  static const _resultsKey = 'test_results_v1';

  // ----- Stored Tests -----

  static Future<List<StoredTest>> getStoredTests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_testsKey);
    if (raw == null) return [];
    try {
      final list = json.decode(raw) as List;
      return list
          .map((e) => StoredTest.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveTests(List<StoredTest> tests) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _testsKey,
      json.encode(tests.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> saveTest(StoredTest test) async {
    final tests = await getStoredTests();
    final idx = tests.indexWhere((t) => t.id == test.id);
    if (idx >= 0) {
      tests[idx] = test;
    } else {
      tests.add(test);
    }
    await _saveTests(tests);
  }

  static Future<StoredTest?> getTestById(String testId) async {
    final tests = await getStoredTests();
    try {
      return tests.firstWhere((t) => t.id == testId);
    } catch (_) {
      return null;
    }
  }

  static Future<List<StoredTest>> getPersonalTests(String username) async {
    final tests = await getStoredTests();
    return tests
        .where((t) =>
            t.groupId == null && t.creatorUsername == username)
        .toList();
  }

  static Future<List<StoredTest>> getGroupTests(String groupId) async {
    final tests = await getStoredTests();
    return tests.where((t) => t.groupId == groupId).toList();
  }

  static Future<void> deleteTest(String testId) async {
    final tests = await getStoredTests();
    tests.removeWhere((t) => t.id == testId);
    await _saveTests(tests);
  }

  // ----- Results -----

  static Future<List<TestResult>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_resultsKey);
    if (raw == null) return [];
    try {
      final list = json.decode(raw) as List;
      return list
          .map((e) => TestResult.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveResult(TestResult result) async {
    final history = await getHistory();
    final r = result.id.isEmpty
        ? TestResult(
            id: const Uuid().v4(),
            date: result.date,
            score: result.score,
            total: result.total,
            groupId: result.groupId,
            username: result.username,
            testTitle: result.testTitle,
            testId: result.testId,
            timeTakenSeconds: result.timeTakenSeconds,
            timeLimitSeconds: result.timeLimitSeconds,
            correctByDifficulty: result.correctByDifficulty,
          )
        : result;
    history.add(r);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _resultsKey,
      json.encode(history.map((e) => e.toMap()).toList()),
    );
  }

  static Future<List<TestResult>> getResultsForGroup(String groupId) async {
    final history = await getHistory();
    return history.where((r) => r.groupId == groupId).toList();
  }

  static Future<List<TestResult>> getResultsForTest(String testId) async {
    final history = await getHistory();
    return history.where((r) => r.testId == testId).toList();
  }

  static Future<List<TestResult>> getResultsForUser(String username) async {
    final history = await getHistory();
    return history.where((r) => r.username == username).toList();
  }

  // ----- CSV Export -----

  static Future<String> exportResultsToCsv(
      List<TestResult> results, String testTitle) async {
    final sb = StringBuffer();
    sb.writeln('Student,Score,Total,Percentage,Date,Time Taken (sec)');
    for (final r in results) {
      final pct = r.total > 0 ? (r.score / r.total * 100).toStringAsFixed(1) : '0';
      sb.writeln(
        '"${r.username ?? "Unknown"}",${r.score},${r.total},$pct,${r.date.toIso8601String()},${r.timeTakenSeconds}',
      );
    }
    return sb.toString();
  }

  static Future<File?> saveCsvToFile(String csvContent, String filename) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsString(csvContent);
      return file;
    } catch (_) {
      return null;
    }
  }
}
 