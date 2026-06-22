import 'package:firebase_core/firebase_core.dart';

class AppConfig {
  static bool forceMockMode = false;

  /// Check if Firebase is configured/initialized.
  static bool get isFirebaseConfigured {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Check if Firebase is available.
  static bool get isFirebaseAvailable => isFirebaseConfigured && !forceMockMode;
}
