import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';

abstract class TripRepository {
  Future<void> postTrip(TripEntity trip);
  Stream<List<TripEntity>> getTrips({String? fromCity, String? toCity, DateTime? date});
  Stream<List<TripEntity>> getTravellerTrips(String travellerId);
  Future<void> updateTripStatus(String tripId, String status);
  Stream<TripEntity?> getTripById(String tripId);
}
