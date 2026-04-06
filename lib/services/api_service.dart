import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

// lib/services/api_service.dart

class ApiService {
  static const String _baseUrl = 'https://hacker-news.firebaseio.com/v0';

  Future<List<int>> getTopStoryIds() async {
    final response = await http.get(Uri.parse('$_baseUrl/newstories.json'));
    if (response.statusCode == 200) {
      return List<int>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load top stories');
    }
  }

  Future<Post> getPost(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/item/$id.json'));
    return Post.fromJson(json.decode(response.body));
  }
}