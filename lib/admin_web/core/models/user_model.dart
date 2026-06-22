import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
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
  final String email;
  final String pincode;
  final String panNumber;

  const UserModel({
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
    this.email = '',
    this.pincode = '',
    this.panNumber = '',
  });

  UserModel copyWith({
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
    String? email,
    String? pincode,
    String? panNumber,
  }) {
    return UserModel(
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
      email: email ?? this.email,
      pincode: pincode ?? this.pincode,
      panNumber: panNumber ?? this.panNumber,
    );
  }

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
    };
  }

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
    };
  }
}
