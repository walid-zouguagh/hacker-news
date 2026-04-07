import 'package:http/http.dart' as http;
import '../models/service_result.dart';
import 'auth_service.dart';

class DeleteService {
  final String _baseUrl = "https://news.ycombinator.com";

  Future<ServiceResult> deletePost(int postId) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();
    if (cookie == null) return ServiceResult(success: false, message: "Not logged in.");

    try {
      // 1. Visit the item page to find the delete 'fnid'
      final itemPage = await http.get(
        Uri.parse("$_baseUrl/delete-confirm?id=$postId"),
        headers: {'Cookie': cookie},
      );

      // 2. Extract the delete link/token using Regex
      final regExp = RegExp(r'name="hmac" value="([^"]+)"');
      final match = regExp.firstMatch(itemPage.body);

      if (match == null) {
        return ServiceResult(success: false, message: "Could not find deletion token. Post might be too old or not yours.");
      }
      final String hmac = match.group(1)!;

      // 3. Send the actual deletion confirmation with Request to capture redirect location
      final request = http.Request('POST', Uri.parse("$_baseUrl/xdelete"))
        ..headers.addAll({
          'Cookie': cookie,
          'Content-Type': 'application/x-www-form-urlencoded',
        })
        ..bodyFields = {
          'id': postId.toString(),
          'hmac': hmac,
          'd': 'yes',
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
        return ServiceResult(success: false, message: "You are deleting too fast. Please slow down. Thanks.");
      }

      // Successful deletion usually results in a 302 redirect
      if (response.statusCode == 302 || response.statusCode == 200) {
        return ServiceResult(success: true);
      }
      
      return ServiceResult(success: false, message: "Unknown error during deletion.");
    } catch (e) {
      return ServiceResult(success: false, message: "Delete error: $e");
    }
  }
}
