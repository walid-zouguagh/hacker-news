import 'package:flutter/material.dart';
import '../models/post.dart';
import '../utils/time_helper.dart';

class PostTile extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;
  final VoidCallback onUpvote;

  const PostTile({
    super.key, 
    required this.post, 
    required this.onTap,
    required this.onUpvote
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: IconButton(
          icon: const Icon(Icons.arrow_upward),
          color: Colors.orange,
          onPressed: onUpvote, // Trigger the vote logic
        ),
        title: Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          "by ${post.by} • ${post.score} points • ${post.descendants} comments\n${TimeHelper.formatTimestamp(post.time)}",
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}