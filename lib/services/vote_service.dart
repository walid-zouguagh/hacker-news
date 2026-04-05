import 'package:http/http.dart' as http;
import 'auth_service.dart';

class VoteService {
  final String _baseUrl = "https://news.ycombinator.com";

  Future<bool> upvote(int postId) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();

    if (cookie == null) return false;

    try {
      // The standard HN upvote URL pattern: 
      // vote?id=[POST_ID]&how=up&goto=news
      final url = Uri.parse("$_baseUrl/vote?id=$postId&how=up&goto=news");

      final response = await http.get(
        url,
        headers: {
          'Cookie': cookie, // Crucial: This tells HN WHO is voting
        },
      );

      // If successful, HN usually redirects (302)
      return response.statusCode == 302 || response.statusCode == 200;
    } catch (e) {
      print("Vote error: $e");
      return false;
    }
  }
}