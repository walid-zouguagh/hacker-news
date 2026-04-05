import 'package:http/http.dart' as http;
import 'auth_service.dart';

class PostActionService {
  final String _submitUrl = "https://news.ycombinator.com/r";

  Future<bool> createPost(String title, {String? url, String? text}) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();

    if (cookie == null) return false;

    try {
      // HN submission form expects these exact field names
      final Map<String, String> body = {
        'title': title,
        'url': url ?? '',
        'text': text ?? '',
        'parent': '', // Required by HN form logic
        'goto': 'news',
      };

      final response = await http.post(
        Uri.parse(_submitUrl),
        headers: {
          'Cookie': cookie,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      // Usually, a successful post redirects (302) back to the home page
      return response.statusCode == 302 || response.statusCode == 200;
    } catch (e) {
      print("Error creating post: $e");
      return false;
    }
  }
}