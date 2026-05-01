//dashboard_data_service.dart
import '../../services/notes_repository.dart';
import '../../services/flashcards_repository.dart';
import '../../services/tests_repository.dart';
import '../../services/groups_repository.dart';
import '../../core/auth/auth_controller.dart';
import '../../models/flashcard_model.dart';
import '../../models/groups_model.dart';
import '../../models/test_result_model.dart';

class DashboardStats {
  final int notesCount;
  final int flashcardsCount;
  final double averageScore;
  final int totalGroups;
  final int totalMaterials;
  final int totalAnnouncements;
  final int totalTestsTaken;
  final int myGroups;
  final int myTestsTaken;
  final double myAverageScore;

  DashboardStats({
    required this.notesCount,
    required this.flashcardsCount,
    required this.averageScore,
    required this.totalGroups,
    required this.totalMaterials,
    required this.totalAnnouncements,
    required this.totalTestsTaken,
    required this.myGroups,
    required this.myTestsTaken,
    required this.myAverageScore,
  });
}

class DashboardDataService {
  static Future<DashboardStats> loadStats(
    String? username,
    UserRole? role,
  ) async {
    final loaded = await Future.wait<Object>([
      NotesRepository.getFolders(ownerUsername: username),
      FlashcardsRepository.getFlashcards(),
      GroupsRepository.getGroups(),
      TestsRepository.getHistory(),
    ]);
    // 📁 NOTES (count files + text notes across all folders)
    final folders = loaded[0] as List<NotesFolder>;

    int notesCount = 0;
    for (final folder in folders) {
      notesCount += folder.files.length;
      notesCount += folder.notes.length;
    }

    // 🃏 FLASHCARDS
    final flashcards = loaded[1] as List<Flashcard>;

    // 👥 GROUPS, MATERIALS, ANNOUNCEMENTS
    final groups = loaded[2] as List<StudyGroup>;
    final totalGroups = groups.length;
    int totalMaterials = 0;
    int totalAnnouncements = 0;

    for (final g in groups) {
      totalMaterials += g.materials.length;
      totalAnnouncements += g.posts.length;
    }

    // 🧪 TESTS
    final history = loaded[3] as List<TestResult>;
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

    // Role-specific stats
    int myGroups = 0;
    int myTestsTaken = 0;
    double myAverageScore = 0;

    if (username != null && role != null) {
      if (role == UserRole.admin) {
        myGroups = totalGroups;
        myTestsTaken = history.length;
        myAverageScore = avgScore;
      } else if (role == UserRole.teacher) {
        final teacherGroups = groups
            .where((g) => g.teacherUsername == username)
            .toList();
        myGroups = teacherGroups.length;
        final teacherGroupIds =
            teacherGroups.map((g) => g.id).toSet();
        final teacherResults = history
            .where(
              (r) =>
                  r.groupId != null &&
                  teacherGroupIds.contains(r.groupId),
            )
            .toList();
        myTestsTaken = teacherResults.length;
        if (teacherResults.isNotEmpty) {
          final totalScore = teacherResults
              .fold<int>(0, (s, r) => s + r.score);
          final totalPossible = teacherResults
              .fold<int>(0, (s, r) => s + r.total);
          myAverageScore = totalPossible == 0
              ? 0
              : (totalScore / totalPossible) * 100;
        }
      } else {
        // student
        myGroups = groups
            .where(
              (g) => g.studentUsernames.contains(username),
            )
            .length;
        final studentResults = history
            .where((r) => r.username == username)
            .toList();
        myTestsTaken = studentResults.length;
        if (studentResults.isNotEmpty) {
          final totalScore = studentResults
              .fold<int>(0, (s, r) => s + r.score);
          final totalPossible = studentResults
              .fold<int>(0, (s, r) => s + r.total);
          myAverageScore = totalPossible == 0
              ? 0
              : (totalScore / totalPossible) * 100;
        }
      }
    }

    return DashboardStats(
      notesCount: notesCount,
      flashcardsCount: flashcards.length,
      averageScore: avgScore,
      totalGroups: totalGroups,
      totalMaterials: totalMaterials,
      totalAnnouncements: totalAnnouncements,
      totalTestsTaken: history.length,
      myGroups: myGroups,
      myTestsTaken: myTestsTaken,
      myAverageScore: myAverageScore,
    );
  }
}
