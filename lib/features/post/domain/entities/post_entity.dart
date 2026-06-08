class PostEntity {
  final String id;
  final String title;
  final String content;
  final String authorId;
  final String author;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int likes;
  final List<String> likedBy;
  final String imageUrl;

  PostEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.authorId,
    required this.author,
    required this.createdAt,
    this.updatedAt,
    this.likes = 0,
    this.likedBy = const [],
    this.imageUrl = '',
  });
}
