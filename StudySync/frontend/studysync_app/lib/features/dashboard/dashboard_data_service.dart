import '../../services/notes_repository.dart';
import '../../services/flashcards_repository.dart';
import '../../services/tests_repository.dart';

class DashboardStats {
  final int notesCount;
  final int flashcardsCount;
  final double averageScore;

  DashboardStats({
    required this.notesCount,
    required this.flashcardsCount,
    required this.averageScore,
  });
}

class DashboardDataService {
  static Future<DashboardStats> loadStats() async {
    // 📁 NOTES (count files + text notes across all folders)
    final folders = await NotesRepository.getFolders();

    int notesCount = 0;
    for (final folder in folders) {
      notesCount += folder.files.length;
      notesCount += folder.notes.length;
    }

    // 🃏 FLASHCARDS
    final flashcards = await FlashcardsRepository.getFlashcards();

    // 🧪 TESTS
    final history = await TestsRepository.getHistory();
    double avgScore = 0;

    if (history.isNotEmpty) {
      final totalScore =
          history.fold<int>(0, (s, r) => s + r.score);
      final totalPossible =
          history.fold<int>(0, (s, r) => s + r.total);

      avgScore = totalPossible == 0
          ? 0
          : (totalScore / totalPossible) * 100;
    }

    return DashboardStats(
      notesCount: notesCount,
      flashcardsCount: flashcards.length,
      averageScore: avgScore,
    );
  }
}
