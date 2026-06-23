import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import 'post_event.dart';
import 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final PostRepository postRepository;

  PostBloc(this.postRepository) : super(PostInitialState()) {
    on<PostLoadEvent>(onPostLoad);
    on<PostAddEvent>(onPostAdd);
    on<PostUpdateEvent>(onPostUpdate);
    on<PostDeleteEvent>(onPostDelete);
  }

  // Chargement des posts
  Future<void> onPostLoad(PostLoadEvent event, Emitter<PostState> emit) async {
    emit(PostLoadingState());
    try {
      final posts = await postRepository.getPosts();
      emit(PostLoadedState(posts));
    } catch (e) {
      emit(PostFailureState(e.toString()));
    }
  }

  // Ajout d'un post
  Future<void> onPostAdd(PostAddEvent event, Emitter<PostState> emit) async {
    emit(PostLoadingState());
    try {
      final Post newPost = Post(
        id: "",
        title: event.title,
        content: event.content,
        authorId: event.authorId,
        author: event.author,
        createAt: event.createAt,
        updateAt: event.updateteAt,
      );
      await postRepository.addPost(newPost);
      emit(PostActionSuccessState());
      // Recharge la liste après l'ajout
      add(PostLoadEvent());
    } catch (e) {
      emit(PostFailureState(e.toString()));
    }
  }

  // Mise à jour d'un post
  Future<void> onPostUpdate(
    PostUpdateEvent event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoadingState());
    try {
      await postRepository.updatePost(event.post);
      emit(PostActionSuccessState());
      add(PostLoadEvent());
    } catch (e) {
      emit(PostFailureState(e.toString()));
    }
  }

  // Suppression d'un post
  Future<void> onPostDelete(
    PostDeleteEvent event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoadingState());
    try {
      await postRepository.deletePost(event.postId);
      emit(PostActionSuccessState());
      add(PostLoadEvent());
    } catch (e) {
      emit(PostFailureState(e.toString()));
    }
  }
}
