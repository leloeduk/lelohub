import '../../domain/entities/post.dart';

abstract class PostEvent {}

class PostLoadEvent extends PostEvent {}

class PostAddEvent extends PostEvent {
  final String title;
  final String content;
  final String authorId;
  final String author;
  final DateTime createAt;
  final DateTime updateteAt;

  PostAddEvent({
    required this.title,
    required this.content,
    required this.authorId,
    required this.author,
    required this.createAt,
    required this.updateteAt,
  });
}

class PostUpdateEvent extends PostEvent {
  final Post post;
  PostUpdateEvent(this.post);
}

class PostDeleteEvent extends PostEvent {
  final String postId;
  PostDeleteEvent(this.postId);
}
