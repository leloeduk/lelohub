class Post {
  final String id;
  final String title;
  final String authorId;
  final String author;
  final String content;
  final DateTime createAt;
  final DateTime updateAt;

  Post({
    required this.id,
    required this.title,
    required this.authorId,
    required this.author,
    required this.content,
    required this.createAt,
    required this.updateAt,
  });

  Post copyWith({
    String? id,
    String? title,
    String? authorId,
    String? author,
    String? content,
    DateTime? createAt,
    DateTime? updateAt,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      authorId: authorId ?? this.authorId,
      author: author ?? this.author,
      content: content ?? this.content,
      createAt: createAt ?? this.createAt,
      updateAt: updateAt ?? this.updateAt,
    );
  }
}
