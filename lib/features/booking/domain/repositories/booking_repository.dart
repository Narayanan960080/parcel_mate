import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';

abstract class BookingRepository {
  Future<void> createBooking(BookingEntity booking);
  Stream<List<BookingEntity>> getBookingsForSender(String senderId);
  Stream<List<BookingEntity>> getBookingsForTraveller(String travellerId);
  Stream<List<BookingEntity>> getBookingsForTrip(String tripId);
  Stream<BookingEntity?> getBookingById(String bookingId);
  Future<void> updateBookingStatus(String bookingId, String status);
  Future<bool> verifyDeliveryOtp(String bookingId, String otp);
  Future<bool> verifyPickupOtp(String bookingId, String otp);
}
