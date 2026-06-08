import '../entities/post_entity.dart';

abstract class PostRepository {
  Stream<List<PostEntity>> getAllPosts();
  Future<void> createPost(PostEntity post);
  Future<void> updatePost(PostEntity post, String currentUserId);
  Future<void> deletePost(String postId, String currentUserId);
  Future<void> likePost(String postId, String userId);
}
