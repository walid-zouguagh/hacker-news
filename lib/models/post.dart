class Post {
  final int id;
  final String title;
  final String by; // The username
  final int score; // The upvotes
  final int descendants; // Total comments
  final int time; // Unix timestamp
  final String? url; // Link for WebView
  final String? text; // The post description/body
  final List<int> kids; // The IDs of the post's comments

  Post({
    required this.id,
    required this.title,
    required this.by,
    required this.score,
    required this.descendants,
    required this.time,
    this.url,
    this.text,
    this.kids = const [],
  });

  // Factory constructor to create a Post from JSON
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'] ?? '',
      by: json['by'] ?? 'Unknown',
      score: json['score'] ?? 0,
      descendants: json['descendants'] ?? 0,
      time: json['time'] ?? 0,
      url: json['url'],
      text: json['text'],
      kids: List<int>.from(json['kids'] ?? []),
    );
  }
}