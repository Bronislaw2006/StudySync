import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studysync_app/core/auth/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('signup creates a local account that can login', () async {
    final auth = AuthController();

    final signedUp = await auth.signup('student1', 'pass123', UserRole.student);
    final loggedIn = await auth.login('student1', 'pass123');

    expect(signedUp, isTrue);
    expect(loggedIn, isTrue);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.username, 'student1');
    expect(auth.role, UserRole.student);
  });

  test('login rejects an incorrect password', () async {
    final auth = AuthController();

    await auth.signup('student1', 'pass123', UserRole.student);
    final loggedIn = await auth.login('student1', 'wrong');

    expect(loggedIn, isFalse);
    expect(auth.isLoggedIn, isFalse);
  });

  test('signup prevents duplicate usernames ignoring case', () async {
    final auth = AuthController();

    final first = await auth.signup('Student1', 'pass123', UserRole.student);
    final duplicate = await auth.signup('student1', 'newpass', UserRole.teacher);

    expect(first, isTrue);
    expect(duplicate, isFalse);
  });

  test('built in admin account can login without signup', () async {
    final auth = AuthController();

    final loggedIn = await auth.login(
      AuthController.adminUsername,
      AuthController.adminPassword,
    );

    expect(loggedIn, isTrue);
    expect(auth.isAdmin, isTrue);
    expect(auth.username, AuthController.adminUsername);
  });

  test('signup rejects reserved admin username', () async {
    final auth = AuthController();

    final signedUp = await auth.signup(
      'ADMIN',
      'anything',
      UserRole.student,
    );

    expect(signedUp, isFalse);
  });
}
