import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import '../models/conversation_model.dart';

class MessageFirebaseService {
  final _messagesCollection = FirebaseFirestore.instance.collection('messages');
  final _conversationsCollection = FirebaseFirestore.instance.collection(
    'conversations',
  );

  // Conversations
  Stream<List<ConversationModel>> watchConversations(String userId) {
    return _conversationsCollection
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ConversationModel.fromDocument(doc))
              .toList(),
        );
  }

  Future<List<ConversationModel>> getConversations(String userId) async {
    final snapshot = await _conversationsCollection
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ConversationModel.fromDocument(doc))
        .toList();
  }

  Future<ConversationModel?> getConversation(String conversationId) async {
    final doc = await _conversationsCollection.doc(conversationId).get();
    if (!doc.exists) return null;
    return ConversationModel.fromDocument(doc);
  }

  Future<String> createConversation(List<String> participants) async {
    final doc = await _conversationsCollection.add({
      'participants': participants,
      'lastMessage': '',
      'lastMessageTime': Timestamp.now(),
      'lastMessageSenderId': '',
      'unreadCount': 0,
    });
    return doc.id;
  }

  // Messages
  Stream<List<MessageModel>> watchMessages(String conversationId) {
    return _messagesCollection
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromDocument(doc))
              .toList(),
        );
  }

  Future<List<MessageModel>> getMessages(String conversationId) async {
    final snapshot = await _messagesCollection
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('timestamp', descending: false)
        .get();
    return snapshot.docs.map((doc) => MessageModel.fromDocument(doc)).toList();
  }

  Future<void> sendMessage(MessageModel message) async {
    // Ajouter le message
    await _messagesCollection.add(message.toJson());

    // Mettre à jour la conversation
    await _conversationsCollection.doc(message.conversationId).update({
      'lastMessage': message.content,
      'lastMessageTime': Timestamp.fromDate(message.timestamp),
      'lastMessageSenderId': message.senderId,
      'unreadCount': FieldValue.increment(1),
    });
  }

  Future<void> markAsRead(String conversationId, String userId) async {
    // Mettre à jour le compteur de non-lus
    await _conversationsCollection.doc(conversationId).update({
      'unreadCount': 0,
    });
  }

  Future<void> deleteConversation(String conversationId) async {
    // Supprimer tous les messages de la conversation
    final messagesSnapshot = await _messagesCollection
        .where('conversationId', isEqualTo: conversationId)
        .get();
    for (final doc in messagesSnapshot.docs) {
      await doc.reference.delete();
    }
    // Supprimer la conversation
    await _conversationsCollection.doc(conversationId).delete();
  }

  /// Vérifie si une conversation existe entre deux utilisateurs
  Future<String?> findExistingConversation(
    String userId1,
    String userId2,
  ) async {
    final snapshot = await _conversationsCollection
        .where('participants', arrayContains: userId1)
        .get();
    for (final doc in snapshot.docs) {
      final participants = List<String>.from(doc['participants'] ?? []);
      if (participants.contains(userId2)) {
        return doc.id;
      }
    }
    return null;
  }
}
