import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/core/config/app_config.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final MockDatabase _mockDb = MockDatabase();
  final Set<String> _shownNotificationIds = {};
  StreamSubscription? _notificationsSubscription;

  bool get _isFirebaseAvailable => AppConfig.isFirebaseAvailable;

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _localNotifications.initialize(settings: initSettings);

    if (!_isFirebaseAvailable) {
      return;
    }

    try {
      _fcm = FirebaseMessaging.instance;
      await _fcm?.requestPermission();
      
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          showLocalNotification(
            message.notification!.title ?? 'Parcel Mate Notification',
            message.notification!.body ?? '',
          );
        }
      });
    } catch (_) {}
  }

  Future<void> showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'parcel_mate_channel',
      'Parcel Mate Notifications',
      channelDescription: 'Updates for parcel delivery status and chats',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('ic_launcher'),
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    
    try {
      await _localNotifications.show(
        id: DateTime.now().hashCode,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  Future<String?> _getCurrentUserId() async {
    if (_isFirebaseAvailable) {
      try {
        final fbUser = FirebaseAuth.instance.currentUser;
        if (fbUser != null) return fbUser.uid;
      } catch (_) {}
    }
    return _mockDb.currentUser?.id;
  }

  void startListeningNotifications(String userId) {
    _notificationsSubscription?.cancel();
    
    if (!_isFirebaseAvailable) {
      _notificationsSubscription = _mockDb.mockWatchNotifications(userId).listen((notifs) {
        for (var notif in notifs) {
          final id = notif['id'] as String;
          if (notif['isRead'] == false && !_shownNotificationIds.contains(id)) {
            _shownNotificationIds.add(id);
            showLocalNotification(notif['title'] ?? '', notif['body'] ?? '');
          }
        }
      });
      return;
    }

    final startTime = DateTime.now().toIso8601String();
    _notificationsSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .where('timestamp', isGreaterThanOrEqualTo: startTime)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data != null) {
            final id = change.doc.id;
            final clientNotifId = data['clientNotifId'] as String?;
            if (!_shownNotificationIds.contains(id) && 
                (clientNotifId == null || !_shownNotificationIds.contains(clientNotifId))) {
              if (clientNotifId != null) {
                _shownNotificationIds.add(clientNotifId);
              }
              _shownNotificationIds.add(id);
              showLocalNotification(data['title'] ?? '', data['body'] ?? '');
            }
          }
        }
      }
    });
  }

  void stopListeningNotifications() {
    _notificationsSubscription?.cancel();
    _notificationsSubscription = null;
  }

  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
  }) async {
    final clientNotifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    
    // Fallback: If the recipient is the current logged-in user, show it locally immediately.
    // This allows testing and offline status updates to show notification overlays.
    final currentUid = await _getCurrentUserId();
    if (currentUid == userId) {
      _shownNotificationIds.add(clientNotifId);
      showLocalNotification(title, body);
    }

    if (!_isFirebaseAvailable) {
      await _mockDb.mockAddNotification(userId, title, body);
      return;
    }
    
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .add({
        'title': title,
        'body': body,
        'timestamp': DateTime.now().toIso8601String(),
        'isRead': false,
        'clientNotifId': clientNotifId,
      });
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  Stream<List<Map<String, dynamic>>> getNotifications(String userId) {
    if (!_isFirebaseAvailable) {
      return _mockDb.mockWatchNotifications(userId);
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {
              ...doc.data(),
              'id': doc.id,
            }).toList());
  }

  Future<void> markAllAsRead(String userId) async {
    if (!_isFirebaseAvailable) {
      await _mockDb.mockMarkAllNotificationsRead(userId);
      return;
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();
          
      final batch = FirebaseFirestore.instance.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (_) {}
  }
}
