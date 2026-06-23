import '../entities/message.dart';
import '../entities/conversation.dart';

abstract class MessageRepository {
  Future<List<Conversation>> getConversations(String userId);
  Future<Conversation?> getConversation(String conversationId);
  Future<String> createConversation(List<String> participants);
  Future<void> sendMessage(Message message);
  Future<List<Message>> getMessages(String conversationId);
  Stream<List<Message>> watchMessages(String conversationId);
  Stream<List<Conversation>> watchConversations(String userId);
  Future<void> markAsRead(String conversationId, String userId);
  Future<void> deleteConversation(String conversationId);
}
