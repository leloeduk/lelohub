import '../entities/post.dart';

abstract class PostRepository {
  //create
  Future<void> addPost(Post post);
  //Read
  Future<List<Post>> getPosts();
  //update
  Future<void> updatePost(Post post);
  //delete
  Future<void> deletePost(String postId);
}
