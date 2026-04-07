import 'package:flutter/material.dart';
import '../models/post.dart';
import '../utils/time_helper.dart';

class PostTile extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;
  final VoidCallback onUpvote;
  final VoidCallback onUnvote;
  final VoidCallback onComment;
  final VoidCallback onViewComments;
  final String? currentUsername;
  final VoidCallback? onDelete;

  const PostTile({
    super.key,
    required this.post,
    required this.onTap,
    required this.onUpvote,
    required this.onUnvote,
    required this.onComment,
    required this.onViewComments,
    required this.currentUsername,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOwner = currentUsername != null && post.by == currentUsername;
    final bool hasUrl = post.url != null && post.url!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasUrl)
                          Text(
                            Uri.parse(post.url!).host,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isOwner)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                      onPressed: onDelete,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    )
                  else if (hasUrl)
                    const Icon(Icons.link, size: 16, color: Colors.blue),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    "${post.score} pts",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                  const Text(" • "),
                  Text(post.by, style: const TextStyle(fontWeight: FontWeight.w500)),
                  const Text(" • "),
                  Text(
                    post.time != 0 ? TimeHelper.formatTimestamp(post.time) : '',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ActionButton(
                    icon: Icons.arrow_upward,
                    label: "Up",
                    onPressed: onUpvote,
                    color: Colors.orange,
                  ),
                  _ActionButton(
                    icon: Icons.arrow_downward,
                    label: "Un",
                    onPressed: onUnvote,
                    color: Colors.grey,
                  ),
                  _ActionButton(
                    icon: Icons.comment_outlined,
                    label: "${post.descendants}",
                    onPressed: onViewComments,
                    color: Colors.blue,
                  ),
                  _ActionButton(
                    icon: Icons.add,
                    label: "Add",
                    onPressed: onComment,
                    color: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
