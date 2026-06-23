import '../../domain/entities/message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/message_repository.dart';
import '../models/message_model.dart';
import '../services/message_firebase_service.dart';

class MessageRepositoryImpl implements MessageRepository {
  final MessageFirebaseService service;

  MessageRepositoryImpl(this.service);

  @override
  Future<List<Conversation>> getConversations(String userId) async {
    return await service.getConversations(userId);
  }

  @override
  Future<Conversation?> getConversation(String conversationId) async {
    return await service.getConversation(conversationId);
  }

  @override
  Future<String> createConversation(List<String> participants) async {
    return await service.createConversation(participants);
  }

  @override
  Future<void> sendMessage(Message message) async {
    final model = MessageModel(
      id: message.id,
      conversationId: message.conversationId,
      senderId: message.senderId,
      senderName: message.senderName,
      content: message.content,
      timestamp: message.timestamp,
      isRead: message.isRead,
    );
    await service.sendMessage(model);
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    return await service.getMessages(conversationId);
  }

  @override
  Stream<List<Message>> watchMessages(String conversationId) {
    return service.watchMessages(conversationId);
  }

  @override
  Stream<List<Conversation>> watchConversations(String userId) {
    return service.watchConversations(userId);
  }

  @override
  Future<void> markAsRead(String conversationId, String userId) async {
    await service.markAsRead(conversationId, userId);
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    await service.deleteConversation(conversationId);
  }
}
