import '../../domain/entities/post_entity.dart';
import '../../domain/repositories/post_repository.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

class PostRepositoryImpl implements PostRepository {
  final PostService postService;

  PostRepositoryImpl(this.postService);

  @override
  Future<void> createPost(PostEntity post) {
    return postService.createPost(
      PostModel(
        id: post.id,
        title: post.title,
        content: post.content,
        authorId: post.authorId,
        author: post.author,
        createdAt: post.createdAt,
        updatedAt: post.updatedAt,
        likes: post.likes,
        likedBy: post.likedBy,
        imageUrl: post.imageUrl,
      ),
    );
  }

  @override
  Future<void> deletePost(String postId, String currentUserId) {
    return postService.deletePost(postId, currentUserId);
  }

  @override
  Stream<List<PostEntity>> getAllPosts() {
    return postService.streamPosts().map((posts) => posts.toList());
  }

  @override
  Future<void> likePost(String postId, String userId) {
    return postService.likePost(postId, userId);
  }

  @override
  Future<void> updatePost(PostEntity post, String currentUserId) {
    return postService.updatePost(
      PostModel(
        id: post.id,
        title: post.title,
        content: post.content,
        authorId: post.authorId,
        author: post.author,
        createdAt: post.createdAt,
        updatedAt: post.updatedAt,
        likes: post.likes,
        likedBy: post.likedBy,
        imageUrl: post.imageUrl,
      ),
      currentUserId,
    );
  }
}
