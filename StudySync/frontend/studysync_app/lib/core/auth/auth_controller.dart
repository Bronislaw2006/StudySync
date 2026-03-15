import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  String? _username;

  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;
  String? get username => _username;

  // 🔐 FIXED ADMIN CREDENTIALS
  static const adminUsername = 'admin';
  static const adminPassword = 'admin123';

  /// ❌ NO AUTO LOGIN
  Future<void> loadUser() async {
    _isLoggedIn = false;
    _isAdmin = false;
    _username = null;
    notifyListeners();
  }

  /// ✅ LOGIN
  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    if (username == adminUsername && password == adminPassword) {
      _isLoggedIn = true;
      _isAdmin = true;
      _username = username;
      notifyListeners();
      return true;
    }

    final savedPassword = prefs.getString('user_$username');
    if (savedPassword == password) {
      _isLoggedIn = true;
      _isAdmin = false;
      _username = username;
      notifyListeners();
      return true;
    }

    return false;
  }

  /// ✅ SIGNUP
  Future<bool> signup(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    if (username == adminUsername ||
        prefs.containsKey('user_$username')) {
      return false;
    }

    await prefs.setString('user_$username', password);
    return true;
  }

  /// ✅ LOGOUT (STATE ONLY)
  void logout() {
    _isLoggedIn = false;
    _isAdmin = false;
    _username = null;
    notifyListeners();
  }
}
