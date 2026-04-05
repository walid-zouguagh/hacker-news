import 'package:flutter/material.dart';
import 'package:hacker_news/providers/auth_provider.dart';
import 'package:hacker_news/screens/create_post_screen.dart';
import 'package:hacker_news/screens/login_screen.dart';
import 'package:hacker_news/screens/webview_screen.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hacker News"),
        actions: [
          IconButton(
            icon: const Icon(Icons.login),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => postProvider.fetchPosts(),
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

                    if (!auth.isLoggedIn) {
                      // PART 4 REQUIREMENT: Redirect to login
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
