class BookingEntity {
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
  final String otp; 
  final String pickupOtp;
  final String parcelPhoto;
  final DateTime createdAt;
  final DateTime? deliveredAt;

  const BookingEntity({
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
    required this.pickupOtp,
    required this.parcelPhoto,
    required this.createdAt,
    this.deliveredAt,
  });

  BookingEntity copyWith({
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
    String? pickupOtp,
    String? parcelPhoto,
    DateTime? createdAt,
    DateTime? deliveredAt,
  }) {
    return BookingEntity(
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
      pickupOtp: pickupOtp ?? this.pickupOtp,
      parcelPhoto: parcelPhoto ?? this.parcelPhoto,
      createdAt: createdAt ?? this.createdAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }
}
