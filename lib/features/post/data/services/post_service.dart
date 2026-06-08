import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/post_model.dart';

class PostService {
  final FirebaseFirestore _database = FirebaseFirestore.instance;

  /// Retourne un flux des posts triés par date de création.
  Stream<List<PostModel>> streamPosts() {
    return _database
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return PostModel.fromJson({...doc.data(), 'id': doc.id});
          }).toList();
        });
  }

  Future<void> createPost(PostModel post) async {
    await _database.collection('posts').add({
      'title': post.title,
      'content': post.content,
      'authorId': post.authorId,
      'author': post.author,
      'createdAt': post.createdAt.toIso8601String(),
      'updatedAt': post.updatedAt?.toIso8601String(),
      'likes': post.likes,
      'likedBy': post.likedBy,
      'imageUrl': post.imageUrl,
    });
  }

  Future<void> updatePost(PostModel post, String currentUserId) async {
    // SÉCURITÉ : Vérifier que seul l'auteur peut modifier
    if (post.authorId != currentUserId) {
      throw Exception('Accès refusé : seul l\'auteur peut modifier ce post');
    }
    await _database.collection('posts').doc(post.id).update({
      'title': post.title,
      'content': post.content,
      'updatedAt': post.updatedAt?.toIso8601String(),
      'imageUrl': post.imageUrl,
    });
  }

  Future<void> deletePost(String postId, String currentUserId) async {
    // SÉCURITÉ : Vérifier que seul l'auteur peut supprimer
    final doc = await _database.collection('posts').doc(postId).get();
    if (!doc.exists) return;

    final authorId = doc.data()?['authorId'] as String? ?? '';
    if (authorId != currentUserId) {
      throw Exception('Accès refusé : seul l\'auteur peut supprimer ce post');
    }
    await _database.collection('posts').doc(postId).delete();
  }

  Future<void> likePost(String postId, String userId) async {
    final postRef = _database.collection('posts').doc(postId);
    await _database.runTransaction((transaction) async {
      final snapshot = await transaction.get(postRef);
      if (!snapshot.exists) {
        return;
      }

      final data = snapshot.data();
      final likedBy = <String>[];
      if (data != null && data['likedBy'] is List) {
        likedBy.addAll(
          List<String>.from(
            (data['likedBy'] as List).map((item) => item.toString()),
          ),
        );
      }

      if (likedBy.contains(userId)) {
        return;
      }

      transaction.update(postRef, {
        'likes': FieldValue.increment(1),
        'likedBy': FieldValue.arrayUnion([userId]),
      });
    });
  }
}
