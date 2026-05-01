import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/firebase_service.dart';
import 'auth_service.dart';

enum UserRole { admin, teacher, student }

class AuthController extends ChangeNotifier {
  static const _sessionUsernameKey = 'session_username';
  static const _sessionRoleKey = 'session_role';
  static const _userKeyPrefix = 'user_';
  static const _roleKeyPrefix = 'role_';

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
    try {
      if (FirebaseService.isAvailable && FirebaseService.currentUser != null) {
        final profile = await FirebaseService.getUserProfile(
          FirebaseService.currentUser!.uid,
        );
        if (profile != null) {
          _username = profile['username'] as String?;
          final roleName = profile['role'] as String?;
          _role = roleName == null ? null : _roleFromName(roleName);
          _isLoggedIn = _username != null && _role != null;
          await _persistSession();
          _initialized = true;
          notifyListeners();
          return;
        }
      }
    } catch (_) {
      await _tryFirebaseSignOut();
    }

    final savedUsername = prefs.getString(_sessionUsernameKey);
    final savedRole = prefs.getString(_sessionRoleKey);
    _username = savedUsername;
    _role = savedRole == null
        ? null
        : _roleFromName(savedRole);
    _isLoggedIn = _username != null && _role != null;
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final normalized = username.trim();
    if (normalized.isEmpty || password.isEmpty) {
      return false;
    }

    if (_isAdminCredential(normalized, password)) {
      await _completeLogin(normalized, UserRole.admin);
      return true;
    }

    if (FirebaseService.isAvailable) {
      try {
        final email = AuthService.usernameToEmail(normalized);
        final user = await FirebaseService.signIn(email, password);
        if (user != null) {
          var profile = await FirebaseService.getUserProfile(user.uid);
          profile ??= await _createMissingFirebaseProfile(
            uid: user.uid,
            email: email,
            username: normalized,
          );

          if (profile != null) {
            _isLoggedIn = true;
            _username = profile['username'] as String? ?? normalized;
            final savedRole = profile['role'] as String?;
            _role = _roleFromName(savedRole);

            await FirebaseService.touchUserLogin(user.uid);
            await _persistSession();
            notifyListeners();
            return true;
          }
        }
        await FirebaseService.signOut();
      } catch (_) {
        await _tryFirebaseSignOut();
      }
    }

    return _loginLocally(normalized, password);
  }

  Future<bool> signup(
    String username,
    String password,
  UserRole role,
  ) async {
    final normalized = username.trim();
    if (normalized.isEmpty || password.isEmpty) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final userKey = _localUserKey(normalized);
    if (prefs.containsKey(userKey) || _isReservedUsername(normalized)) {
      return false;
    }

    if (FirebaseService.isAvailable) {
      try {
        if (await FirebaseService.usernameExists(normalized)) {
          return false;
        }

        final email = AuthService.usernameToEmail(normalized);
        final user = await FirebaseService.signUp(email, password);
        if (user != null) {
          await FirebaseService.createUserProfile(
            uid: user.uid,
            email: email,
            username: normalized,
            role: role.name,
          );
        }
      } catch (_) {
        // Keep signup usable locally when Firebase Auth/Firestore is offline.
      } finally {
        await _tryFirebaseSignOut();
      }
    }

    await prefs.setString(userKey, password);
    await prefs.setString(_localRoleKey(normalized), role.name);
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _username = null;
    _role = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUsernameKey);
    await prefs.remove(_sessionRoleKey);
    if (FirebaseService.isAvailable) {
      await FirebaseService.signOut();
    }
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

  static String _normalizeKey(String username) => username.trim().toLowerCase();

  static String _localUserKey(String username) {
    return '$_userKeyPrefix${_normalizeKey(username)}';
  }

  static String _localRoleKey(String username) {
    return '$_roleKeyPrefix${_normalizeKey(username)}';
  }

  static bool _isReservedUsername(String username) {
    return _normalizeKey(username) == adminUsername;
  }

  static bool _isAdminCredential(String username, String password) {
    return _isReservedUsername(username) && password == adminPassword;
  }

  static UserRole _roleFromName(String? name) {
    return UserRole.values.firstWhere(
      (role) => role.name == name,
      orElse: () => UserRole.student,
    );
  }

  Future<bool> _loginLocally(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPassword = prefs.getString(_localUserKey(username));
    final savedRole = prefs.getString(_localRoleKey(username));

    if (savedPassword == null || savedPassword != password) {
      return false;
    }

    await _completeLogin(username.trim(), _roleFromName(savedRole));
    return true;
  }

  Future<void> _completeLogin(String username, UserRole role) async {
    _isLoggedIn = true;
    _username = username.trim();
    _role = role;
    await _persistSession();
    notifyListeners();
  }

  Future<Map<String, dynamic>?> _createMissingFirebaseProfile({
    required String uid,
    required String email,
    required String username,
  }) async {
    final localRole = await AuthService.getLocalUserRole(username);
    final role = localRole ?? UserRole.student;
    await FirebaseService.createUserProfile(
      uid: uid,
      email: email,
      username: username,
      role: role.name,
    );
    return FirebaseService.getUserProfile(uid);
  }

  Future<void> _tryFirebaseSignOut() async {
    try {
      await FirebaseService.signOut();
    } catch (_) {
      // Ignore sign-out cleanup failures so auth can fall back to local state.
    }
  }
}
