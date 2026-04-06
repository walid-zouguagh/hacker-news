import 'package:flutter/material.dart';
import '../models/post.dart';
import '../utils/time_helper.dart';

class PostTile extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;
  final VoidCallback onUpvote;
  final VoidCallback onUnvote;
  final String? currentUsername;
  final VoidCallback? onDelete;

  const PostTile({
    super.key,
    required this.post,
    required this.onTap,
    required this.onUpvote,
    required this.onUnvote,
    required this.currentUsername,
    this.onDelete, // Made optional without 'required' since only owners use it
  });

  @override
  Widget build(BuildContext context) {
    // 1. Define the logic to check if the logged-in user owns this post
    final bool isOwner = currentUsername != null && post.by == currentUsername;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        onTap: onTap,
        // 2. The 'leading' is the Upvote button
        leading: Column(
          children: [
            IconButton(
              iconSize: 20,
              icon: const Icon(Icons.keyboard_arrow_up),
              color: Colors.orange,
              onPressed: onUpvote,
            ),
            IconButton(
              iconSize: 20,
              icon: const Icon(Icons.keyboard_arrow_down),
              color: Colors.orange,
              onPressed: onUnvote,
            ),
          ],
        ),

        title: Text(
          post.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "by ${post.by} • ${post.score} points • ${post.descendants} comments\n${TimeHelper.formatTimestamp(post.time)}",
        ),
        isThreeLine: true,
        // 3. The 'trailing' logic: show Delete if owner, else show the Arrow
        trailing: isOwner
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: onDelete,
              )
            : const Icon(Icons.arrow_forward_ios, size: 16),
        // REMOVE the second trailing line that was at the bottom!
      ),
    );
  }
}
