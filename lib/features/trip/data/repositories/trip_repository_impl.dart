import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/core/errors/failures.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/features/trip/data/models/trip_model.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';
import 'package:firebase_core/firebase_core.dart';

class TripRepositoryImpl implements TripRepository {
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
  Future<void> postTrip(TripEntity trip) async {
    final model = TripModel.fromEntity(trip);
    if (!_isFirebaseAvailable) {
      await _mockDb.mockPostTrip(model);
      return;
    }
    try {
      await _firestore.collection('trips').doc(trip.id).set(model.toJson());
      // Increment traveller totalTrips in Firestore
      await _firestore.collection('users').doc(trip.travellerId).update({
        'totalTrips': FieldValue.increment(1),
      });
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Stream<List<TripEntity>> getTrips({String? fromCity, String? toCity, DateTime? date}) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchTrips(fromCity: fromCity, toCity: toCity, date: date);
    }

    Query<Map<String, dynamic>> query = _firestore
        .collection('trips')
        .where('status', isEqualTo: 'active')
        .where('slotsAvailable', isGreaterThan: 0);
    
    return query.snapshots().map((snapshot) {
      List<TripEntity> trips = snapshot.docs
          .map((doc) => TripModel.fromJson(doc.data(), doc.id))
          .toList();

      if (fromCity != null && fromCity.isNotEmpty) {
        trips = trips.where((t) => t.fromCity.toLowerCase().contains(fromCity.toLowerCase())).toList();
      }
      if (toCity != null && toCity.isNotEmpty) {
        trips = trips.where((t) => t.toCity.toLowerCase().contains(toCity.toLowerCase())).toList();
      }
      if (date != null) {
        trips = trips.where((t) => 
            t.travelDate.year == date.year &&
            t.travelDate.month == date.month &&
            t.travelDate.day == date.day
        ).toList();
      }
      return trips;
    });
  }

  @override
  Stream<List<TripEntity>> getTravellerTrips(String travellerId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchTravellerTrips(travellerId);
    }
    return _firestore
        .collection('trips')
        .where('travellerId', isEqualTo: travellerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TripModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> updateTripStatus(String tripId, String status) async {
    if (!_isFirebaseAvailable) {
      await _mockDb.mockUpdateTripStatus(tripId, status);
      return;
    }
    try {
      await _firestore.collection('trips').doc(tripId).update({'status': status});
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Stream<TripEntity?> getTripById(String tripId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchTripById(tripId);
    }
    return _firestore
        .collection('trips')
        .doc(tripId)
        .snapshots()
        .map((doc) => doc.exists && doc.data() != null
            ? TripModel.fromJson(doc.data()!, doc.id)
            : null);
  }
}
