import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/features/auth/domain/entities/user_entity.dart';
import 'package:parcel_mate/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:parcel_mate/core/config/app_config.dart';
import 'package:parcel_mate/core/services/notification_service.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthOtpSent extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  final String activeRole; // 'sender' | 'traveller'

  const AuthAuthenticated(this.user, this.activeRole);
}

class AuthProfileSetupRequired extends AuthState {
  final String userId;
  final String phone;

  const AuthProfileSetupRequired(this.userId, this.phone);
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<UserEntity?>? _authSubscription;

  AuthCubit(this._authRepository) : super(AuthInitial()) {
    _monitorAuthState();
  }

  void _monitorAuthState() {
    _authSubscription?.cancel();
    _authSubscription = _authRepository.onAuthStateChanged.listen((user) {
      if (user == null) {
        NotificationService().stopListeningNotifications();
        emit(AuthUnauthenticated());
      } else if (user.name.isEmpty) {
        emit(AuthProfileSetupRequired(user.id, user.phone));
      } else {
        // Enforce activeRole based on user setup
        String activeRole = 'sender';
        if (user.role == 'traveller') {
          activeRole = 'traveller';
        }
        emit(AuthAuthenticated(user, activeRole));

        // Save FCM token and UTM source in background
        _authRepository.saveFcmTokenAndUtmSource(user.id);

        // Start listening to notifications
        NotificationService().startListeningNotifications(user.id);

        // Update FCM notification topics (segments)
        _updateNotificationTopics(user, activeRole);
      }
    }, onError: (e) {
      emit(AuthError(e.toString()));
    });
  }

  void _updateNotificationTopics(UserEntity user, String activeRole) {
    if (AppConfig.isFirebaseAvailable) {
      try {
        final fcm = FirebaseMessaging.instance;
        fcm.subscribeToTopic('all_users');
        if (activeRole == 'sender') {
          fcm.subscribeToTopic('role_sender');
          fcm.unsubscribeFromTopic('role_traveller');
        } else if (activeRole == 'traveller') {
          fcm.subscribeToTopic('role_traveller');
          fcm.unsubscribeFromTopic('role_sender');
        }
      } catch (_) {}
    }
  }

  Future<void> sendOtp(String phone) async {
    emit(AuthLoading());
    try {
      await _authRepository.sendOtp(phone);
      emit(AuthOtpSent());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.verifyOtp(phone, otp);
      if (user.name.isEmpty) {
        emit(AuthProfileSetupRequired(user.id, user.phone));
      } else {
        String activeRole = user.role == 'traveller' ? 'traveller' : 'sender';
        emit(AuthAuthenticated(user, activeRole));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
      // If verification fails, emit Unauthenticated so they can re-try
      emit(AuthUnauthenticated());
    }
  }

  Future<void> saveProfile({
    required String userId,
    required String name,
    required String phone,
    required String city,
    required String role,
    String email = '',
    String pincode = '',
    String panNumber = '',
  }) async {
    double rating = 5.0;
    int totalTrips = 0;
    int totalDeliveries = 0;
    DateTime createdAt = DateTime.now();
    bool isVerified = true;

    final currentState = state;
    if (currentState is AuthAuthenticated) {
      rating = currentState.user.rating;
      totalTrips = currentState.user.totalTrips;
      totalDeliveries = currentState.user.totalDeliveries;
      createdAt = currentState.user.createdAt;
      isVerified = currentState.user.isVerified;
    }

    emit(AuthLoading());
    try {
      final user = UserEntity(
        id: userId,
        name: name,
        phone: phone,
        city: city,
        role: role,
        rating: rating,
        totalTrips: totalTrips,
        totalDeliveries: totalDeliveries,
        createdAt: createdAt,
        isVerified: isVerified,
        email: email,
        pincode: pincode,
        panNumber: panNumber,
      );
      final savedUser = await _authRepository.saveProfile(user);
      String activeRole = savedUser.role == 'traveller' ? 'traveller' : 'sender';
      emit(AuthAuthenticated(savedUser, activeRole));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void switchActiveRole() {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      final newRole = currentState.activeRole == 'sender' ? 'traveller' : 'sender';
      emit(AuthAuthenticated(currentState.user, newRole));
      _updateNotificationTopics(currentState.user, newRole);
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());
    try {
      final currentState = state;
      if (currentState is AuthAuthenticated) {
        if (AppConfig.isFirebaseAvailable) {
          try {
            final fcm = FirebaseMessaging.instance;
            await fcm.unsubscribeFromTopic('all_users');
            await fcm.unsubscribeFromTopic('role_sender');
            await fcm.unsubscribeFromTopic('role_traveller');
          } catch (_) {}
        }
      }
      NotificationService().stopListeningNotifications();
      await _authRepository.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
