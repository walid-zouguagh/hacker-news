class Comment {
  final int id;
  final String by;
  final String text;
  final int time;
  final List<int> kids;
  final int parent;
  final int level; // To handle indentation

  Comment({
    required this.id,
    required this.by,
    required this.text,
    required this.time,
    this.kids = const [],
    required this.parent,
    this.level = 0,
  });

  factory Comment.fromJson(Map<String, dynamic> json, {int level = 0}) {
    return Comment(
      id: json['id'],
      by: json['by'] ?? 'Unknown',
      text: json['text'] ?? '',
      time: json['time'] ?? 0,
      kids: List<int>.from(json['kids'] ?? []),
      parent: json['parent'],
      level: level,
    );
  }
}
