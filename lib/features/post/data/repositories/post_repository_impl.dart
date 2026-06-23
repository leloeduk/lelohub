import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../services/post_firebase_service.dart';
import '../models/post_model.dart';

class PostRepositoryImpl implements PostRepository {
  final PostFirebaseService postFirebaseServices;

  PostRepositoryImpl(this.postFirebaseServices);

  @override
  Future<void> addPost(Post post) async {
    try {
      final postModel = PostModel(
        id: post.id,
        title: post.title,
        authorId: post.authorId,
        author: post.author,
        content: post.content,
        createAt: post.createAt,
        updateAt: post.updateAt,
      );
      await postFirebaseServices.addPost(postModel);
    } catch (e) {
      Exception("Erreur d'ajoute des données");
    }
  }

  @override
  Future<List<Post>> getPosts() async {
    final postModels = await postFirebaseServices.getPosts();
    return postModels.map((model) => model as Post).toList();
  }

  @override
  Future<void> updatePost(Post post) async {
    try {
      final postModel = PostModel(
        id: post.id,
        title: post.title,
        authorId: post.authorId,
        author: post.author,
        content: post.content,
        createAt: post.createAt,
        updateAt: post.updateAt,
      );
      await postFirebaseServices.updatePost(postModel);
    } catch (e) {
      Exception("Erreur de mise ajoute des données");
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await postFirebaseServices.deletePost(postId);
    } catch (e) {
      Exception("Erreur de suppression");
    }
  }
}
