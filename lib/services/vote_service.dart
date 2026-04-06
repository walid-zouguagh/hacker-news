import 'package:http/http.dart' as http;
import 'auth_service.dart';

class VoteService {
  final String _baseUrl = "https://news.ycombinator.com";

  Future<bool> upvote(int postId) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();

    if (cookie == null) return false;

    try {
      // STEP 1: Fetch the item's page to scrape the required 'auth' token
      final itemUrl = Uri.parse("$_baseUrl/item?id=$postId");
      final getResponse = await http.get(itemUrl, headers: {'Cookie': cookie});

      if (getResponse.statusCode != 200) {
        print("Failed to load post page.");
        return false;
      }

      // STEP 2: Extract the auth token using Regex
      // This searches the HTML for the specific upvote link for this postId
      final regExp = RegExp('id=$postId[^>]*auth=([a-z0-9]+)');
      final match = regExp.firstMatch(getResponse.body);

      if (match == null) {
        print(
          "Auth token not found. You may have already voted, or the cookie is invalid.",
        );
        return false;
      }

      final String authToken = match.group(1)!;
      // STEP 3: Fire the actual vote request, now including the auth token
      // Pattern: vote?id=[POST_ID]&how=up&auth=[TOKEN]&goto=news
      final voteUrl = Uri.parse(
        "$_baseUrl/vote?id=$postId&how=up&auth=$authToken&goto=news",
      );

      final response = await http.get(
        voteUrl,
        headers: {
          'Cookie': cookie, // Crucial: This tells HN WHO is voting
        },
      );

      // Dart's http client follows redirects by default.
      // HN will 302 redirect to 'goto=news', which then returns a 200 OK.
      return response.statusCode == 200 || response.statusCode == 302;
    } catch (e) {
      print("Vote error: $e");
      return false;
    }
  }

  Future<bool> unvote(int postId) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();

    if (cookie == null) return false;

    try {
      // STEP 1: Fetch the item's page to scrape the required 'auth' token
      final itemUrl = Uri.parse("$_baseUrl/item?id=$postId");
      final getResponse = await http.get(itemUrl, headers: {'Cookie': cookie});

      if (getResponse.statusCode != 200) {
        print("Failed to load post page.");
        return false;
      }

      // STEP 2: Extract the auth token using Regex
      // This searches the HTML for the specific upvote link for this postId
      final regExp = RegExp('id=$postId[^>]*auth=([a-z0-9]+)');
      final match = regExp.firstMatch(getResponse.body);

      if (match == null) {
        print(
          "Auth token not found. You may have already voted, or the cookie is invalid.",
        );
        return false;
      }

      final String authToken = match.group(1)!;
      // STEP 3: Fire the actual vote request, now including the auth token
      // Pattern: vote?id=[POST_ID]&how=up&auth=[TOKEN]&goto=news
      final voteUrl = Uri.parse(
        "$_baseUrl/vote?id=$postId&how=un&auth=$authToken&goto=news",
      );

      final response = await http.get(
        voteUrl,
        headers: {
          'Cookie': cookie, // Crucial: This tells HN WHO is voting
        },
      );

      // Dart's http client follows redirects by default.
      // HN will 302 redirect to 'goto=news', which then returns a 200 OK.
      return response.statusCode == 200 || response.statusCode == 302;
    } catch (e) {
      print("Vote error: $e");
      return false;
    }
  }
}
