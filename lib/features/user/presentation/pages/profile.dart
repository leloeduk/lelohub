import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/user_app_bloc.dart';
import '../bloc/user_app_event.dart';
import '../bloc/user_app_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class ProfilePage extends StatefulWidget {
  final String? userId; // null = profil de l'utilisateur courant
  const ProfilePage({super.key, this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late String targetUserId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _resolveTargetUser();
  }

  void _resolveTargetUser() {
    final authState = context.read<AuthBloc>().state;
    if (widget.userId != null) {
      targetUserId = widget.userId!;
    } else if (authState is AuthAuthenticatedState) {
      targetUserId = authState.user.id;
    } else {
      // Non authentifié : retour à login
      if (mounted) context.go('/login');
      return;
    }
    // Charger le profil
    context.read<UserAppBloc>().add(LoadUserAppEvent(targetUserId));
    _isLoading = false;
  }

  bool _isOwnProfile() {
    final authState = context.read<AuthBloc>().state;
    return authState is AuthAuthenticatedState &&
        authState.user.id == targetUserId;
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer mon compte'),
        content: const Text(
          'Cette action est irréversible. Tous vos posts et données seront supprimés.\n\nVoulez-vous vraiment continuer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      // Supprimer le document Firestore de l'utilisateur
      context.read<UserAppBloc>().add(DeleteUserAppEvent(targetUserId));
      // Déconnecter Firebase Auth
      context.read<AuthBloc>().add(AuthSignOutEvent());
      // Rediriger vers login
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthSignOutEvent());
              context.go('/login');
            },
          ),
          if (_isOwnProfile())
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                final currentState = context.read<UserAppBloc>().state;
                if (currentState is UserAppLoadedState) {
                  context.push('/profile/edit', extra: currentState.userApp);
                }
              },
            ),
        ],
      ),
      body: BlocListener<UserAppBloc, UserAppState>(
        listener: (context, state) {
          if (state is UserAppErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        child: BlocBuilder<UserAppBloc, UserAppState>(
          builder: (context, state) {
            if (state is UserAppLoadingState || _isLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is UserAppLoadedState) {
              final user = state.userApp;
              return SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 30),
                      CircleAvatar(
                        radius: 80,
                        backgroundImage:
                            user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                            ? NetworkImage(user.avatarUrl!)
                            : null,
                        child:
                            (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                            ? const Icon(Icons.person, size: 70)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.displayName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 200,
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey.shade200,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: user.bio != null
                                ? Text(
                                    user.bio!,
                                    style: const TextStyle(fontSize: 16),
                                    textAlign: TextAlign.center,
                                  )
                                : Text(
                                    "Bio vide ....",
                                    style: TextStyle(color: Colors.black),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_isOwnProfile()) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                final currentState = context
                                    .read<UserAppBloc>()
                                    .state;
                                if (currentState is UserAppLoadedState) {
                                  print("1");

                                  print(currentState.userApp.displayName);

                                  print("2");

                                  context.push('/profile/edit');

                                  print("3");
                                }
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Modifier'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _deleteAccount,
                              icon: const Icon(
                                Icons.delete_forever,
                                color: Colors.red,
                              ),
                              label: const Text('Supprimer'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            } else if (state is UserAppNotFoundState) {
              return const Center(child: Text('Utilisateur non trouvé'));
            } else if (state is UserAppErrorState) {
              return Center(child: Text('Erreur : ${state.error}'));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
