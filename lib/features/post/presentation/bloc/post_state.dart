import '../../domain/entities/post_entity.dart';

abstract class PostState {}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostLoaded extends PostState {
  final List<PostEntity> posts;

  PostLoaded(this.posts);
}

class PostActionSuccess extends PostState {}

class PostFailure extends PostState {
  final String message;

  PostFailure(this.message);
}
