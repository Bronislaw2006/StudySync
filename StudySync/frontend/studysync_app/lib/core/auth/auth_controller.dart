import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { admin, teacher, student }

class AuthController extends ChangeNotifier {
  static const _sessionUsernameKey = 'session_username';
  static const _sessionRoleKey = 'session_role';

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

  static const String adminUsername = 'admin';
  static const String adminPassword = 'admin123';

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString(_sessionUsernameKey);
    final savedRole = prefs.getString(_sessionRoleKey);

    if (savedRole == UserRole.admin.name || savedUsername == 'admin') {
      await prefs.remove(_sessionUsernameKey);
      await prefs.remove(_sessionRoleKey);
      _username = null;
      _role = null;
      _isLoggedIn = false;
      _initialized = true;
      notifyListeners();
      return;
    }

    _username = savedUsername;
    _role = savedRole == null
        ? null
        : UserRole.values.firstWhere(
            (role) => role.name == savedRole,
            orElse: () => UserRole.student,
          );
    _isLoggedIn = _username != null && _role != null;
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    final savedPassword = prefs.getString('user_$username');
    final savedRole = prefs.getString('role_$username');

    if (savedPassword == null || savedPassword != password) {
      return false;
    }

    _isLoggedIn = true;
    _username = username;
    _role = UserRole.values.firstWhere(
      (role) => role.name == savedRole,
      orElse: () => UserRole.student,
    );

    await _persistSession();
    notifyListeners();
    return true;
  }

  Future<bool> signup(
    String username,
    String password,
    UserRole role,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey('user_$username')) {
      return false;
    }

    await prefs.setString('user_$username', password);
    await prefs.setString('role_$username', role.name);
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _username = null;
    _role = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUsernameKey);
    await prefs.remove(_sessionRoleKey);
    notifyListeners();
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_username == null || _role == null) {
      await prefs.remove(_sessionUsernameKey);
      await prefs.remove(_sessionRoleKey);
      return;
    }

    await prefs.setString(_sessionUsernameKey, _username!);
    await prefs.setString(_sessionRoleKey, _role!.name);
  }
}
