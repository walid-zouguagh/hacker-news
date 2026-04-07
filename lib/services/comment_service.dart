import 'package:http/http.dart' as http;
import '../models/service_result.dart';
import 'auth_service.dart';

class CommentService {
  final String _baseUrl = "https://news.ycombinator.com";

  Future<ServiceResult> addComment(int parentId, String text) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();

    if (cookie == null) return ServiceResult(success: false, message: "Not logged in.");

    try {
      final itemUrl = Uri.parse("$_baseUrl/item?id=$parentId");
      final getResponse = await http.get(itemUrl, headers: {'Cookie': cookie});

      if (getResponse.statusCode != 200) return ServiceResult(success: false, message: "Could not load comment page.");

      final hmacMatch = RegExp(r'name="hmac" value="([^"]+)"').firstMatch(getResponse.body);
      if (hmacMatch == null) return ServiceResult(success: false, message: "Could not find hmac token.");
      final String hmac = hmacMatch.group(1)!;

      final commentUrl = Uri.parse("$_baseUrl/comment");
      final request = http.Request('POST', commentUrl)
        ..headers.addAll({
          'Cookie': cookie,
          'Content-Type': 'application/x-www-form-urlencoded',
        })
        ..bodyFields = {
          'parent': parentId.toString(),
          'goto': 'item?id=$parentId',
          'hmac': hmac,
          'text': text,
        }
        ..followRedirects = false;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final String responseBody = response.body.toLowerCase();
      final String location = response.headers['location']?.toLowerCase() ?? "";

      if (location.contains("toofast") || 
          location.contains("slow-down") ||
          responseBody.contains("too fast") || 
          responseBody.contains("slow down")) {
        return ServiceResult(success: false, message: "You're posting too fast. Please slow down. Thanks.");
      }

      if (response.statusCode == 302 || response.statusCode == 200) {
        return ServiceResult(success: true);
      }
      
      return ServiceResult(success: false, message: "Unknown error adding comment.");
    } catch (e) {
      return ServiceResult(success: false, message: "Comment error: $e");
    }
  }
}
