import 'package:flutter/material.dart';
import 'package:hacker_news/models/comment.dart';
import 'package:hacker_news/models/post.dart';
import 'package:hacker_news/models/service_result.dart';
import 'package:hacker_news/services/api_service.dart';
import 'package:hacker_news/services/comment_service.dart';
import 'package:hacker_news/utils/time_helper.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class CommentsScreen extends StatefulWidget {
  final Post post;

  const CommentsScreen({super.key, required this.post});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final ApiService _apiService = ApiService();
  final List<Comment> _allComments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  Future<void> _fetchComments() async {
    setState(() => _isLoading = true);
    _allComments.clear();
    try {
      await _loadCommentsRecursive(widget.post.kids, 0);
    } catch (e) {
      print("Error loading comments: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCommentsRecursive(List<int> ids, int level) async {
    if (_allComments.length > 50) return;

    for (var id in ids) {
      try {
        final comment = await _apiService.getComment(id, level: level);
        if (comment.text.isNotEmpty) {
          _allComments.add(comment);
          if (comment.kids.isNotEmpty) {
            await _loadCommentsRecursive(comment.kids, level + 1);
          }
        }
      } catch (e) {
        print("Error fetching comment $id: $e");
      }
    }
  }

  void _showAddCommentDialog() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
      return;
    }

    final controller = TextEditingController();
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add Comment"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter your comment..."),
          maxLines: 4,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Submit")),
        ],
      ),
    );

    if (confirmed == true && controller.text.isNotEmpty) {
      ServiceResult result = await CommentService().addComment(widget.post.id, controller.text);
      if (result.success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Comment added!")));
          _fetchComments(); // Refresh comments
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.message ?? "Failed to add comment.")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discussion", style: TextStyle(fontSize: 18)),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchComments,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "by ${widget.post.by} • ${widget.post.score} points • ${TimeHelper.formatTimestamp(widget.post.time)}",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    if (widget.post.text != null && widget.post.text!.isNotEmpty) ...[
                      const Divider(height: 32),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_stripHtml(widget.post.text!)),
                      ),
                    ],
                    const Divider(height: 32),
                    Text(
                      "${widget.post.descendants} Comments",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (_allComments.isEmpty)
              const SliverFillRemaining(child: Center(child: Text("No comments yet.")))
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final comment = _allComments[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        left: 12.0 * comment.level + 8,
                        right: 8.0,
                        bottom: 8.0,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border(left: BorderSide(color: Colors.grey.shade300, width: 2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${comment.by} • ${TimeHelper.formatTimestamp(comment.time)}",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 6),
                            Text(_stripHtml(comment.text)),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: _allComments.length,
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCommentDialog,
        tooltip: "Add Comment",
        child: const Icon(Icons.add_comment),
      ),
    );
  }

  String _stripHtml(String htmlString) {
    RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    return htmlString
        .replaceAll(exp, '')
        .replaceAll('&quot;', '"')
        .replaceAll('&#x27;', "'")
        .replaceAll('&gt;', '>')
        .replaceAll('&lt;', '<')
        .replaceAll('&amp;', '&');
  }
}
