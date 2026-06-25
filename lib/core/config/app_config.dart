import 'dart:io' show Platform;
import 'package:firebase_core/firebase_core.dart';

class AppConfig {
  /// Set to true to force high-fidelity In-Memory Mock Database mode.
  static const bool forceMockMode = false;

  /// Check if Firebase is available.
  static bool get isFirebaseAvailable {
    if (forceMockMode) return false;
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
