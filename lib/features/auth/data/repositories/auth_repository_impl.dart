import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/core/errors/failures.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/features/auth/data/models/user_model.dart';
import 'package:parcel_mate/features/auth/domain/entities/user_entity.dart';
import 'package:parcel_mate/features/auth/domain/repositories/auth_repository.dart';
import 'package:parcel_mate/core/config/app_config.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositoryImpl implements AuthRepository {
  fb.FirebaseAuth get _firebaseAuth => fb.FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  final MockDatabase _mockDb = MockDatabase();
  String? _verificationId;

  bool get _isFirebaseAvailable => AppConfig.isFirebaseAvailable;

  @override
  Future<void> saveFcmTokenAndUtmSource(String userId) async {
    String? token;
    if (_isFirebaseAvailable) {
      try {
        token = await FirebaseMessaging.instance.getToken();
      } catch (_) {}
    } else {
      token = 'mock_fcm_token_${userId.substring(0, userId.length > 4 ? 4 : userId.length)}';
    }

    String? utmSource;
    try {
      final prefs = await SharedPreferences.getInstance();
      utmSource = prefs.getString('utm_source');
    } catch (_) {}

    if (!_isFirebaseAvailable) {
      await _mockDb.mockSaveFcmAndUtm(userId, token, utmSource);
      return;
    }

    try {
      final data = <String, dynamic>{};
      if (token != null) data['fcmToken'] = token;
      if (utmSource != null) data['utmSource'] = utmSource;

      if (data.isNotEmpty) {
        await _firestore.collection('users').doc(userId).set(data, SetOptions(merge: true));
      }
    } catch (_) {}
  }

  @override
  Stream<UserEntity?> get onAuthStateChanged {
    if (!_isFirebaseAvailable) {
      return _mockDb.authStateStream;
    }
    return _firebaseAuth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(fbUser.uid).get();
        if (doc.exists && doc.data() != null) {
          return UserModel.fromJson(doc.data()!, fbUser.uid);
        }
      } catch (_) {}
      
      // If profile not setup in Firestore yet, return skeleton user
      return UserEntity(
        id: fbUser.uid,
        name: '',
        phone: fbUser.phoneNumber ?? '',
        city: '',
        role: 'sender',
        rating: 5.0,
        totalTrips: 0,
        totalDeliveries: 0,
        createdAt: DateTime.now(),
        isVerified: false,
      );
    });
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (!_isFirebaseAvailable) {
      return _mockDb.currentUser;
    }
    final fbUser = _firebaseAuth.currentUser;
    if (fbUser == null) return null;
    try {
      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson(doc.data()!, fbUser.uid);
      }
    } catch (_) {}
    
    return UserEntity(
      id: fbUser.uid,
      name: '',
      phone: fbUser.phoneNumber ?? '',
      city: '',
      role: 'sender',
      rating: 5.0,
      totalTrips: 0,
      totalDeliveries: 0,
      createdAt: DateTime.now(),
      isVerified: false,
    );
  }

  @override
  Future<void> sendOtp(String phone) async {

    try {
      if (!_isFirebaseAvailable) {
        await Future.delayed(const Duration(milliseconds: 300));
        return;
      }

      final completer = Completer<void>();
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (fb.PhoneAuthCredential credential) async {
          // Automatic verification/instant validation sign-in
          await _firebaseAuth.signInWithCredential(credential);
        },
        verificationFailed: (fb.FirebaseAuthException e) {
          completer.completeError(AuthFailure(e.message ?? "Verification failed."));
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          completer.complete();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
      await completer.future;
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> verifyOtp(String phone, String otp) async {
    if (!_isFirebaseAvailable) {
      if (otp != '123456') {
        throw const AuthFailure("Invalid OTP entered. Please use '123456'.");
      }
      return await _mockDb.mockLogin(phone);
    }
    
    try {
      if (_verificationId == null) {
        throw const AuthFailure("OTP session expired. Please request a new OTP.");
      }
      
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final fbUser = userCredential.user;
      
      if (fbUser == null) {
        throw const AuthFailure("Authentication failed.");
      }
      
      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson(doc.data()!, fbUser.uid);
      }
      
      final newUser = UserModel(
        id: fbUser.uid,
        name: '',
        phone: phone.replaceAll('+91', '').trim(),
        city: '',
        role: 'sender',
        rating: 5.0,
        totalTrips: 0,
        totalDeliveries: 0,
        createdAt: DateTime.now(),
        isVerified: false,
      );
      return newUser;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? "Authentication failed.");
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> saveProfile(UserEntity user) async {
    final model = UserModel.fromEntity(user);
    if (!_isFirebaseAvailable) {
      return await _mockDb.mockSaveProfile(model);
    }
    try {
      await _firestore.collection('users').doc(user.id).set(model.toJson());
      return user.copyWith(isVerified: true);
    } catch (e) {
      throw FirestoreFailure(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    if (!_isFirebaseAvailable) {
      await _mockDb.mockSignOut();
      return;
    }
    await _firebaseAuth.signOut();
  }
}
