// import 'dart:async';

// import 'package:flutter_test/flutter_test.dart';
// import 'package:lelohub/features/post/domain/entities/post.dart';
// import 'package:lelohub/features/post/domain/repositories/post_repository.dart';
// import 'package:lelohub/features/post/presentation/bloc/post_bloc.dart';
// import 'package:lelohub/features/post/presentation/bloc/post_event.dart';
// import 'package:lelohub/features/post/presentation/bloc/post_state.dart';

// class FakePostRepository implements PostRepository {
//   final StreamController<List<PostEntity>> _controller =
//       StreamController<List<PostEntity>>.broadcast();
//   bool createThrows = false;
//   bool updateThrows = false;
//   bool deleteThrows = false;
//   bool likeThrows = false;
//   bool createCalled = false;
//   bool updateCalled = false;
//   bool deleteCalled = false;
//   bool likeCalled = false;

//   @override
//   Future<void> createPost(PostEntity post) async {
//     createCalled = true;
//     if (createThrows) {
//       throw Exception('create failed');
//     }
//   }

//   @override
//   Future<void> deletePost(String postId, String currentUserId) async {
//     deleteCalled = true;
//     if (deleteThrows) {
//       throw Exception('delete failed');
//     }
//   }

//   @override
//   Future<void> likePost(String postId, String userId) async {
//     likeCalled = true;
//     if (likeThrows) {
//       throw Exception('like failed');
//     }
//   }

//   @override
//   Stream<List<PostEntity>> getAllPosts() => _controller.stream;

//   @override
//   Future<void> updatePost(PostEntity post, String currentUserId) async {
//     updateCalled = true;
//     if (updateThrows) {
//       throw Exception('update failed');
//     }
//   }

//   void addPosts(List<PostEntity> posts) {
//     _controller.add(posts);
//   }

//   Future<void> close() async {
//     await _controller.close();
//   }
// }

// void main() {
//   group('PostBloc', () {
//     test('loads posts from repository stream', () async {
//       final repository = FakePostRepository();
//       final bloc = PostBloc(repository);
//       final expectedPosts = [
//         PostEntity(
//           id: '1',
//           title: 'Titre 1',
//           content: 'Contenu 1',
//           authorId: 'user1',
//           author: 'User 1',
//           createdAt: DateTime.now(),
//         ),
//       ];

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([
//           isA<PostLoading>(),
//           predicate<PostState>((state) {
//             return state is PostLoaded && state.posts == expectedPosts;
//           }),
//         ]),
//       );

//       bloc.add(PostLoadRequested());
//       await Future<void>.delayed(Duration.zero);
//       repository.addPosts(expectedPosts);
//       await future;
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostActionSuccess on successful create', () async {
//       final repository = FakePostRepository();
//       final bloc = PostBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostLoading>(), isA<PostActionSuccess>()]),
//       );

//       bloc.add(PostCreateRequested('titre', 'contenu', 'user1', 'User 1'));
//       await future;
//       expect(repository.createCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostFailure when create fails', () async {
//       final repository = FakePostRepository();
//       repository.createThrows = true;
//       final bloc = PostBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostLoading>(), isA<PostFailure>()]),
//       );

//       bloc.add(PostCreateRequested('titre', 'contenu', 'user1', 'User 1'));
//       await future;
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostActionSuccess on successful update', () async {
//       final repository = FakePostRepository();
//       final bloc = PostBloc(repository);
//       final post = PostEntity(
//         id: '1',
//         title: 'Titre',
//         content: 'Contenu',
//         authorId: 'user1',
//         author: 'User 1',
//         createdAt: DateTime.now(),
//       );

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostLoading>(), isA<PostActionSuccess>()]),
//       );

//       bloc.add(PostUpdateRequested(post, 'user1'));
//       await future;
//       expect(repository.updateCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostFailure when update fails', () async {
//       final repository = FakePostRepository();
//       repository.updateThrows = true;
//       final bloc = PostBloc(repository);
//       final post = PostEntity(
//         id: '1',
//         title: 'Titre',
//         content: 'Contenu',
//         authorId: 'user1',
//         author: 'User 1',
//         createdAt: DateTime.now(),
//       );

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostLoading>(), isA<PostFailure>()]),
//       );

//       bloc.add(PostUpdateRequested(post, 'user1'));
//       await future;
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostActionSuccess on successful delete', () async {
//       final repository = FakePostRepository();
//       final bloc = PostBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostLoading>(), isA<PostActionSuccess>()]),
//       );

//       bloc.add(PostDeleteRequested('post1', 'user1'));
//       await future;
//       expect(repository.deleteCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostFailure when delete fails', () async {
//       final repository = FakePostRepository();
//       repository.deleteThrows = true;
//       final bloc = PostBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostLoading>(), isA<PostFailure>()]),
//       );

//       bloc.add(PostDeleteRequested('post1', 'user1'));
//       await future;
//       await bloc.close();
//       await repository.close();
//     });

//     test('calls likePost on successful like', () async {
//       final repository = FakePostRepository();
//       final bloc = PostBloc(repository);

//       bloc.add(PostLikeRequested('post1', 'user1'));
//       await Future<void>.delayed(Duration.zero);

//       expect(repository.likeCalled, isTrue);
//       expect(bloc.state, isA<PostInitial>());
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits PostFailure when like fails', () async {
//       final repository = FakePostRepository();
//       repository.likeThrows = true;
//       final bloc = PostBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<PostFailure>()]),
//       );

//       bloc.add(PostLikeRequested('post1', 'user1'));
//       await future;
//       await bloc.close();
//       await repository.close();
//     });
//   });
// }
