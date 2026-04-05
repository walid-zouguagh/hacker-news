import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  final String _baseUrl = "https://hacker-news.firebaseio.com/v0";

  Future<List<Post>> getTopStories() async {
    // 1. Get top story IDs
    final response = await http.get(Uri.parse('$_baseUrl/topstories.json'));

    if (response.statusCode == 200) {
      List<dynamic> ids = jsonDecode(response.body);
      
      // 2. Fetch details for the first 20 IDs (to keep it fast)
      List<Future<Post>> futures = ids.take(20).map((id) => getPostDetails(id)).toList();
      return await Future.wait(futures);
    } else {
      throw Exception("Failed to load stories");
    }
  }

  Future<Post> getPostDetails(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/item/$id.json'));

    if (response.statusCode == 200) {
      return Post.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to load post $id");
    }
  }
}