import 'dart:io' show Platform;
import 'package:firebase_core/firebase_core.dart';

class AppConfig {
  /// Check if Firebase is available.
  static bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
