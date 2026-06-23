// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../auth/data/services/firebase_auth_service.dart';
// import '../../domain/entities/post.dart';
// import '../bloc/post_bloc.dart';
// import '../bloc/post_event.dart';
// import '../bloc/post_state.dart';

// class PostListPage extends StatelessWidget {
//   final FirebaseAuthService authService;

//   const PostListPage({super.key, required this.authService});

//   @override
//   Widget build(BuildContext context) {
//     final currentUser = authService.getUser();
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Posts'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               await authService.signOut();
//               Navigator.of(context).pushReplacementNamed('/login');
//             },
//           ),
//         ],
//       ),
//       body: BlocConsumer<PostBloc, PostState>(
//         listener: (context, state) {
//           if (state is PostFailureState) {
//             ScaffoldMessenger.of(
//               context,
//             ).showSnackBar(SnackBar(content: Text(state.message)));
//           }
//           if (state is PostActionSuccessState) {
//             ScaffoldMessenger.of(
//               context,
//             ).showSnackBar(const SnackBar(content: Text('Action réussie !')));
//           }
//         },
//         builder: (context, state) {
//           if (state is PostLoadingState) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (state is PostLoadedState) {
//             final posts = state.posts;
//             if (posts.isEmpty) {
//               return const Center(child: Text('Aucun post'));
//             }
//             return ListView.builder(
//               itemCount: posts.length,
//               itemBuilder: (context, index) {
//                 final post = posts[index];
//                 final isAuthor = post.authorId == currentUser?.uid;
//                 return Card(
//                   margin: const EdgeInsets.all(8),
//                   child: ListTile(
//                     title: Text(post.title),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('par ${post.author}'),
//                         const SizedBox(height: 4),
//                         Text(post.content),
//                       ],
//                     ),
//                     trailing: isAuthor
//                         ? Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.edit),
//                                 onPressed: () => _editPost(context, post),
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.delete),
//                                 onPressed: () => _deletePost(context, post.id),
//                               ),
//                             ],
//                           )
//                         : null,
//                   ),
//                 );
//               },
//             );
//           }
//           return const SizedBox();
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         child: const Icon(Icons.add),
//         onPressed: () => _createPost(
//           context,
//           currentUser?.uid ?? '',
//           currentUser?.displayName ?? 'Anonyme',
//         ),
//       ),
//     );
//   }

//   void _createPost(BuildContext context, String userId, String userName) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => PostFormPage(
//           existingPost: null,
//           currentUserId: userId,
//           currentUserName: userName,
//         ),
//       ),
//     );
//   }

//   // void _editPost(BuildContext context, Post post) {
//   //   Navigator.push(
//   //     context,
//   //     MaterialPageRoute(
//   //       builder: (context) => PostFormPage(
//   //         existingPost: post,
//   //         currentUserId: post.authorId,
//   //         currentUserName: post.author,
//   //       ),
//   //     ),
//   //   );
//   // }

//   void _deletePost(BuildContext context, String postId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Supprimer'),
//         content: const Text('Voulez-vous vraiment supprimer ce post ?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Annuler'),
//           ),
//           TextButton(
//             onPressed: () {
//               context.read<PostBloc>().add(PostDeleteEvent(postId));
//               Navigator.pop(context);
//             },
//             child: const Text('Supprimer'),
//           ),
//         ],
//       ),
//     );
//   }
// }
