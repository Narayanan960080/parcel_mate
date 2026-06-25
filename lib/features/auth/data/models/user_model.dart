import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.city,
    required super.role,
    required super.rating,
    required super.totalTrips,
    required super.totalDeliveries,
    required super.createdAt,
    required super.isVerified,
    super.email = '',
    super.pincode = '',
    super.panNumber = '',
    super.fcmToken = '',
    super.utmSource = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String documentId) {
    return UserModel(
      id: documentId,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      role: json['role'] ?? 'sender',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      totalTrips: json['totalTrips'] as int? ?? 0,
      totalDeliveries: json['totalDeliveries'] as int? ?? 0,
      createdAt: json['createdAt'] is Timestamp 
          ? (json['createdAt'] as Timestamp).toDate()
          : (json['createdAt'] is String 
              ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
              : DateTime.now()),
      isVerified: json['isVerified'] ?? false,
      email: json['email'] ?? '',
      pincode: json['pincode'] ?? '',
      panNumber: json['panNumber'] ?? '',
      fcmToken: json['fcmToken'] ?? '',
      utmSource: json['utmSource'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'city': city,
      'role': role,
      'rating': rating,
      'totalTrips': totalTrips,
      'totalDeliveries': totalDeliveries,
      'createdAt': FieldValue.serverTimestamp(),
      'isVerified': isVerified,
      'email': email,
      'pincode': pincode,
      'panNumber': panNumber,
      'fcmToken': fcmToken,
      'utmSource': utmSource,
    };
  }

  // To save local timestamp when mock mode is used
  Map<String, dynamic> toMockJson() {
    return {
      'name': name,
      'phone': phone,
      'city': city,
      'role': role,
      'rating': rating,
      'totalTrips': totalTrips,
      'totalDeliveries': totalDeliveries,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
      'email': email,
      'pincode': pincode,
      'panNumber': panNumber,
      'fcmToken': fcmToken,
      'utmSource': utmSource,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      city: entity.city,
      role: entity.role,
      rating: entity.rating,
      totalTrips: entity.totalTrips,
      totalDeliveries: entity.totalDeliveries,
      createdAt: entity.createdAt,
      isVerified: entity.isVerified,
      email: entity.email,
      pincode: entity.pincode,
      panNumber: entity.panNumber,
      fcmToken: entity.fcmToken,
      utmSource: entity.utmSource,
    );
  }
}
