import 'package:parcel_mate/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> getCurrentUser();
  Future<void> sendOtp(String phone);
  Future<UserEntity> verifyOtp(String phone, String otp);
  Future<UserEntity> saveProfile(UserEntity user);
  Future<void> signOut();
  Stream<UserEntity?> get onAuthStateChanged;
  Future<void> saveFcmTokenAndUtmSource(String userId);
}
