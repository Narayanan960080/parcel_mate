import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';

class TripModel extends TripEntity {
  const TripModel({
    required super.id,
    required super.travellerId,
    required super.travellerName,
    required super.travellerPhone,
    required super.travellerRating,
    required super.fromCity,
    required super.toCity,
    required super.travelDate,
    required super.departureTime,
    required super.departurePoint,
    required super.travelMode,
    required super.slotsAvailable,
    required super.slotsBooked,
    required super.pricePerParcel,
    required super.status,
    required super.createdAt,
  });

  factory TripModel.fromJson(Map<String, dynamic> json, String documentId) {
    return TripModel(
      id: documentId,
      travellerId: json['travellerId'] ?? '',
      travellerName: json['travellerName'] ?? '',
      travellerPhone: json['travellerPhone'] ?? '',
      travellerRating: (json['travellerRating'] as num?)?.toDouble() ?? 5.0,
      fromCity: json['fromCity'] ?? '',
      toCity: json['toCity'] ?? '',
      travelDate: json['travelDate'] is Timestamp
          ? (json['travelDate'] as Timestamp).toDate()
          : (json['travelDate'] is String
              ? DateTime.tryParse(json['travelDate'] as String) ?? DateTime.now()
              : DateTime.now()),
      departureTime: json['departureTime'] ?? '',
      departurePoint: json['departurePoint'] ?? '',
      travelMode: json['travelMode'] ?? 'bus',
      slotsAvailable: (json['slotsAvailable'] as num?)?.toInt() ?? 1,
      slotsBooked: (json['slotsBooked'] as num?)?.toInt() ?? 0,
      pricePerParcel: (json['pricePerParcel'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'active',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : (json['createdAt'] is String
              ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'travellerId': travellerId,
      'travellerName': travellerName,
      'travellerPhone': travellerPhone,
      'travellerRating': travellerRating,
      'fromCity': fromCity,
      'toCity': toCity,
      'travelDate': Timestamp.fromDate(travelDate),
      'departureTime': departureTime,
      'departurePoint': departurePoint,
      'travelMode': travelMode,
      'slotsAvailable': slotsAvailable,
      'slotsBooked': slotsBooked,
      'pricePerParcel': pricePerParcel,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toMockJson() {
    return {
      'travellerId': travellerId,
      'travellerName': travellerName,
      'travellerPhone': travellerPhone,
      'travellerRating': travellerRating,
      'fromCity': fromCity,
      'toCity': toCity,
      'travelDate': travelDate.toIso8601String(),
      'departureTime': departureTime,
      'departurePoint': departurePoint,
      'travelMode': travelMode,
      'slotsAvailable': slotsAvailable,
      'slotsBooked': slotsBooked,
      'pricePerParcel': pricePerParcel,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TripModel.fromEntity(TripEntity entity) {
    return TripModel(
      id: entity.id,
      travellerId: entity.travellerId,
      travellerName: entity.travellerName,
      travellerPhone: entity.travellerPhone,
      travellerRating: entity.travellerRating,
      fromCity: entity.fromCity,
      toCity: entity.toCity,
      travelDate: entity.travelDate,
      departureTime: entity.departureTime,
      departurePoint: entity.departurePoint,
      travelMode: entity.travelMode,
      slotsAvailable: entity.slotsAvailable,
      slotsBooked: entity.slotsBooked,
      pricePerParcel: entity.pricePerParcel,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}
