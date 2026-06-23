import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../user/presentation/bloc/user_app_bloc.dart';
import '../../../user/presentation/bloc/user_app_event.dart';
import '../../../user/presentation/bloc/user_app_state.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';
import '../bloc/message_state.dart';

class MessageListPage extends StatefulWidget {
  const MessageListPage({super.key});

  @override
  State<MessageListPage> createState() => _MessageListPageState();
}

class _MessageListPageState extends State<MessageListPage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticatedState) {
      context.read<MessageBloc>().add(
        WatchConversationsEvent(authState.user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      return const Center(child: Text('Non connecté'));
    }
    final currentUserId = authState.user.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_search),
            onPressed: () => _showNewConversationDialog(context, currentUserId),
          ),
        ],
      ),
      body: BlocBuilder<MessageBloc, MessageState>(
        builder: (context, state) {
          if (state is MessageLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ConversationsLoadedState) {
            if (state.conversations.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.message_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'Aucune conversation',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Appuyez sur + pour démarrer une conversation',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              itemCount: state.conversations.length,
              itemBuilder: (context, index) {
                final conversation = state.conversations[index];
                final otherUserId = conversation.participants.firstWhere(
                  (id) => id != currentUserId,
                  orElse: () => '',
                );
                return _ConversationTile(
                  conversation: conversation,
                  otherUserId: otherUserId,
                  currentUserId: currentUserId,
                );
              },
            );
          }
          if (state is MessageErrorState) {
            return Center(child: Text('Erreur : ${state.error}'));
          }
          return const SizedBox();
        },
      ),
    );
  }

  void _showNewConversationDialog(BuildContext context, String currentUserId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final userBloc = context.read<UserAppBloc>();
        userBloc.add(SearchUserAppsEvent(''));

        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (ctx, scrollController) {
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Nouvelle conversation',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<UserAppBloc, UserAppState>(
                    builder: (context, state) {
                      if (state is UserAppListLoadingState) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state is UserAppListLoadedState) {
                        final users = state.users
                            .where((u) => u.userId != currentUserId)
                            .toList();
                        return ListView.builder(
                          controller: scrollController,
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            return ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  user.displayName.isNotEmpty
                                      ? user.displayName[0].toUpperCase()
                                      : '?',
                                ),
                              ),
                              title: Text(user.displayName),
                              subtitle: Text(user.bio ?? ''),
                              onTap: () {
                                Navigator.pop(ctx);
                                context.read<MessageBloc>().add(
                                  CreateConversationEvent([
                                    currentUserId,
                                    user.userId,
                                  ]),
                                );
                              },
                            );
                          },
                        );
                      }
                      return const Center(
                        child: Text('Rechercher un utilisateur'),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final dynamic conversation;
  final String otherUserId;
  final String currentUserId;

  const _ConversationTile({
    required this.conversation,
    required this.otherUserId,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: const Icon(Icons.person)),
      title: Text(
        'Utilisateur',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        conversation.lastMessage.isNotEmpty
            ? conversation.lastMessage
            : 'Aucun message',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        _formatDate(conversation.lastMessageTime),
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      onTap: () {
        context.push(
          '/messages/chat',
          extra: {
            'conversationId': conversation.id,
            'otherUserId': otherUserId,
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 7) return '${date.day}/${date.month}';
    if (diff.inDays > 0) return '${diff.inDays}j';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}min';
    return "maintenant";
  }
}
