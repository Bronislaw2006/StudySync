import 'package:shared_preferences/shared_preferences.dart';

import '../../services/firebase_service.dart';
import 'auth_controller.dart';

class AuthService {
  static String normalizeUsernameKey(String username) {
    return username.trim().toLowerCase();
  }

  static String usernameToEmail(String username) {
    final normalized = username.trim();
    final hex = normalized.codeUnits
        .map((unit) => unit.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'u_$hex@studysync.app';
  }

  static Future<bool> userExists(String username) async {
    final normalized = username.trim();
    if (normalized.isEmpty) {
      return false;
    }

    if (FirebaseService.isAvailable) {
      try {
        return await FirebaseService.usernameExists(normalized);
      } catch (_) {
        final prefs = await SharedPreferences.getInstance();
        return prefs.containsKey('user_${normalizeUsernameKey(normalized)}');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('user_${normalizeUsernameKey(normalized)}');
  }

  static Future<UserRole?> getUserRole(String username) async {
    final normalized = username.trim();
    if (normalized.isEmpty) {
      return null;
    }

    if (FirebaseService.isAvailable) {
      try {
        final profile = await FirebaseService.getUserProfileByUsername(
          normalized,
        );
        final savedRole = profile?['role'] as String?;
        if (savedRole != null) {
          return _roleFromName(savedRole);
        }
      } catch (_) {
        return getLocalUserRole(normalized);
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final savedRole = prefs.getString('role_${normalizeUsernameKey(normalized)}');
    return _roleFromName(savedRole);
  }

  static Future<UserRole?> getLocalUserRole(String username) async {
    final normalized = username.trim();
    if (normalized.isEmpty) {
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedRole = prefs.getString('role_${normalizeUsernameKey(normalized)}');
    return _roleFromName(savedRole);
  }

  static UserRole? _roleFromName(String? savedRole) {
    if (savedRole == null) {
      return null;
    }

    return UserRole.values.firstWhere(
      (r) => r.name == savedRole,
      orElse: () => UserRole.student,
    );
  }
}
