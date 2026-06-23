import '../../domain/entities/message.dart';
import '../../domain/entities/conversation.dart';

abstract class MessageState {}

class MessageInitialState extends MessageState {}

class MessageLoadingState extends MessageState {}

class ConversationsLoadedState extends MessageState {
  final List<Conversation> conversations;
  ConversationsLoadedState(this.conversations);
}

class MessagesLoadedState extends MessageState {
  final List<Message> messages;
  final String conversationId;
  MessagesLoadedState(this.messages, this.conversationId);
}

class ConversationCreatedState extends MessageState {
  final String conversationId;
  ConversationCreatedState(this.conversationId);
}

class MessageSentState extends MessageState {}

class MessageErrorState extends MessageState {
  final String error;
  MessageErrorState(this.error);
}
