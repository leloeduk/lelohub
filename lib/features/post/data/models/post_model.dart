import '../../domain/entities/post_entity.dart';

class PostModel extends PostEntity {
  PostModel({
    required super.id,
    required super.title,
    required super.content,
    required super.authorId,
    required super.author,
    required super.createdAt,
    super.updatedAt,
    super.likes,
    super.likedBy,
    super.imageUrl,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final likedByData = json['likedBy'];
    return PostModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      authorId: json['authorId'] ?? '',
      author: json['author'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      likes: json['likes'] ?? 0,
      likedBy: likedByData is List
          ? List<String>.from(likedByData.map((item) => item.toString()))
          : [],
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'authorId': authorId,
      'author': author,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'likes': likes,
      'likedBy': likedBy,
      'imageUrl': imageUrl,
    };
  }
}
