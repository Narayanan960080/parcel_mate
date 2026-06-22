import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String senderId;
  final String tripId;
  final String travellerId;
  final String parcelDescription;
  final String parcelWeight;
  final String parcelSize; // 'small' | 'medium' | 'large'
  final String pickupPoint;
  final String receiverName;
  final String receiverPhone;
  final String deliveryAddress;
  final double price;
  final double platformFee;
  final double totalAmount;
  final String status; // 'pending' | 'confirmed' | 'picked_up' | 'in_transit' | 'delivered' | 'cancelled'
  final String otp; // static '123456' for now
  final String parcelPhoto;
  final DateTime createdAt;
  final DateTime? deliveredAt;

  const BookingModel({
    required this.id,
    required this.senderId,
    required this.tripId,
    required this.travellerId,
    required this.parcelDescription,
    required this.parcelWeight,
    required this.parcelSize,
    required this.pickupPoint,
    required this.receiverName,
    required this.receiverPhone,
    required this.deliveryAddress,
    required this.price,
    required this.platformFee,
    required this.totalAmount,
    required this.status,
    required this.otp,
    required this.parcelPhoto,
    required this.createdAt,
    this.deliveredAt,
  });

  BookingModel copyWith({
    String? id,
    String? senderId,
    String? tripId,
    String? travellerId,
    String? parcelDescription,
    String? parcelWeight,
    String? parcelSize,
    String? pickupPoint,
    String? receiverName,
    String? receiverPhone,
    String? deliveryAddress,
    double? price,
    double? platformFee,
    double? totalAmount,
    String? status,
    String? otp,
    String? parcelPhoto,
    DateTime? createdAt,
    DateTime? deliveredAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      tripId: tripId ?? this.tripId,
      travellerId: travellerId ?? this.travellerId,
      parcelDescription: parcelDescription ?? this.parcelDescription,
      parcelWeight: parcelWeight ?? this.parcelWeight,
      parcelSize: parcelSize ?? this.parcelSize,
      pickupPoint: pickupPoint ?? this.pickupPoint,
      receiverName: receiverName ?? this.receiverName,
      receiverPhone: receiverPhone ?? this.receiverPhone,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      price: price ?? this.price,
      platformFee: platformFee ?? this.platformFee,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      otp: otp ?? this.otp,
      parcelPhoto: parcelPhoto ?? this.parcelPhoto,
      createdAt: createdAt ?? this.createdAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }

  factory BookingModel.fromJson(Map<String, dynamic> json, String documentId) {
    return BookingModel(
      id: documentId,
      senderId: json['senderId'] ?? '',
      tripId: json['tripId'] ?? '',
      travellerId: json['travellerId'] ?? '',
      parcelDescription: json['parcelDescription'] ?? '',
      parcelWeight: json['parcelWeight'] ?? '',
      parcelSize: json['parcelSize'] ?? 'small',
      pickupPoint: json['pickupPoint'] ?? '',
      receiverName: json['receiverName'] ?? '',
      receiverPhone: json['receiverPhone'] ?? '',
      deliveryAddress: json['deliveryAddress'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platformFee'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'pending',
      otp: json['otp'] ?? '123456',
      parcelPhoto: json['parcelPhoto'] ?? '',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : (json['createdAt'] is String
              ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
              : DateTime.now()),
      deliveredAt: json['deliveredAt'] is Timestamp
          ? (json['deliveredAt'] as Timestamp).toDate()
          : (json['deliveredAt'] is String
              ? DateTime.tryParse(json['deliveredAt'] as String)
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'tripId': tripId,
      'travellerId': travellerId,
      'parcelDescription': parcelDescription,
      'parcelWeight': parcelWeight,
      'parcelSize': parcelSize,
      'pickupPoint': pickupPoint,
      'receiverName': receiverName,
      'receiverPhone': receiverPhone,
      'deliveryAddress': deliveryAddress,
      'price': price,
      'platformFee': platformFee,
      'totalAmount': totalAmount,
      'status': status,
      'otp': otp,
      'parcelPhoto': parcelPhoto,
      'createdAt': FieldValue.serverTimestamp(),
      if (deliveredAt != null) 'deliveredAt': Timestamp.fromDate(deliveredAt!),
    };
  }

  Map<String, dynamic> toMockJson() {
    return {
      'senderId': senderId,
      'tripId': tripId,
      'travellerId': travellerId,
      'parcelDescription': parcelDescription,
      'parcelWeight': parcelWeight,
      'parcelSize': parcelSize,
      'pickupPoint': pickupPoint,
      'receiverName': receiverName,
      'receiverPhone': receiverPhone,
      'deliveryAddress': deliveryAddress,
      'price': price,
      'platformFee': platformFee,
      'totalAmount': totalAmount,
      'status': status,
      'otp': otp,
      'parcelPhoto': parcelPhoto,
      'createdAt': createdAt.toIso8601String(),
      if (deliveredAt != null) 'deliveredAt': deliveredAt!.toIso8601String(),
    };
  }
}
