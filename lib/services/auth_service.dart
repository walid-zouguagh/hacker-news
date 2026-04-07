import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String _loginUrl = "https://news.ycombinator.com/login";

  Future<bool> login(String username, String password) async {
    try {
      // 1. Prepare the form data exactly like the HN website
      final Map<String, String> body = {
        'acct': username,
        'pw': password,
        'goto': 'news',
      };

      // 2. Send the POST request
      final response = await http.post(Uri.parse(_loginUrl), body: body);

      // 3. Check for the 'set-cookie' header
      String? rawCookie = response.headers['set-cookie'];

      if (rawCookie != null && rawCookie.contains('user=')) {
        // Successful login! The cookie usually starts with "user=..."
        final cookie = rawCookie.split(';').first;
        await _saveSession(cookie, username);
        return true;
      }
      return false;
    } catch (e) {
      print("Login error: $e");
      return false;
    }
  }

  Future<void> _saveSession(String cookie, String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_cookie', cookie);
    await prefs.setString('username', username);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // await prefs.remove('session_cookie');
    // await prefs.remove('username');
    await prefs.clear();
  }

  Future<String?> getCookie() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('session_cookie');
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }
}
