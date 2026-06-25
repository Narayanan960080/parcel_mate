import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/core/errors/failures.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/features/booking/data/models/booking_model.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';
import 'package:parcel_mate/core/config/app_config.dart';
import 'package:parcel_mate/core/services/notification_service.dart';

class BookingRepositoryImpl implements BookingRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  final MockDatabase _mockDb = MockDatabase();

  bool get _isFirebaseAvailable => AppConfig.isFirebaseAvailable;

  @override
  Future<void> createBooking(BookingEntity booking) async {
    final model = BookingModel.fromEntity(booking);
    if (!_isFirebaseAvailable) {
      await _mockDb.mockCreateBooking(model);
      return;
    }
    
    try {
      final tripRef = _firestore.collection('trips').doc(booking.tripId);
      final bookingRef = _firestore.collection('bookings').doc(booking.id);

      await _firestore.runTransaction((transaction) async {
        final tripDoc = await transaction.get(tripRef);
        if (!tripDoc.exists) {
          throw const FirestoreFailure("Trip does not exist.");
        }
        
        final slotsAvailable = (tripDoc.get('slotsAvailable') as num).toInt();
        final slotsBooked = (tripDoc.get('slotsBooked') as num).toInt();
        
        if (slotsAvailable <= 0) {
          throw const FirestoreFailure("No slots available for booking.");
        }
        
        transaction.set(bookingRef, model.toJson());
        
        transaction.update(tripRef, {
          'slotsAvailable': slotsAvailable - 1,
          'slotsBooked': slotsBooked + 1,
        });
      });

      // Send new booking notification to traveller
      await NotificationService().sendNotification(
        userId: booking.travellerId,
        title: 'New Parcel Booking! 📦',
        body: 'A sender booked a slot for: ${booking.parcelDescription}',
      );
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Stream<List<BookingEntity>> getBookingsForSender(String senderId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchBookingsForSender(senderId);
    }
    return _firestore
        .collection('bookings')
        .where('senderId', isEqualTo: senderId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  @override
  Stream<List<BookingEntity>> getBookingsForTraveller(String travellerId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchBookingsForTraveller(travellerId);
    }
    return _firestore
        .collection('bookings')
        .where('travellerId', isEqualTo: travellerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  @override
  Stream<List<BookingEntity>> getBookingsForTrip(String tripId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchBookingsForTrip(tripId);
    }
    return _firestore
        .collection('bookings')
        .where('tripId', isEqualTo: tripId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  @override
  Stream<BookingEntity?> getBookingById(String bookingId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchBookingById(bookingId);
    }
    return _firestore
        .collection('bookings')
        .doc(bookingId)
        .snapshots()
        .map((doc) => doc.exists && doc.data() != null
            ? BookingModel.fromJson(doc.data()!, doc.id)
            : null);
  }

  @override
  Future<void> updateBookingStatus(String bookingId, String status) async {
    if (!_isFirebaseAvailable) {
      await _mockDb.mockUpdateBookingStatus(bookingId, status);
      return;
    }
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': status,
        if (status == 'delivered') 'deliveredAt': FieldValue.serverTimestamp(),
      });

      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (doc.exists && doc.data() != null) {
        final booking = BookingModel.fromJson(doc.data()!, doc.id);
        
        String title = 'Booking Status Updated';
        String body = 'Your parcel status has changed to ${status.replaceAll('_', ' ')}';
        String? targetUserId;
        
        if (status == 'picked_up') {
          title = 'Parcel Picked Up! 🤝';
          body = 'Traveller has collected your parcel: ${booking.parcelDescription}';
          targetUserId = booking.senderId;
        } else if (status == 'in_transit') {
          title = 'Parcel In Transit! 🚌';
          body = 'Your parcel "${booking.parcelDescription}" is now in transit.';
          targetUserId = booking.senderId;
        } else if (status == 'payment_requested') {
          title = 'Payment Release Requested 💰';
          body = 'Traveller requested release of payment for: ${booking.parcelDescription}';
          targetUserId = booking.senderId;
        } else if (status == 'delivered') {
          title = 'Parcel Delivered! 📦';
          body = 'Your parcel "${booking.parcelDescription}" has been delivered.';
          targetUserId = booking.senderId;
          
          await NotificationService().sendNotification(
            userId: booking.travellerId,
            title: 'Parcel Delivered! 🎉',
            body: 'You successfully delivered "${booking.parcelDescription}". Payment released!',
          );
        }
        
        if (targetUserId != null) {
          await NotificationService().sendNotification(
            userId: targetUserId,
            title: title,
            body: body,
          );
        }
      }
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Future<bool> verifyDeliveryOtp(String bookingId, String otp) async {
    if (!_isFirebaseAvailable) {
      return await _mockDb.mockVerifyDeliveryOtp(bookingId, otp);
    }
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!doc.exists) return false;
      
      final storedOtp = doc.get('otp') as String;
      if (otp.trim() != storedOtp.trim()) {
        return false;
      }
      
      final travellerId = doc.get('travellerId') as String;
      final senderId = doc.get('senderId') as String;
      final desc = doc.get('parcelDescription') as String? ?? 'parcel';
      
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'delivered',
        'deliveredAt': FieldValue.serverTimestamp(),
      });
      
      await _firestore.collection('users').doc(travellerId).update({
        'totalDeliveries': FieldValue.increment(1),
      });

      // Send delivery confirmation notifications
      await NotificationService().sendNotification(
        userId: senderId,
        title: 'Parcel Delivered! 🎉',
        body: 'Your parcel "$desc" has been successfully delivered and payment is released.',
      );
      
      await NotificationService().sendNotification(
        userId: travellerId,
        title: 'Parcel Delivered successfully! 📦',
        body: 'You successfully delivered "$desc". Payment released!',
      );
      
      return true;
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Future<bool> verifyPickupOtp(String bookingId, String otp) async {
    if (!_isFirebaseAvailable) {
      return await _mockDb.mockVerifyPickupOtp(bookingId, otp);
    }
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!doc.exists) return false;
      
      final storedPickupOtp = doc.get('pickupOtp') as String;
      if (otp.trim() != storedPickupOtp.trim()) {
        return false;
      }
      
      final senderId = doc.get('senderId') as String;
      final desc = doc.get('parcelDescription') as String? ?? 'parcel';

      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'picked_up',
      });

      // Send pickup confirmation notification
      await NotificationService().sendNotification(
        userId: senderId,
        title: 'Parcel Picked Up! 🤝',
        body: 'Traveller has collected your parcel "$desc" after verified OTP code.',
      );
      
      return true;
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }
}
