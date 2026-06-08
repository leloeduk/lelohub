import '../../domain/entities/post_entity.dart';

abstract class PostEvent {}

class PostLoadRequested extends PostEvent {}

class PostListUpdated extends PostEvent {
  final List<PostEntity> posts;

  PostListUpdated(this.posts);
}

class PostCreateRequested extends PostEvent {
  final String title;
  final String content;
  final String authorId;
  final String author;

  PostCreateRequested(this.title, this.content, this.authorId, this.author);
}

class PostUpdateRequested extends PostEvent {
  final PostEntity post;
  final String currentUserId;

  PostUpdateRequested(this.post, this.currentUserId);
}

class PostDeleteRequested extends PostEvent {
  final String postId;
  final String currentUserId;

  PostDeleteRequested(this.postId, this.currentUserId);
}

class PostLikeRequested extends PostEvent {
  final String postId;
  final String userId;

  PostLikeRequested(this.postId, this.userId);
}
