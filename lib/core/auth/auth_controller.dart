//auth_controller.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { admin, teacher, student }

class AuthController extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _username;
  UserRole? _role;
  bool _initialized = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;
  UserRole? get role => _role;

  bool get isInitialized => _initialized;

  UserRole? get currentUserRole => _role;

  bool get isAdmin => _role == UserRole.admin;
  bool get isTeacher => _role == UserRole.teacher;
  bool get isStudent => _role == UserRole.student;

  // 🔐 Fixed Admin Credentials
  static const String adminUsername = 'admin';
  static const String adminPassword = 'admin123';

  /// Always start logged out
  Future<void> loadUser() async {
    if (kDebugMode) {
      _isLoggedIn = true;
      _username = adminUsername;
      _role = UserRole.admin;
    } else {
      _isLoggedIn = false;
      _username = null;
      _role = null;
    }
    _initialized = true;
    notifyListeners();
  }

  /// LOGIN
  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    // ADMIN LOGIN
    if (username == adminUsername && password == adminPassword) {
      _isLoggedIn = true;
      _username = username;
      _role = UserRole.admin;
      notifyListeners();
      return true;
    }

    // NORMAL USER LOGIN
    final savedPassword = prefs.getString('user_$username');
    final savedRole = prefs.getString('role_$username');

    if (savedPassword == null || savedPassword != password) {
      return false;
    }

    _isLoggedIn = true;
    _username = username;

    _role = UserRole.values.firstWhere(
      (r) => r.name == savedRole,
      orElse: () => UserRole.student,
    );

    notifyListeners();
    return true;
  }

  /// SIGNUP (Teacher or Student only)
  Future<bool> signup(
      String username, String password, UserRole role) async {
    final prefs = await SharedPreferences.getInstance();

    if (username == adminUsername ||
        prefs.containsKey('user_$username')) {
      return false;
    }

    await prefs.setString('user_$username', password);
    await prefs.setString('role_$username', role.name);

    return true;
  }

  /// LOGOUT
  void logout() {
    _isLoggedIn = false;
    _username = null;
    _role = null;
    // Keep _initialized as true since we've already initialized
    notifyListeners();
  }
}
