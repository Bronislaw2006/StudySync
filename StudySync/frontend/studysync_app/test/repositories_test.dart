import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studysync_app/core/auth/auth_controller.dart';
import 'package:studysync_app/features/dashboard/dashboard_data_service.dart';
import 'package:studysync_app/models/groups_model.dart';
import 'package:studysync_app/models/stored_test_model.dart';
import 'package:studysync_app/models/test_question_model.dart';
import 'package:studysync_app/models/test_result_model.dart';
import 'package:studysync_app/services/groups_repository.dart';
import 'package:studysync_app/services/tests_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('groups can be created, joined by code, and announced locally', () async {
    await GroupsRepository.createGroup(
      StudyGroup(
        id: 'group-1',
        name: 'Math',
        teacherUsername: 'teacher1',
        studentUsernames: const [],
        posts: const [],
        tests: const [],
        materials: const [],
        createdAt: DateTime(2026),
        joinCode: 'abc123',
      ),
    );

    final joined = await GroupsRepository.joinGroupByCode('ABC123', 'student1');
    await GroupsRepository.addPost(
      'group-1',
      GroupPost(
        id: 'post-1',
        content: 'Quiz tomorrow',
        createdAt: DateTime(2026, 1, 2),
      ),
      'teacher1',
    );

    final groups = await GroupsRepository.getGroups();
    final announcements = await GroupsRepository.getAnnouncementsForUser(
      'student1',
      UserRole.student,
    );

    expect(joined, isTrue);
    expect(groups.single.studentUsernames, contains('student1'));
    expect(groups.single.joinCode, 'ABC123');
    expect(announcements.single.post.content, 'Quiz tomorrow');
  });

  test('tests and results load for personal, group, and history views', () async {
    final test = StoredTest(
      id: 'test-1',
      title: 'Algebra',
      creatorUsername: 'teacher1',
      groupId: 'group-1',
      questions: [
        TestQuestion(
          id: 'q1',
          question: '2 + 2?',
          options: const ['3', '4'],
          correctIndex: 1,
        ),
      ],
      timeMinutes: 10,
      createdAt: DateTime(2026),
    );
    await TestsRepository.saveTest(test);
    await TestsRepository.saveResult(
      TestResult(
        id: '',
        date: DateTime(2026, 1, 2),
        score: 1,
        total: 1,
        groupId: 'group-1',
        username: 'student1',
        testTitle: 'Algebra',
        testId: 'test-1',
      ),
    );

    final groupTests = await TestsRepository.getGroupTests('group-1');
    final history = await TestsRepository.getHistory();
    final groupResults = await TestsRepository.getResultsForGroup('group-1');

    expect(groupTests.single.title, 'Algebra');
    expect(history.single.id, isNotEmpty);
    expect(groupResults.single.username, 'student1');
  });

  test('dashboard stats include group and test analytics', () async {
    await GroupsRepository.createGroup(
      StudyGroup(
        id: 'group-1',
        name: 'Math',
        teacherUsername: 'teacher1',
        studentUsernames: const ['student1'],
        posts: [
          GroupPost(
            id: 'post-1',
            content: 'Quiz tomorrow',
            createdAt: DateTime(2026),
          ),
        ],
        tests: const [],
        materials: [
          GroupMaterial(
            id: 'material-1',
            name: 'notes.pdf',
            path: '',
            type: 'pdf',
            createdAt: DateTime(2026),
          ),
        ],
        createdAt: DateTime(2026),
        joinCode: 'MATH01',
      ),
    );
    await TestsRepository.saveResult(
      TestResult(
        id: 'result-1',
        date: DateTime(2026),
        score: 8,
        total: 10,
        groupId: 'group-1',
        username: 'student1',
      ),
    );

    final stats = await DashboardDataService.loadStats(
      'teacher1',
      UserRole.teacher,
    );

    expect(stats.totalGroups, 1);
    expect(stats.totalMaterials, 1);
    expect(stats.totalAnnouncements, 1);
    expect(stats.totalTestsTaken, 1);
    expect(stats.myGroups, 1);
    expect(stats.myTestsTaken, 1);
    expect(stats.myAverageScore, 80);
  });
}
