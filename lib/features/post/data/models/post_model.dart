import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/post.dart';

class PostModel extends Post {
  PostModel({
    required super.id,
    required super.title,
    required super.authorId,
    required super.author,
    required super.content,
    required super.createAt,
    required super.updateAt,
  });

  // Convertir un document Firestore en PostModel
  factory PostModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      title: data['title'] ?? '',
      authorId: data['authorId'] ?? '',
      author: data['author'] ?? '',
      content: data['content'] ?? '',
      createAt: data['createAt'] != null
          ? (data['createAt'] as Timestamp).toDate()
          : DateTime.now(),
      updateAt: data['updateAt'] != null
          ? (data['updateAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // Convertir un PostModel vers un json pour Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'authorId': authorId,
      'author': author,
      'content': content,
      'createAt': createAt,
      'updateAt': updateAt,
    };
  }
}
