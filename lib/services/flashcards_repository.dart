//flashcards_repositories.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/flashcard_model.dart';

class FlashcardsRepository {
  static const _storageKey = 'flashcards';

  static Future<List<Flashcard>> getFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString == null) return [];

    final List decoded = json.decode(jsonString);
    return decoded.map((e) => Flashcard.fromMap(e)).toList();
  }

  static Future<void> saveFlashcards(List<Flashcard> cards) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString =
        json.encode(cards.map((e) => e.toMap()).toList());
    await prefs.setString(_storageKey, jsonString);
  }
}
