// firebase_service.dart
// Firebase Firestore Service for StudySync
// This service provides CRUD operations for all collections

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';

import '../models/stored_test_model.dart';
import '../models/test_result_model.dart';
import '../models/flashcard_model.dart';
import '../models/note_model.dart';
import '../models/groups_model.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static const _uuid = Uuid();
  static const _usersCollection = 'users';
  static const int defaultQueryLimit = 50;

  static bool get isAvailable => Firebase.apps.isNotEmpty;

  // ============================================
  // AUTHENTICATION
  // ============================================

  static Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } catch (e) {
      return null;
    }
  }

  static Future<User?> signUp(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } catch (e) {
      return null;
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ============================================
  // USERS COLLECTION
  // ============================================

  static Future<void> createUserProfile({
    required String uid,
    required String email,
    required String username,
    required String role, // 'admin', 'teacher', 'student'
  }) async {
    await _db.collection(_usersCollection).doc(uid).set({
      'uid': uid,
      'email': email,
      'username': username,
      'usernameLower': username.toLowerCase(),
      'role': role,
      'createdAt': DateTime.now().toIso8601String(),
      'lastLogin': DateTime.now().toIso8601String(),
    });
  }

  static Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _db.collection(_usersCollection).doc(uid).get();
    return doc.data();
  }

  static Future<Map<String, dynamic>?> getUserProfileByUsername(
    String username,
  ) async {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) {
      return null;
    }

    final snapshot = await _db
        .collection(_usersCollection)
        .where('usernameLower', isEqualTo: normalized)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      return null;
    }
    return snapshot.docs.first.data();
  }

  static Future<bool> usernameExists(String username) async {
    return (await getUserProfileByUsername(username)) != null;
  }

  static Future<void> touchUserLogin(String uid) async {
    await _db.collection(_usersCollection).doc(uid).set({
      'lastLogin': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final snapshot = await _db
        .collection(_usersCollection)
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  static Future<void> updateUserRole(String uid, String role) async {
    await _db.collection(_usersCollection).doc(uid).update({'role': role});
  }

  // ============================================
  // TESTS COLLECTION
  // ============================================

  static Future<String> createTest(StoredTest test) async {
    final testId = test.id.isEmpty ? _uuid.v4() : test.id;
    await _db.collection('tests').doc(testId).set({
      'id': testId,
      'title': test.title,
      'creatorUsername': test.creatorUsername,
      'groupId': test.groupId,
      'questions': test.questions.map((q) => q.toMap()).toList(),
      'timeMinutes': test.timeMinutes,
      'createdAt': test.createdAt.toIso8601String(),
      'allowStudentViewResults': test.allowStudentViewResults,
      'allowStudentViewClassCharts': test.allowStudentViewClassCharts,
      'source': test.source,
    });
    return testId;
  }

  static Future<List<StoredTest>> getAllTests() async {
    final snapshot = await _db
        .collection('tests')
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => StoredTest.fromMap(doc.data()))
        .toList();
  }

  static Future<List<StoredTest>> getPersonalTests(String username) async {
    final snapshot = await _db.collection('tests')
        .where('creatorUsername', isEqualTo: username)
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => StoredTest.fromMap(doc.data()))
        .toList();
  }

  static Future<List<StoredTest>> getGroupTests(String groupId) async {
    final snapshot = await _db.collection('tests')
        .where('groupId', isEqualTo: groupId)
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => StoredTest.fromMap(doc.data()))
        .toList();
  }

  static Future<StoredTest?> getTestById(String testId) async {
    final doc = await _db.collection('tests').doc(testId).get();
    if (doc.exists) {
      return StoredTest.fromMap(doc.data()!);
    }
    return null;
  }

  static Future<void> updateTest(StoredTest test) async {
    await _db.collection('tests').doc(test.id).update(test.toMap());
  }

  static Future<void> deleteTest(String testId) async {
    await _db.collection('tests').doc(testId).delete();
  }

  // ============================================
  // TEST RESULTS COLLECTION
  // ============================================

  static Future<String> saveTestResult(TestResult result) async {
    final resultId = result.id.isEmpty ? _uuid.v4() : result.id;
    await _db.collection('test_results').doc(resultId).set({
      'id': resultId,
      'date': result.date.toIso8601String(),
      'score': result.score,
      'total': result.total,
      'groupId': result.groupId,
      'username': result.username,
      'testTitle': result.testTitle,
      'testId': result.testId,
      'timeTakenSeconds': result.timeTakenSeconds,
      'timeLimitSeconds': result.timeLimitSeconds,
      'correctByDifficulty': result.correctByDifficulty,
    });
    return resultId;
  }

  static Future<List<TestResult>> getTestResults(String username) async {
    final snapshot = await _db.collection('test_results')
        .where('username', isEqualTo: username)
        .orderBy('date', descending: true)
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => TestResult.fromMap(doc.data()))
        .toList();
  }

  static Future<List<TestResult>> getAllTestResults() async {
    final snapshot = await _db
        .collection('test_results')
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => TestResult.fromMap(doc.data()))
        .toList();
  }

  static Future<List<TestResult>> getResultsForTest(String testId) async {
    final snapshot = await _db.collection('test_results')
        .where('testId', isEqualTo: testId)
        .orderBy('date', descending: true)
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => TestResult.fromMap(doc.data()))
        .toList();
  }

  static Future<List<TestResult>> getResultsForGroup(String groupId) async {
    final snapshot = await _db.collection('test_results')
        .where('groupId', isEqualTo: groupId)
        .orderBy('date', descending: true)
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => TestResult.fromMap(doc.data()))
        .toList();
  }

  // ============================================
  // FLASHCARDS COLLECTION
  // ============================================

  static Future<String> createFlashcard(Flashcard flashcard) async {
    final id = flashcard.id.isEmpty ? _uuid.v4() : flashcard.id;
    await _db.collection('flashcards').doc(id).set({
      'id': id,
      'question': flashcard.question,
      'answer': flashcard.answer,
      'createdAt': flashcard.createdAt.toIso8601String(),
    });
    return id;
  }

  static Future<List<Flashcard>> getAllFlashcards() async {
    final snapshot = await _db
        .collection('flashcards')
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => Flashcard.fromMap(doc.data()))
        .toList();
  }

  static Future<Flashcard?> getFlashcardById(String id) async {
    final doc = await _db.collection('flashcards').doc(id).get();
    if (doc.exists) {
      return Flashcard.fromMap(doc.data()!);
    }
    return null;
  }

  static Future<void> updateFlashcard(Flashcard flashcard) async {
    await _db.collection('flashcards').doc(flashcard.id).update(flashcard.toMap());
  }

  static Future<void> deleteFlashcard(String id) async {
    await _db.collection('flashcards').doc(id).delete();
  }

  // ============================================
  // NOTES COLLECTION
  // ============================================

  static Future<String> createNote(Note note) async {
    final id = note.id.isEmpty ? _uuid.v4() : note.id;
    await _db.collection('notes').doc(id).set({
      'id': id,
      'title': note.title,
      'content': note.content,
      'createdAt': note.createdAt.toIso8601String(),
    });
    return id;
  }

  static Future<List<Note>> getAllNotes() async {
    final snapshot = await _db
        .collection('notes')
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => Note.fromMap(doc.data()))
        .toList();
  }

  static Future<Note?> getNoteById(String id) async {
    final doc = await _db.collection('notes').doc(id).get();
    if (doc.exists) {
      return Note.fromMap(doc.data()!);
    }
    return null;
  }

  static Future<void> updateNote(Note note) async {
    await _db.collection('notes').doc(note.id).update(note.toMap());
  }

  static Future<void> deleteNote(String id) async {
    await _db.collection('notes').doc(id).delete();
  }

  // ============================================
  // GROUPS COLLECTION
  // ============================================

  static Future<String> createGroup(StudyGroup group) async {
    final id = group.id.isEmpty ? _uuid.v4() : group.id;
    await _db.collection('groups').doc(id).set({
      'id': id,
      'name': group.name,
      'teacherUsername': group.teacherUsername,
      'studentUsernames': group.studentUsernames,
      'posts': group.posts.map((e) => e.toMap()).toList(),
      'tests': group.tests.map((e) => e.toMap()).toList(),
      'materials': group.materials.map((e) => e.toMap()).toList(),
      'createdAt': group.createdAt.toIso8601String(),
      'joinCode': group.joinCode,
    });
    return id;
  }

  static Future<List<StudyGroup>> getAllGroups() async {
    final snapshot = await _db
        .collection('groups')
        .limit(defaultQueryLimit)
        .get();
    return snapshot.docs
        .map((doc) => StudyGroup.fromMap(doc.data()))
        .toList();
  }

  static Future<StudyGroup?> getGroupById(String id) async {
    final doc = await _db.collection('groups').doc(id).get();
    if (doc.exists) {
      return StudyGroup.fromMap(doc.data()!);
    }
    return null;
  }

  static Future<StudyGroup?> getGroupByJoinCode(String joinCode) async {
    final snapshot = await _db.collection('groups')
        .where('joinCode', isEqualTo: joinCode)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return StudyGroup.fromMap(snapshot.docs.first.data());
    }
    return null;
  }

  static Future<void> updateGroup(StudyGroup group) async {
    await _db.collection('groups').doc(group.id).update(group.toMap());
  }

  static Future<void> deleteGroup(String id) async {
    await _db.collection('groups').doc(id).delete();
  }

  static Future<void> addStudentToGroup(String groupId, String username) async {
    final group = await getGroupById(groupId);
    if (group != null && !group.studentUsernames.contains(username)) {
      group.studentUsernames.add(username);
      await updateGroup(group);
    }
  }

  static Future<void> removeStudentFromGroup(String groupId, String username) async {
    final group = await getGroupById(groupId);
    if (group != null) {
      group.studentUsernames.remove(username);
      await updateGroup(group);
    }
  }

  // ============================================
  // STATISTICS / ANALYTICS
  // ============================================

  static Future<Map<String, dynamic>> getSystemStats() async {
    final users = await getAllUsers();
    final tests = await getAllTests();
    final resultsSnapshot = await _db
        .collection('test_results')
        .limit(defaultQueryLimit)
        .get();
    final results = resultsSnapshot.docs.map((doc) => TestResult.fromMap(doc.data())).toList();
    final groups = await getAllGroups();
    final flashcards = await getAllFlashcards();
    final notes = await getAllNotes();

    double averageScore = 0.0;
    if (results.isNotEmpty) {
      averageScore = results.map((r) => r.total > 0 ? r.score / r.total : 0.0).reduce((a, b) => a + b) / results.length;
    }

    return {
      'totalUsers': users.length,
      'totalTests': tests.length,
      'totalResults': results.length,
      'totalGroups': groups.length,
      'totalFlashcards': flashcards.length,
      'totalNotes': notes.length,
      'averageScore': averageScore,
    };
  }

  // ============================================
  // EXPORT FUNCTIONALITY
  // ============================================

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
}

