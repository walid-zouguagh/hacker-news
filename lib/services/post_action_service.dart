import 'package:http/http.dart' as http;
import 'auth_service.dart';

class PostActionService {
  final String _submitPageUrl = "https://news.ycombinator.com/submit";
  final String _postDestinationUrl = "https://news.ycombinator.com/r";

  Future<bool> createPost(String title, {String? url, String? text}) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();
    if (cookie == null) return false;

    try {
      // STEP 1: Get the submission page to find the 'fnid'
      final getResponse = await http.get(
        Uri.parse(_submitPageUrl),
        headers: {'Cookie': cookie},
      );

      // STEP 2: Extract the fnid using Regex
      // Look for: <input type="hidden" name="fnid" value="XXXXX">
      final regExp = RegExp(r'name="fnid" value="([^"]+)"');
      final match = regExp.firstMatch(getResponse.body);
      
      if (match == null) return false; // Could not find security token
      final String fnid = match.group(1)!;

      // STEP 3: Send the actual POST to /r
      final Map<String, String> body = {
        'fnid': fnid,
        'title': title,
        'url': url ?? '',
        'text': text ?? '',
      };

      final postResponse = await http.post(
        Uri.parse(_postDestinationUrl),
        headers: {
          'Cookie': cookie,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      // HN redirects (302) to the 'new' page on success
      print("-----test response : ${postResponse.bodyBytes}");
      print("-----test response end");
      return postResponse.statusCode == 302 || postResponse.statusCode == 200;
    } catch (e) {
      print("Submission error: $e");
      return false;
    }
  }
}