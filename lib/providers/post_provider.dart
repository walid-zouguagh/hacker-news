import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Post> _posts = [];
  bool _isLoading = false;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners(); // Tell the UI to show a loading spinner

    try {
      _posts = await _apiService.getTopStories();
    } catch (e) {
      // You could handle errors here (e.g., showing a SnackBar)
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners(); // Tell the UI to display the data
    }
  }
}