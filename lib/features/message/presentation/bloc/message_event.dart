import '../../domain/entities/message.dart';

abstract class MessageEvent {}

class LoadConversationsEvent extends MessageEvent {
  final String userId;
  LoadConversationsEvent(this.userId);
}

class WatchConversationsEvent extends MessageEvent {
  final String userId;
  WatchConversationsEvent(this.userId);
}

class LoadMessagesEvent extends MessageEvent {
  final String conversationId;
  LoadMessagesEvent(this.conversationId);
}

class WatchMessagesEvent extends MessageEvent {
  final String conversationId;
  WatchMessagesEvent(this.conversationId);
}

class SendMessageEvent extends MessageEvent {
  final Message message;
  SendMessageEvent(this.message);
}

class CreateConversationEvent extends MessageEvent {
  final List<String> participants;
  CreateConversationEvent(this.participants);
}

class MarkAsReadEvent extends MessageEvent {
  final String conversationId;
  final String userId;
  MarkAsReadEvent(this.conversationId, this.userId);
}

class DeleteConversationEvent extends MessageEvent {
  final String conversationId;
  DeleteConversationEvent(this.conversationId);
}
