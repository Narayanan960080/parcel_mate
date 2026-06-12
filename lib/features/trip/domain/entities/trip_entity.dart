class TripEntity {
  final String id;
  final String travellerId;
  final String travellerName;
  final String travellerPhone;
  final double travellerRating;
  final String fromCity;
  final String toCity;
  final DateTime travelDate;
  final String departureTime;
  final String departurePoint;
  final String travelMode; // 'bus' | 'train' | 'car'
  final int slotsAvailable;
  final int slotsBooked;
  final double pricePerParcel;
  final String status; // 'active' | 'in_transit' | 'completed' | 'cancelled'
  final DateTime createdAt;

  const TripEntity({
    required this.id,
    required this.travellerId,
    required this.travellerName,
    required this.travellerPhone,
    required this.travellerRating,
    required this.fromCity,
    required this.toCity,
    required this.travelDate,
    required this.departureTime,
    required this.departurePoint,
    required this.travelMode,
    required this.slotsAvailable,
    required this.slotsBooked,
    required this.pricePerParcel,
    required this.status,
    required this.createdAt,
  });

  TripEntity copyWith({
    String? id,
    String? travellerId,
    String? travellerName,
    String? travellerPhone,
    double? travellerRating,
    String? fromCity,
    String? toCity,
    DateTime? travelDate,
    String? departureTime,
    String? departurePoint,
    String? travelMode,
    int? slotsAvailable,
    int? slotsBooked,
    double? pricePerParcel,
    String? status,
    DateTime? createdAt,
  }) {
    return TripEntity(
      id: id ?? this.id,
      travellerId: travellerId ?? this.travellerId,
      travellerName: travellerName ?? this.travellerName,
      travellerPhone: travellerPhone ?? this.travellerPhone,
      travellerRating: travellerRating ?? this.travellerRating,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      travelDate: travelDate ?? this.travelDate,
      departureTime: departureTime ?? this.departureTime,
      departurePoint: departurePoint ?? this.departurePoint,
      travelMode: travelMode ?? this.travelMode,
      slotsAvailable: slotsAvailable ?? this.slotsAvailable,
      slotsBooked: slotsBooked ?? this.slotsBooked,
      pricePerParcel: pricePerParcel ?? this.pricePerParcel,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
