import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/core/config/app_config.dart';

class NotificationService {
  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final MockDatabase _mockDb = MockDatabase();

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

  Stream<List<Map<String, dynamic>>> getNotifications(String userId) {
    return _mockDb.mockWatchNotifications(userId);
  }

  Future<void> markAllAsRead(String userId) async {
    await _mockDb.mockMarkAllNotificationsRead(userId);
  }
}
