import 'package:parcel_mate/features/chat/domain/entities/message_entity.dart';

abstract class ChatRepository {
  Future<void> sendMessage(String bookingId, MessageEntity message);
  Stream<List<MessageEntity>> getMessages(String bookingId);
}
