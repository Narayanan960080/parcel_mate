class UserEntity {
  final String id;
  final String name;
  final String phone;
  final String city;
  final String role; // 'sender' | 'traveller' | 'both'
  final double rating;
  final int totalTrips;
  final int totalDeliveries;
  final DateTime createdAt;
  final bool isVerified;

  const UserEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.role,
    required this.rating,
    required this.totalTrips,
    required this.totalDeliveries,
    required this.createdAt,
    required this.isVerified,
  });

  UserEntity copyWith({
    String? id,
    String? name,
    String? phone,
    String? city,
    String? role,
    double? rating,
    int? totalTrips,
    int? totalDeliveries,
    DateTime? createdAt,
    bool? isVerified,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      role: role ?? this.role,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
