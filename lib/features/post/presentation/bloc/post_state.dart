import '../../domain/entities/post.dart';

abstract class PostState {}

class PostInitialState extends PostState {}

class PostLoadingState extends PostState {}

class PostLoadedState extends PostState {
  final List<Post> posts;
  PostLoadedState(this.posts);
}

class PostActionSuccessState extends PostState {}

class PostFailureState extends PostState {
  final String message;
  PostFailureState(this.message);
}
