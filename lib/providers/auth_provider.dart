import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  String? _username;
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;

  // Check if a session exists on app startup
  Future<void> checkLoginStatus() async {
    final cookie = await _authService.getCookie();
    if (cookie != null) {
      _isLoggedIn = true;
      // In a real app, you'd load the saved username from SharedPreferences here too
      notifyListeners();
    }
  }

  Future<bool> login(String user, String pass) async {
    bool success = await _authService.login(user, pass);
    if (success) {
      _isLoggedIn = true;
      _username = user;
      notifyListeners();
    }
    return success;
  }

  Future<void> logout() async {
    await _authService.logout();
    _isLoggedIn = false;
    _username = null;
    notifyListeners();
  }
}