import 'package:http/http.dart' as http;
import '../models/service_result.dart';
import 'auth_service.dart';

class PostActionService {
  final String _submitPageUrl = "https://news.ycombinator.com/submit";
  final String _postDestinationUrl = "https://news.ycombinator.com/r";

  Future<ServiceResult> createPost(String title, {String? url, String? text}) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();
    if (cookie == null) return ServiceResult(success: false, message: "Not logged in.");

    try {
      // 1. Visit the submit page to get the fnid
      final getResponse = await http.get(
        Uri.parse(_submitPageUrl),
        headers: {'Cookie': cookie},
      );

      // 2. Extract fnid
      final fnidMatch = RegExp(r'name="fnid" value="([^"]+)"').firstMatch(getResponse.body);
      if (fnidMatch == null) {
        return ServiceResult(success: false, message: "Could not find submission token.");
      }
      final String fnid = fnidMatch.group(1)!;

      // 3. Post the data using Request to capture redirect location
      final request = http.Request('POST', Uri.parse(_postDestinationUrl))
        ..headers.addAll({
          'Cookie': cookie,
          'Content-Type': 'application/x-www-form-urlencoded',
        })
        ..bodyFields = {
          'fnid': fnid,
          'title': title,
          'url': url ?? '',
          'text': text ?? '',
        }
        ..followRedirects = false;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final String responseBody = response.body.toLowerCase();
      final String location = response.headers['location']?.toLowerCase() ?? "";

      // Check for rate limit in location OR body
      if (location.contains("toofast") || 
          location.contains("slow-down") ||
          responseBody.contains("too fast") || 
          responseBody.contains("slow down")) {
        return ServiceResult(success: false, message: "You are posting too fast. Please slow down. Thanks.");
      }

      if (responseBody.contains("already submitted")) {
        return ServiceResult(success: false, message: "This link has already been submitted.");
      }

      // Success is usually a 302 redirect to a non-error page
      if (response.statusCode == 302 || response.statusCode == 200) {
        return ServiceResult(success: true);
      }

      return ServiceResult(success: false, message: "An unknown error occurred.");
    } catch (e) {
      return ServiceResult(success: false, message: "Submission error: $e");
    }
  }
}
