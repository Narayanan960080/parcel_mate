import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';

abstract class TripState {
  const TripState();
}

class TripInitial extends TripState {}

class TripLoading extends TripState {}

class TripsLoaded extends TripState {
  final List<TripEntity> trips;
  const TripsLoaded(this.trips);
}

class TripPostSuccess extends TripState {
  final TripEntity trip;
  const TripPostSuccess(this.trip);
}

class TripDetailLoaded extends TripState {
  final TripEntity? trip;
  const TripDetailLoaded(this.trip);
}

class TripError extends TripState {
  final String message;
  const TripError(this.message);
}

class TripCubit extends Cubit<TripState> {
  final TripRepository _tripRepository;
  StreamSubscription<List<TripEntity>>? _tripsSubscription;
  StreamSubscription<TripEntity?>? _singleTripSubscription;

  TripCubit(this._tripRepository) : super(TripInitial());

  void watchTrips({String? fromCity, String? toCity, DateTime? date}) {
    emit(TripLoading());
    _tripsSubscription?.cancel();
    _tripsSubscription = _tripRepository
        .getTrips(fromCity: fromCity, toCity: toCity, date: date)
        .listen((tripsList) {
      emit(TripsLoaded(tripsList));
    }, onError: (e) {
      emit(TripError(e.toString()));
    });
  }

  void watchTravellerTrips(String travellerId) {
    emit(TripLoading());
    _tripsSubscription?.cancel();
    _tripsSubscription = _tripRepository
        .getTravellerTrips(travellerId)
        .listen((tripsList) {
      emit(TripsLoaded(tripsList));
    }, onError: (e) {
      emit(TripError(e.toString()));
    });
  }

  void watchTripById(String id) {
    emit(TripLoading());
    _singleTripSubscription?.cancel();
    _singleTripSubscription = _tripRepository.getTripById(id).listen((trip) {
      emit(TripDetailLoaded(trip));
    }, onError: (e) {
      emit(TripError(e.toString()));
    });
  }

  Future<void> postTrip({
    required String travellerId,
    required String travellerName,
    required String travellerPhone,
    required double travellerRating,
    required String fromCity,
    required String toCity,
    required DateTime travelDate,
    required String departureTime,
    required String departurePoint,
    required String travelMode,
    required int slotsAvailable,
    required double pricePerParcel,
  }) async {
    emit(TripLoading());
    try {
      final trip = TripEntity(
        id: 'trip_${const Uuid().v4()}',
        travellerId: travellerId,
        travellerName: travellerName,
        travellerPhone: travellerPhone,
        travellerRating: travellerRating,
        fromCity: fromCity,
        toCity: toCity,
        travelDate: travelDate,
        departureTime: departureTime,
        departurePoint: departurePoint,
        travelMode: travelMode,
        slotsAvailable: slotsAvailable,
        slotsBooked: 0,
        pricePerParcel: pricePerParcel,
        status: 'active',
        createdAt: DateTime.now(),
      );
      await _tripRepository.postTrip(trip);
      emit(TripPostSuccess(trip));
    } catch (e) {
      emit(TripError(e.toString()));
    }
  }

  Future<void> updateTripStatus(String id, String status) async {
    try {
      await _tripRepository.updateTripStatus(id, status);
    } catch (e) {
      emit(TripError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _tripsSubscription?.cancel();
    _singleTripSubscription?.cancel();
    return super.close();
  }
}
