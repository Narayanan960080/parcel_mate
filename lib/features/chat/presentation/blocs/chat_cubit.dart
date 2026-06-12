import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:parcel_mate/features/chat/domain/entities/message_entity.dart';
import 'package:parcel_mate/features/chat/domain/repositories/chat_repository.dart';

abstract class ChatState {
  const ChatState();
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class MessagesLoaded extends ChatState {
  final List<MessageEntity> messages;
  const MessagesLoaded(this.messages);
}

class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);
}

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _chatRepository;
  StreamSubscription<List<MessageEntity>>? _chatSubscription;

  ChatCubit(this._chatRepository) : super(ChatInitial());

  void watchMessages(String bookingId) {
    emit(ChatLoading());
    _chatSubscription?.cancel();
    _chatSubscription = _chatRepository.getMessages(bookingId).listen((messagesList) {
      emit(MessagesLoaded(messagesList));
    }, onError: (e) {
      emit(ChatError(e.toString()));
    });
  }

  Future<void> sendMessage(String bookingId, String senderId, String text) async {
    try {
      final message = MessageEntity(
        id: 'msg_${const Uuid().v4()}',
        senderId: senderId,
        text: text,
        timestamp: DateTime.now(),
        isRead: false,
      );
      await _chatRepository.sendMessage(bookingId, message);
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _chatSubscription?.cancel();
    return super.close();
  }
}
