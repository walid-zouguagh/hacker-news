import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Post> _posts = [];
  List<int> _allIds = [];
  bool _isLoading = false;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allIds = await _apiService.getNewStoryIds();
      // _allIds.insert(0, 47672821);
      final List<Post> fetchedPosts = await Future.wait(
        _allIds.take(10).map((id) => _apiService.getPost(id)),
      );

      _posts = fetchedPosts.where((post) => post != null).toList();

    } catch (e) {
      print("Error fetching posts: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_posts.length >= _allIds.length) return;
    
    final int nextCount = (_posts.length + 10).clamp(0, _allIds.length);
    final List<int> nextIds = _allIds.sublist(_posts.length, nextCount);

    try {
      final List<Post> nextPosts = await Future.wait(
        nextIds.map((id) => _apiService.getPost(id)),
      );
      _posts.addAll(nextPosts.where((post) => post != null).toList());
      notifyListeners();
    } catch (e) {
      print("Error loading more posts: $e");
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
