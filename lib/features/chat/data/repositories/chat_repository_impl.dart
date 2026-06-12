import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/core/errors/failures.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/features/chat/data/models/message_model.dart';
import 'package:parcel_mate/features/chat/domain/entities/message_entity.dart';
import 'package:parcel_mate/features/chat/domain/repositories/chat_repository.dart';
import 'package:firebase_core/firebase_core.dart';

class ChatRepositoryImpl implements ChatRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  final MockDatabase _mockDb = MockDatabase();

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> sendMessage(String bookingId, MessageEntity message) async {
    final model = MessageModel.fromEntity(message);
    if (!_isFirebaseAvailable) {
      await _mockDb.mockSendMessage(bookingId, model);
      return;
    }
    try {
      await _firestore
          .collection('messages')
          .doc(bookingId)
          .collection('chats')
          .doc(message.id)
          .set(model.toJson());
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Stream<List<MessageEntity>> getMessages(String bookingId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchMessages(bookingId);
    }
    return _firestore
        .collection('messages')
        .doc(bookingId)
        .collection('chats')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromJson(doc.data(), doc.id))
            .toList());
  }
}
