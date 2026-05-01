import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/stored_test_model.dart';
import '../models/test_result_model.dart';
import 'firebase_service.dart';

class TestsRepository {
  static const _testsKey = 'stored_tests_v1';
  static const _resultsKey = 'test_results_v1';
  static const _testsMigratedKey = 'stored_tests_v1_migrated';
  static const _resultsMigratedKey = 'test_results_v1_migrated';
  static const _firebaseTimeout = Duration(seconds: 3);

  static Future<T> _withFirebaseTimeout<T>(Future<T> Function() action) {
    return action().timeout(_firebaseTimeout);
  }

  static Future<List<StoredTest>> getStoredTests() async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyTestsIfNeeded();
          final remoteTests = await FirebaseService.getAllTests();
          final tests = _mergeTests(await _getLocalTests(), remoteTests);
          tests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          await _saveLocalTests(tests);
          return tests;
        });
      } catch (_) {
        return _getLocalTests();
      }
    }

    return _getLocalTests();
  }

  static Future<void> saveTest(StoredTest test) async {
    if (FirebaseService.isAvailable) {
      try {
        await _withFirebaseTimeout(() async {
          await _migrateLegacyTestsIfNeeded();
          final existing = await FirebaseService.getTestById(test.id);
          if (existing == null) {
            await FirebaseService.createTest(test);
          } else {
            await FirebaseService.updateTest(test);
          }
        });
      } catch (_) {
        // Keep the test available locally if Firestore is unavailable.
      }
    }

    final tests = await _getLocalTests();
    final idx = tests.indexWhere((t) => t.id == test.id);
    if (idx >= 0) {
      tests[idx] = test;
    } else {
      tests.add(test);
    }
    await _saveLocalTests(tests);
  }

  static Future<StoredTest?> getTestById(String testId) async {
    if (FirebaseService.isAvailable) {
      try {
        final test = await _withFirebaseTimeout(() async {
          await _migrateLegacyTestsIfNeeded();
          return FirebaseService.getTestById(testId);
        });
        if (test != null) {
          return test;
        }
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final tests = await _getLocalTests();
    try {
      return tests.firstWhere((t) => t.id == testId);
    } catch (_) {
      return null;
    }
  }

  static Future<List<StoredTest>> getPersonalTests(String username) async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyTestsIfNeeded();
          final remoteTests = await FirebaseService.getPersonalTests(username);
          final tests = _mergeTests(await _getLocalTests(), remoteTests)
              .where((t) => t.groupId == null && t.creatorUsername == username)
              .toList();
          tests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return tests;
        });
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final tests = await _getLocalTests();
    return tests
        .where((t) => t.groupId == null && t.creatorUsername == username)
        .toList();
  }

  static Future<List<StoredTest>> getGroupTests(String groupId) async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyTestsIfNeeded();
          final remoteTests = await FirebaseService.getGroupTests(groupId);
          final tests = _mergeTests(await _getLocalTests(), remoteTests)
              .where((t) => t.groupId == groupId)
              .toList();
          tests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return tests;
        });
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final tests = await _getLocalTests();
    return tests.where((t) => t.groupId == groupId).toList();
  }

  static Future<void> deleteTest(String testId) async {
    if (FirebaseService.isAvailable) {
      try {
        await _migrateLegacyTestsIfNeeded();
        await FirebaseService.deleteTest(testId);
      } catch (_) {
        // Fall through to local deletion.
      }
    }

    final tests = await _getLocalTests();
    tests.removeWhere((t) => t.id == testId);
    await _saveLocalTests(tests);
  }

  static Future<List<TestResult>> getHistory() async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyResultsIfNeeded();
          final remoteResults = await FirebaseService.getAllTestResults();
          final results = _mergeResults(await _getLocalResults(), remoteResults);
          results.sort((a, b) => b.date.compareTo(a.date));
          await _saveLocalResults(results);
          return results;
        });
      } catch (_) {
        return _getLocalResults();
      }
    }

    return _getLocalResults();
  }

  static Future<void> saveResult(TestResult result) async {
    final normalized = _normalizedResult(result);
    if (FirebaseService.isAvailable) {
      try {
        await _withFirebaseTimeout(() async {
          await _migrateLegacyResultsIfNeeded();
          await FirebaseService.saveTestResult(normalized);
        });
      } catch (_) {
        // Keep the result available locally if Firestore is unavailable.
      }
    }

    final history = await _getLocalResults();
    history.add(normalized);
    await _saveLocalResults(history);
  }

  static Future<List<TestResult>> getResultsForGroup(String groupId) async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyResultsIfNeeded();
          final remoteResults = await FirebaseService.getResultsForGroup(groupId);
          final results = _mergeResults(await _getLocalResults(), remoteResults)
              .where((r) => r.groupId == groupId)
              .toList();
          results.sort((a, b) => b.date.compareTo(a.date));
          return results;
        });
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final history = await _getLocalResults();
    return history.where((r) => r.groupId == groupId).toList();
  }

  static Future<List<TestResult>> getResultsForTest(String testId) async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyResultsIfNeeded();
          final remoteResults = await FirebaseService.getResultsForTest(testId);
          final results = _mergeResults(await _getLocalResults(), remoteResults)
              .where((r) => r.testId == testId)
              .toList();
          results.sort((a, b) => b.date.compareTo(a.date));
          return results;
        });
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final history = await _getLocalResults();
    return history.where((r) => r.testId == testId).toList();
  }

  static Future<List<TestResult>> getResultsForUser(String username) async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyResultsIfNeeded();
          final remoteResults = await FirebaseService.getTestResults(username);
          final results = _mergeResults(await _getLocalResults(), remoteResults)
              .where((r) => r.username == username)
              .toList();
          results.sort((a, b) => b.date.compareTo(a.date));
          return results;
        });
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final history = await _getLocalResults();
    return history.where((r) => r.username == username).toList();
  }

  static Future<String> exportResultsToCsv(
    List<TestResult> results,
    String testTitle,
  ) async {
    if (FirebaseService.isAvailable) {
      return FirebaseService.exportResultsToCsv(results, testTitle);
    }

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

  static Future<List<StoredTest>> _getLocalTests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_testsKey);
    if (raw == null) {
      return [];
    }
    try {
      final list = json.decode(raw) as List;
      final tests = list
          .map((e) => StoredTest.fromMap(e as Map<String, dynamic>))
          .toList();
      tests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tests;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveLocalTests(List<StoredTest> tests) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _testsKey,
      json.encode(tests.map((e) => e.toMap()).toList()),
    );
  }

  static Future<List<TestResult>> _getLocalResults() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_resultsKey);
    if (raw == null) {
      return [];
    }
    try {
      final list = json.decode(raw) as List;
      final results = list
          .map((e) => TestResult.fromMap(e as Map<String, dynamic>))
          .toList();
      results.sort((a, b) => b.date.compareTo(a.date));
      return results;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveLocalResults(List<TestResult> results) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _resultsKey,
      json.encode(results.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> _migrateLegacyTestsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_testsMigratedKey) == true) {
      return;
    }

    final localTests = await _getLocalTests();
    for (final test in localTests) {
      final existing = await FirebaseService.getTestById(test.id);
      if (existing == null) {
        await FirebaseService.createTest(test);
      }
    }

    await prefs.setBool(_testsMigratedKey, true);
  }

  static TestResult _normalizedResult(TestResult result) {
    if (result.id.isNotEmpty) {
      return result;
    }

    return TestResult(
      id: const Uuid().v4(),
      date: result.date,
      score: result.score,
      total: result.total,
      groupId: result.groupId,
      username: result.username,
      userEmail: result.userEmail,
      testTitle: result.testTitle,
      testId: result.testId,
      timeTakenSeconds: result.timeTakenSeconds,
      timeLimitSeconds: result.timeLimitSeconds,
      correctByDifficulty: result.correctByDifficulty,
    );
  }

  static List<StoredTest> _mergeTests(
    List<StoredTest> localTests,
    List<StoredTest> remoteTests,
  ) {
    final merged = <String, StoredTest>{
      for (final test in localTests) test.id: test,
    };
    for (final test in remoteTests) {
      merged[test.id] = test;
    }
    return merged.values.toList();
  }

  static List<TestResult> _mergeResults(
    List<TestResult> localResults,
    List<TestResult> remoteResults,
  ) {
    final merged = <String, TestResult>{
      for (final result in localResults) result.id: result,
    };
    for (final result in remoteResults) {
      merged[result.id] = result;
    }
    return merged.values.toList();
  }

  static Future<void> _migrateLegacyResultsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_resultsMigratedKey) == true) {
      return;
    }

    final localResults = await _getLocalResults();
    for (final result in localResults) {
      await FirebaseService.saveTestResult(
        result.id.isEmpty
            ? TestResult(
                id: const Uuid().v4(),
                date: result.date,
                score: result.score,
                total: result.total,
                groupId: result.groupId,
                username: result.username,
                userEmail: result.userEmail,
                testTitle: result.testTitle,
                testId: result.testId,
                timeTakenSeconds: result.timeTakenSeconds,
                timeLimitSeconds: result.timeLimitSeconds,
                correctByDifficulty: result.correctByDifficulty,
              )
            : result,
      );
    }

    await prefs.setBool(_resultsMigratedKey, true);
  }
}
