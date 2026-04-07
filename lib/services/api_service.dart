import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/comment.dart';
import '../models/post.dart';

// lib/services/api_service.dart

class ApiService {
  static const String _baseUrl = 'https://hacker-news.firebaseio.com/v0';

  Future<List<int>> getNewStoryIds() async {
    final response = await http.get(Uri.parse('$_baseUrl/newstories.json'));
    if (response.statusCode == 200) {
      return List<int>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load new stories');
    }
  }

  Future<Post> getPost(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/item/$id.json'));
    return Post.fromJson(json.decode(response.body));
  }

  Future<Comment> getComment(int id, {int level = 0}) async {
    final response = await http.get(Uri.parse('$_baseUrl/item/$id.json'));
    final data = json.decode(response.body);
    return Comment.fromJson(data, level: level);
  }
}