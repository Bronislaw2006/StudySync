import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/test_result_model.dart';

class TestsRepository {
  static const _historyKey = 'test_history';

  static Future<List<TestResult>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_historyKey);
    if (jsonString == null) return [];

    final List decoded = json.decode(jsonString);
    return decoded.map((e) => TestResult.fromMap(e)).toList();
  }

  static Future<void> saveResult(TestResult result) async {
    final history = await getHistory();
    history.add(result);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      json.encode(history.map((e) => e.toMap()).toList()),
    );
  }
}
