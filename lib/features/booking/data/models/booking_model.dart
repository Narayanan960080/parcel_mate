import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';

class BookingModel extends BookingEntity {
  const BookingModel({
    required super.id,
    required super.senderId,
    required super.tripId,
    required super.travellerId,
    required super.parcelDescription,
    required super.parcelWeight,
    required super.parcelSize,
    required super.pickupPoint,
    required super.receiverName,
    required super.receiverPhone,
    required super.deliveryAddress,
    required super.price,
    required super.platformFee,
    required super.totalAmount,
    required super.status,
    required super.otp,
    required super.pickupOtp,
    required super.parcelPhoto,
    required super.createdAt,
    super.deliveredAt,
  });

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
      pickupOtp: json['pickupOtp'] ?? '654321',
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
      'pickupOtp': pickupOtp,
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
      'pickupOtp': pickupOtp,
      'parcelPhoto': parcelPhoto,
      'createdAt': createdAt.toIso8601String(),
      if (deliveredAt != null) 'deliveredAt': deliveredAt!.toIso8601String(),
    };
  }

  factory BookingModel.fromEntity(BookingEntity entity) {
    return BookingModel(
      id: entity.id,
      senderId: entity.senderId,
      tripId: entity.tripId,
      travellerId: entity.travellerId,
      parcelDescription: entity.parcelDescription,
      parcelWeight: entity.parcelWeight,
      parcelSize: entity.parcelSize,
      pickupPoint: entity.pickupPoint,
      receiverName: entity.receiverName,
      receiverPhone: entity.receiverPhone,
      deliveryAddress: entity.deliveryAddress,
      price: entity.price,
      platformFee: entity.platformFee,
      totalAmount: entity.totalAmount,
      status: entity.status,
      otp: entity.otp,
      pickupOtp: entity.pickupOtp,
      parcelPhoto: entity.parcelPhoto,
      createdAt: entity.createdAt,
      deliveredAt: entity.deliveredAt,
    );
  }
}
