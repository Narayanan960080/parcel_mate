import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';

abstract class BookingState {
  const BookingState();
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingsLoaded extends BookingState {
  final List<BookingEntity> bookings;
  const BookingsLoaded(this.bookings);
}

class BookingDetailLoaded extends BookingState {
  final BookingEntity? booking;
  const BookingDetailLoaded(this.booking);
}

class BookingSuccess extends BookingState {
  final String bookingId;
  const BookingSuccess(this.bookingId);
}

class BookingOtpVerified extends BookingState {}

class BookingPickupOtpVerified extends BookingState {}

class BookingError extends BookingState {
  final String message;
  const BookingError(this.message);
}

class BookingCubit extends Cubit<BookingState> {
  final BookingRepository _bookingRepository;
  StreamSubscription<List<BookingEntity>>? _bookingsSubscription;
  StreamSubscription<BookingEntity?>? _singleBookingSubscription;

  BookingCubit(this._bookingRepository) : super(BookingInitial());

  void watchBookingsForSender(String senderId) {
    emit(BookingLoading());
    _bookingsSubscription?.cancel();
    _bookingsSubscription = _bookingRepository
        .getBookingsForSender(senderId)
        .listen((bookingsList) {
      emit(BookingsLoaded(bookingsList));
    }, onError: (e) {
      emit(BookingError(e.toString()));
    });
  }

  void watchBookingsForTraveller(String travellerId) {
    emit(BookingLoading());
    _bookingsSubscription?.cancel();
    _bookingsSubscription = _bookingRepository
        .getBookingsForTraveller(travellerId)
        .listen((bookingsList) {
      emit(BookingsLoaded(bookingsList));
    }, onError: (e) {
      emit(BookingError(e.toString()));
    });
  }

  void watchBookingsForTrip(String tripId) {
    emit(BookingLoading());
    _bookingsSubscription?.cancel();
    _bookingsSubscription = _bookingRepository
        .getBookingsForTrip(tripId)
        .listen((bookingsList) {
      emit(BookingsLoaded(bookingsList));
    }, onError: (e) {
      emit(BookingError(e.toString()));
    });
  }

  void watchBookingById(String bookingId) {
    emit(BookingLoading());
    _singleBookingSubscription?.cancel();
    _singleBookingSubscription = _bookingRepository
        .getBookingById(bookingId)
        .listen((booking) {
      emit(BookingDetailLoaded(booking));
    }, onError: (e) {
      emit(BookingError(e.toString()));
    });
  }

  Future<void> createBooking({
    required String senderId,
    required String tripId,
    required String travellerId,
    required String parcelDescription,
    required String parcelWeight,
    required String parcelSize,
    required String pickupPoint,
    required String receiverName,
    required String receiverPhone,
    required String deliveryAddress,
    required double price,
    required double platformFee,
    required double totalAmount,
    required String parcelPhoto,
  }) async {
    emit(BookingLoading());
    try {
      final random = math.Random();
      final otpCode = (random.nextInt(900000) + 100000).toString();
      final pickupOtpCode = (random.nextInt(900000) + 100000).toString();

      final booking = BookingEntity(
        id: 'book_${const Uuid().v4()}',
        senderId: senderId,
        tripId: tripId,
        travellerId: travellerId,
        parcelDescription: parcelDescription,
        parcelWeight: parcelWeight,
        parcelSize: parcelSize,
        pickupPoint: pickupPoint,
        receiverName: receiverName,
        receiverPhone: receiverPhone,
        deliveryAddress: deliveryAddress,
        price: price,
        platformFee: platformFee,
        totalAmount: totalAmount,
        status: 'pending',
        otp: otpCode,
        pickupOtp: pickupOtpCode,
        parcelPhoto: parcelPhoto,
        createdAt: DateTime.now(),
      );
      await _bookingRepository.createBooking(booking);
      emit(BookingSuccess(booking.id));
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _bookingRepository.updateBookingStatus(bookingId, status);
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }

  Future<bool> verifyDeliveryOtp(String bookingId, String otp) async {
    try {
      final success = await _bookingRepository.verifyDeliveryOtp(bookingId, otp);
      if (success) {
        emit(BookingOtpVerified());
        return true;
      } else {
        emit(const BookingError("Incorrect Delivery OTP. Delivery not confirmed."));
        return false;
      }
    } catch (e) {
      emit(BookingError(e.toString()));
      return false;
    }
  }

  Future<bool> verifyPickupOtp(String bookingId, String otp) async {
    try {
      final success = await _bookingRepository.verifyPickupOtp(bookingId, otp);
      if (success) {
        emit(BookingPickupOtpVerified());
        return true;
      } else {
        emit(const BookingError("Incorrect Pickup OTP. Pickup not confirmed."));
        return false;
      }
    } catch (e) {
      emit(BookingError(e.toString()));
      return false;
    }
  }

  @override
  Future<void> close() {
    _bookingsSubscription?.cancel();
    _singleBookingSubscription?.cancel();
    return super.close();
  }
}
