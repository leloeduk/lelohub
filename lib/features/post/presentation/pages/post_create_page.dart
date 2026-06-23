import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lelohub/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:lelohub/features/post/presentation/bloc/post_bloc.dart';
import 'package:lelohub/features/post/presentation/bloc/post_event.dart';

import '../../../auth/presentation/bloc/auth_state.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Créer un post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Contenu'),
              maxLines: 5,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                context.read<PostBloc>().add(
                  PostAddEvent(
                    title: _titleController.text,
                    content: _contentController.text,
                    authorId: user.id,
                    author: user.name,
                    createAt: DateTime.now(),
                    updateteAt: DateTime.now(),
                  ),
                );

                context.go("/home");
              },
              child: const Text('Publier'),
            ),
          ],
        ),
      ),
    );
  }
}
