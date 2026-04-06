import 'package:flutter/material.dart';
import 'package:hacker_news/providers/auth_provider.dart';
import 'package:hacker_news/screens/create_post_screen.dart';
import 'package:hacker_news/screens/login_screen.dart';
import 'package:hacker_news/screens/webview_screen.dart';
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
  @override
  void initState() {
    super.initState();
    // Fetch posts when the app starts
    Future.microtask(
      () => Provider.of<PostProvider>(context, listen: false).fetchPosts(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hacker News"),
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
          : ListView.builder(
              itemCount: postProvider.posts.length,
              itemBuilder: (context, index) {
                final post = postProvider.posts[index];
                return PostTile(
                  post: post,
                  currentUsername: authProvider.username,
                  // (WebView) will go here!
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
                      // Some HN posts are "Ask HN" (text only), they don't have URLs
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("This post has no external link."),
                        ),
                      );
                    }
                  },
                  onUpvote: () async {
                    final auth = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    final postProvider = Provider.of<PostProvider>(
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

                    // call the service to send the vote to the server
                    bool success = await VoteService().upvote(post.id);

                    if (success) {
                      // update the UI locally so the user sees the number change instantly
                      // postProvider.incrementPostScore(post.id);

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
                    final postProvider = Provider.of<PostProvider>(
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

                    // call the service to send the vote to the server
                    bool success = await VoteService().unvote(post.id);

                    if (success) {
                      // update the UI locally so the user sees the number change instantly
                      // postProvider.incrementPostScore(post.id);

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
                      bool success = await DeleteService().deletePost(post.id);
                      if (success) {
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
                          const SnackBar(
                            content: Text(
                              "Error: Cannot delete this post (too old or unauthorized).",
                            ),
                          ),
                        );
                      }
                    }
                  },
                );
              },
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
