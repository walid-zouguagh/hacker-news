import 'package:http/http.dart' as http;
import 'auth_service.dart';

class DeleteService {
  final String _baseUrl = "https://news.ycombinator.com";

  Future<bool> deletePost(int postId) async {
    final authService = AuthService();
    final cookie = await authService.getCookie();
    if (cookie == null) return false;

    try {
      // 1. Visit the item page to find the delete 'fnid'
      final itemPage = await http.get(
        Uri.parse("$_baseUrl/item?id=$postId"),
        headers: {'Cookie': cookie},
      );

      // 2. Extract the delete link/token using Regex
      // Usually looks like: href="delete-confirm?id=XXXX&fnid=YYYY"
      final regExp = RegExp(r'delete-confirm\?id=\d+&fnid=([^"]+)');
      final match = regExp.firstMatch(itemPage.body);

      if (match == null) return false; // Post is likely too old to delete or not yours
      final String fnid = match.group(1)!;

      // 3. Send the actual deletion confirmation
      final response = await http.post(
        Uri.parse("$_baseUrl/xderp"), // HN uses /xderp for confirmation actions
        headers: {
          'Cookie': cookie,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'id': postId.toString(),
          'fnid': fnid,
          'd': 'yes', // 'd' stands for delete
        },
      );

      return response.statusCode == 302 || response.statusCode == 200;
    } catch (e) {
      print("Delete error: $e");
      return false;
    }
  }
}