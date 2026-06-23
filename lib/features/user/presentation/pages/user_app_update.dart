import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/user_app_bloc.dart';
import '../bloc/user_app_event.dart';
import '../bloc/user_app_state.dart';

class UpdateProfilePage extends StatefulWidget {
  final String userId;
  const UpdateProfilePage({super.key, required this.userId});

  @override
  State<UpdateProfilePage> createState() => _UpdateProfilePageState();
}

class _UpdateProfilePageState extends State<UpdateProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _avatarController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _avatarController = TextEditingController();

    // Charger le profil à partir de l'userId
    context.read<UserAppBloc>().add(LoadUserAppEvent(widget.userId));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final state = context.read<UserAppBloc>().state;
      if (state is UserAppLoadedState) {
        final updatedUser = state.userApp.copyWith(
          displayName: _nameController.text.trim(),
          bio: _bioController.text.trim().isEmpty
              ? null
              : _bioController.text.trim(),
          avatarUrl: _avatarController.text.trim().isEmpty
              ? null
              : _avatarController.text.trim(),
        );
        context.read<UserAppBloc>().add(UpdateUserAppEvent(updatedUser));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profil mis à jour')));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le profil')),
      body: BlocBuilder<UserAppBloc, UserAppState>(
        builder: (context, state) {
          if (state is UserAppLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UserAppLoadedState) {
            // Remplir les champs une seule fois
            if (_nameController.text.isEmpty) {
              _nameController.text = state.userApp.displayName;
              _bioController.text = state.userApp.bio ?? '';
              _avatarController.text = state.userApp.avatarUrl ?? '';
            }
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nom affiché',
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bioController,
                      decoration: const InputDecoration(labelText: 'Bio'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _avatarController,
                      decoration: const InputDecoration(
                        labelText: 'URL de l’avatar',
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _save,
                      child: const Text('Enregistrer'),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is UserAppNotFoundState) {
            return const Center(child: Text('Utilisateur non trouvé'));
          } else if (state is UserAppErrorState) {
            return Center(child: Text('Erreur : ${state.error}'));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
