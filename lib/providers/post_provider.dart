import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Post> _posts = [];
  bool _isLoading = false;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  // lib/providers/post_provider.dart

  // lib/providers/post_provider.dart

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Get the full list of 500 IDs
      final List<int> allIds = await _apiService.getTopStoryIds();

      // 2. Map all IDs to a list of Futures (Requests)
      // We fetch all of them at once to save time
      final List<Post> fetchedPosts = await Future.wait(
        allIds.take(20).map((id) => _apiService.getPost(id)),
      );

      // 3. Filter out any nulls (in case some items failed to load)
      _posts = fetchedPosts.where((post) => post != null).toList();
    } catch (e) {
      print("Error fetching all posts: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void incrementPostScore(int postId) {
    // 1. Find the post in our local list
    final index = _posts.indexWhere((p) => p.id == postId);

    if (index != -1) {
      final post = _posts[index];

      // 2. Create a copy of the post with the new score
      // (Note: You may need to remove 'final' from 'score' in your Post model
      // or add a 'copyWith' method)
      _posts[index] = Post(
        id: post.id,
        title: post.title,
        by: post.by,
        score: post.score + 1, // Manually increment
        descendants: post.descendants,
        time: post.time,
        url: post.url,
      );

      // 3. Tell the UI to rebuild immediately
      notifyListeners();
    }
  }

  void removePostLocally(int postId) {
    _posts.removeWhere((p) => p.id == postId);
    notifyListeners();
  }
}
