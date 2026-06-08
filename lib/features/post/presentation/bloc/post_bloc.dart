import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/post_entity.dart';
import '../../domain/repositories/post_repository.dart';
import 'post_event.dart';
import 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final PostRepository postRepository;
  // Ecoute le flux des posts pour garder l'interface à jour.
  StreamSubscription<List<PostEntity>>? _postsSubscription;

  PostBloc(this.postRepository) : super(PostInitial()) {
    on<PostLoadRequested>(_onLoadRequested);
    on<PostListUpdated>(_onListUpdated);
    on<PostCreateRequested>(_onCreateRequested);
    on<PostUpdateRequested>(_onUpdateRequested);
    on<PostDeleteRequested>(_onDeleteRequested);
    on<PostLikeRequested>(_onLikeRequested);
  }

  Future<void> _onLoadRequested(
    PostLoadRequested event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoading());
    // Si une ancienne écoute existe, on la coupe avant d'en créer une nouvelle.
    await _postsSubscription?.cancel();
    _postsSubscription = postRepository.getAllPosts().listen(
      (posts) => add(PostListUpdated(posts)),
      onError: (error) => emit(PostFailure(error.toString())),
    );
  }

  Future<void> _onListUpdated(
    PostListUpdated event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoaded(event.posts));
  }

  Future<void> _onCreateRequested(
    PostCreateRequested event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoading());
    try {
      final post = PostEntity(
        id: '',
        title: event.title,
        content: event.content,
        authorId: event.authorId,
        author: event.author,
        createdAt: DateTime.now(),
      );
      await postRepository.createPost(post);
      emit(PostActionSuccess());
    } catch (e) {
      emit(PostFailure(e.toString()));
    }
  }

  Future<void> _onUpdateRequested(
    PostUpdateRequested event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoading());
    try {
      await postRepository.updatePost(event.post, event.currentUserId);
      emit(PostActionSuccess());
    } catch (e) {
      emit(PostFailure(e.toString()));
    }
  }

  Future<void> _onDeleteRequested(
    PostDeleteRequested event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoading());
    try {
      await postRepository.deletePost(event.postId, event.currentUserId);
      emit(PostActionSuccess());
    } catch (e) {
      emit(PostFailure(e.toString()));
    }
  }

  Future<void> _onLikeRequested(
    PostLikeRequested event,
    Emitter<PostState> emit,
  ) async {
    try {
      await postRepository.likePost(event.postId, event.userId);
    } catch (e) {
      emit(PostFailure(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _postsSubscription?.cancel();
    return super.close();
  }
}
