import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';
import 'message_event.dart';
import 'message_state.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final MessageRepository messageRepository;
  StreamSubscription<List<Message>>? _messagesSubscription;
  StreamSubscription<List<dynamic>>? _conversationsSubscription;

  MessageBloc(this.messageRepository) : super(MessageInitialState()) {
    on<LoadConversationsEvent>(_onLoadConversations);
    on<WatchConversationsEvent>(_onWatchConversations);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<WatchMessagesEvent>(_onWatchMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<CreateConversationEvent>(_onCreateConversation);
    on<MarkAsReadEvent>(_onMarkAsRead);
    on<DeleteConversationEvent>(_onDeleteConversation);
  }

  Future<void> _onLoadConversations(
    LoadConversationsEvent event,
    Emitter<MessageState> emit,
  ) async {
    emit(MessageLoadingState());
    try {
      final conversations = await messageRepository.getConversations(
        event.userId,
      );
      emit(ConversationsLoadedState(conversations));
    } catch (e) {
      emit(MessageErrorState(e.toString()));
    }
  }

  Future<void> _onWatchConversations(
    WatchConversationsEvent event,
    Emitter<MessageState> emit,
  ) async {
    await _conversationsSubscription?.cancel();
    _conversationsSubscription = messageRepository
        .watchConversations(event.userId)
        .listen((conversations) {
          add(LoadConversationsEvent(event.userId));
        });
  }

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<MessageState> emit,
  ) async {
    emit(MessageLoadingState());
    try {
      final messages = await messageRepository.getMessages(
        event.conversationId,
      );
      emit(MessagesLoadedState(messages, event.conversationId));
    } catch (e) {
      emit(MessageErrorState(e.toString()));
    }
  }

  Future<void> _onWatchMessages(
    WatchMessagesEvent event,
    Emitter<MessageState> emit,
  ) async {
    await _messagesSubscription?.cancel();
    _messagesSubscription = messageRepository
        .watchMessages(event.conversationId)
        .listen((messages) {
          emit(MessagesLoadedState(messages, event.conversationId));
        });
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await messageRepository.sendMessage(event.message);
      emit(MessageSentState());
      add(WatchMessagesEvent(event.message.conversationId));
    } catch (e) {
      emit(MessageErrorState(e.toString()));
    }
  }

  Future<void> _onCreateConversation(
    CreateConversationEvent event,
    Emitter<MessageState> emit,
  ) async {
    try {
      final conversationId = await messageRepository.createConversation(
        event.participants,
      );
      emit(ConversationCreatedState(conversationId));
    } catch (e) {
      emit(MessageErrorState(e.toString()));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await messageRepository.markAsRead(event.conversationId, event.userId);
    } catch (e) {
      emit(MessageErrorState(e.toString()));
    }
  }

  Future<void> _onDeleteConversation(
    DeleteConversationEvent event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await messageRepository.deleteConversation(event.conversationId);
    } catch (e) {
      emit(MessageErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    _conversationsSubscription?.cancel();
    return super.close();
  }
}
