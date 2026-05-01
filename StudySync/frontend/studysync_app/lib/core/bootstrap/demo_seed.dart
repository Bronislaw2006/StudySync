import 'package:flutter/foundation.dart';

import '../../models/flashcard_model.dart';
import '../../models/groups_model.dart';
import '../../models/stored_test_model.dart';
import '../../models/test_question_model.dart';
import '../../models/test_result_model.dart';
import '../../services/flashcards_repository.dart';
import '../../services/firebase_service.dart';
import '../../services/groups_repository.dart';
import '../../services/notes_repository.dart';
import '../../services/tests_repository.dart';

class DemoSeed {
  static Future<void> ensureSeeded() async {
    if (!kDebugMode || FirebaseService.isAvailable) {
      return;
    }

    await _seedNotes();
    await _seedFlashcards();
    await _seedGroups();
    await _seedTestsAndResults();
  }

  static Future<void> _seedNotes() async {
    final folders = await NotesRepository.getFolders();
    if (folders.isNotEmpty) {
      return;
    }

    await NotesRepository.createFolder(
      NotesFolder(
        id: 'demo-folder',
        name: 'Getting Started',
        ownerUsername: 'demo_student',
        createdAt: DateTime.now(),
        files: const [],
        notes: [
          FolderNote(
            id: 'demo-note',
            content: 'Welcome to StudySync. This folder is seeded for emulator testing.',
            createdAt: DateTime.now(),
          ),
        ],
      ),
    );
  }

  static Future<void> _seedFlashcards() async {
    final cards = await FlashcardsRepository.getFlashcards();
    if (cards.isNotEmpty) {
      return;
    }

    await FlashcardsRepository.saveFlashcards([
      Flashcard(
        id: 'flashcard-1',
        question: 'What does HTTP stand for?',
        answer: 'HyperText Transfer Protocol',
        createdAt: DateTime.now(),
      ),
      Flashcard(
        id: 'flashcard-2',
        question: 'What is 2 + 2?',
        answer: '4',
        createdAt: DateTime.now(),
      ),
    ]);
  }

  static Future<void> _seedGroups() async {
    final groups = await GroupsRepository.getGroups();
    if (groups.isNotEmpty) {
      return;
    }

    await GroupsRepository.createGroup(
      StudyGroup(
        id: 'demo-group',
        name: 'Demo Study Group',
        teacherUsername: 'demo_teacher',
        studentUsernames: const ['demo_student'],
        posts: [
          GroupPost(
            id: 'post-1',
            content: 'Welcome to the demo group. Start by exploring the dashboard.',
            createdAt: DateTime.now(),
          ),
        ],
        tests: const [],
        materials: const [],
        createdAt: DateTime.now(),
        joinCode: 'DEMO01',
      ),
    );
  }

  static Future<void> _seedTestsAndResults() async {
    final tests = await TestsRepository.getStoredTests();
    if (tests.isEmpty) {
      await TestsRepository.saveTest(
        StoredTest(
          id: 'demo-test',
          title: 'Demo Quiz',
          creatorUsername: 'demo_teacher',
          questions: [
            TestQuestion(
              id: 'q1',
              question: 'Which language is used by Flutter?',
              options: ['Dart', 'Java', 'Kotlin', 'Swift'],
              correctIndex: 0,
              difficulty: QuestionDifficulty.easy,
            ),
            TestQuestion(
              id: 'q2',
              question: 'Which widget is immutable by design?',
              options: ['StatefulWidget', 'StatelessWidget', 'InheritedWidget', 'Navigator'],
              correctIndex: 1,
              difficulty: QuestionDifficulty.medium,
            ),
          ],
          timeMinutes: 10,
          createdAt: DateTime.now(),
        ),
      );
    }

    final history = await TestsRepository.getHistory();
    if (history.isNotEmpty) {
      return;
    }

    await TestsRepository.saveResult(
        TestResult(
          id: 'result-1',
          date: DateTime.now(),
        score: 2,
        total: 2,
        groupId: 'demo-group',
          username: 'demo_student',
          testTitle: 'Demo Quiz',
        testId: 'demo-test',
        timeTakenSeconds: 95,
        timeLimitSeconds: 600,
        correctByDifficulty: const {
          'easy': 1,
          'medium': 1,
          'hard': 0,
        },
      ),
    );
  }
}
