import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;

import '../models/post_model.dart';

class PostFirebaseService {
  final postsCollection = FirebaseFirestore.instance.collection('posts');

  Future<void> addPost(PostModel post) async {
    await postsCollection.add(post.toJson());
  }

  Future<List<PostModel>> getPosts() async {
    final querySnapshot = await postsCollection.get();
    return querySnapshot.docs
        .map((doc) => PostModel.fromDocument(doc))
        .toList();
  }

  Future<void> updatePost(PostModel post) async {
    await postsCollection.doc(post.id).update(post.toJson());
  }

  Future<void> deletePost(String postId) async {
    await postsCollection.doc(postId).delete();
  }
}
