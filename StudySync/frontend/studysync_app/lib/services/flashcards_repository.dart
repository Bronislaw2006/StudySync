import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/flashcard_model.dart';
import 'firebase_service.dart';

class FlashcardsRepository {
  static const _storageKey = 'flashcards';
  static const _migratedKey = 'flashcards_migrated';
  static const _firebaseTimeout = Duration(seconds: 3);

  static Future<T> _withFirebaseTimeout<T>(Future<T> Function() action) {
    return action().timeout(_firebaseTimeout);
  }

  static Future<List<Flashcard>> getFlashcards() async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyFlashcardsIfNeeded();
          final cards = await FirebaseService.getAllFlashcards();
          cards.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          await _saveLocalFlashcards(cards);
          return cards;
        });
      } catch (_) {
        return _getLocalFlashcards();
      }
    }

    return _getLocalFlashcards();
  }

  static Future<void> saveFlashcards(List<Flashcard> cards) async {
    if (FirebaseService.isAvailable) {
      try {
        await _withFirebaseTimeout(() async {
          await _migrateLegacyFlashcardsIfNeeded();
          final remoteCards = await FirebaseService.getAllFlashcards();
          final desiredIds = cards.map((card) => card.id).toSet();

          for (final card in cards) {
            final existing = remoteCards.any((remote) => remote.id == card.id);
            if (existing) {
              await FirebaseService.updateFlashcard(card);
            } else {
              await FirebaseService.createFlashcard(card);
            }
          }

          for (final remote in remoteCards) {
            if (!desiredIds.contains(remote.id)) {
              await FirebaseService.deleteFlashcard(remote.id);
            }
          }
        });
      } catch (_) {
        // Keep flashcards available locally if Firestore is unavailable.
      }
    }

    await _saveLocalFlashcards(cards);
  }

  static Future<void> _saveLocalFlashcards(List<Flashcard> cards) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(cards.map((e) => e.toMap()).toList());
    await prefs.setString(_storageKey, jsonString);
  }

  static Future<List<Flashcard>> _getLocalFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString == null) {
      return [];
    }

    try {
      final List decoded = json.decode(jsonString);
      final cards = decoded.map((e) => Flashcard.fromMap(e)).toList();
      cards.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return cards;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _migrateLegacyFlashcardsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_migratedKey) == true) {
      return;
    }

    final localCards = await _getLocalFlashcards();
    for (final card in localCards) {
      final existing = await FirebaseService.getFlashcardById(card.id);
      if (existing == null) {
        await FirebaseService.createFlashcard(card);
      }
    }

    await prefs.setBool(_migratedKey, true);
  }
}
