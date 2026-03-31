// auth_service.dart

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_controller.dart';

class AuthService {
  static Future<bool> userExists(String username) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('user_$username') ||
        username == AuthController.adminUsername;
  }

  static Future<UserRole?> getUserRole(String username) async {
    if (username == AuthController.adminUsername) {
      return UserRole.admin;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedRole = prefs.getString('role_$username');
    if (savedRole == null) return null;

    return UserRole.values.firstWhere(
      (r) => r.name == savedRole,
      orElse: () => UserRole.student,
    );
  }
}
