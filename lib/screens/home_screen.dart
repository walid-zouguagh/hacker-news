import 'package:flutter/material.dart';
import 'package:hacker_news/providers/auth_provider.dart';
import 'package:hacker_news/models/service_result.dart';
import 'package:hacker_news/screens/comments_screen.dart';
import 'package:hacker_news/screens/create_post_screen.dart';
import 'package:hacker_news/screens/login_screen.dart';
import 'package:hacker_news/screens/webview_screen.dart';
import 'package:hacker_news/services/comment_service.dart';
import 'package:hacker_news/services/delete_service.dart';
import 'package:hacker_news/services/vote_service.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../widgets/post_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch posts when the app starts
    Future.microtask(
      () => Provider.of<PostProvider>(context, listen: false).fetchPosts(),
    );

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        Provider.of<PostProvider>(context, listen: false).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(authProvider.isLoggedIn 
          ? "HN (${authProvider.username})" 
          : "Hacker News"),
        // Inside Scaffold -> AppBar -> actions: []
        actions: [
          // 1. Auth Toggle (Login or Logout)
          authProvider.isLoggedIn
              ? IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Logout',
                  onPressed: () async {
                    await authProvider.logout();
                  },
                )
              : IconButton(
                  icon: const Icon(Icons.login),
                  tooltip: 'Login',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                ),

          // 2. The Refresh Button (DO NOT REMOVE THIS!)
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Posts',
            onPressed: () {
              // This triggers the fetchPosts() in your provider
              Provider.of<PostProvider>(context, listen: false).fetchPosts();
            },
          ),
        ],
      ),
      body: postProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await Provider.of<PostProvider>(context, listen: false).fetchPosts();
              },
              child: ListView.builder(
                controller: _scrollController,
                itemCount: postProvider.posts.length,
                itemBuilder: (context, index) {
                final post = postProvider.posts[index];
                return PostTile(
                  post: post,
                  currentUsername: authProvider.username,
                  onViewComments: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommentsScreen(post: post),
                      ),
                    );
                  },
                  onComment: () async {
                    if (!authProvider.isLoggedIn) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                      return;
                    }

                    final controller = TextEditingController();
                    bool? confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Add Comment"),
                        content: TextField(
                          controller: controller,
                          decoration: const InputDecoration(
                            hintText: "Enter your comment...",
                          ),
                          maxLines: 3,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Submit"),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && controller.text.isNotEmpty) {
                      ServiceResult result = await CommentService().addComment(
                        post.id,
                        controller.text,
                      );
                      if (result.success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Comment added!")),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result.message ?? "Failed to add comment."),
                          ),
                        );
                      }
                    }
                  },
                  onTap: () {
                    if (post.url != null && post.url!.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              WebViewScreen(url: post.url!, title: post.title),
                        ),
                      );
                    } else {
                      // Navigate to comments if no URL
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CommentsScreen(post: post),
                        ),
                      );
                    }
                  },
                  onUpvote: () async {
                    final auth = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );

                    if (!auth.isLoggedIn) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                      return;
                    }

                    bool success = await VoteService().upvote(post.id);
                    if (success) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text("Upvoted!")));
                    }
                  },
                  onUnvote: () async {
                    final auth = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );

                    if (!auth.isLoggedIn) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                      return;
                    }

                    bool success = await VoteService().unvote(post.id);
                    if (success) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text("Unvoted!")));
                    }
                  },
                  onDelete: () async {
                    // 1. Double check with the user (Good UX)
                    bool? confirm = await showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Delete Post?"),
                        content: const Text(
                          "Are you sure you want to remove this story?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      ServiceResult result = await DeleteService().deletePost(post.id);
                      if (result.success) {
                        // 2. Remove from local list
                        Provider.of<PostProvider>(
                          context,
                          listen: false,
                        ).removePostLocally(post.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Post deleted.")),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              result.message ?? "Error: Cannot delete this post.",
                            ),
                          ),
                        );
                      }
                    }
                  },
                );
              },
            ),
          ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );

          if (authProvider.isLoggedIn) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CreatePostScreen()),
            );
          } else {
            // Redirect to login as per Part 4 requirements
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Please login to create a post")),
            );
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          }
        },
      ),
    );
  }
}
