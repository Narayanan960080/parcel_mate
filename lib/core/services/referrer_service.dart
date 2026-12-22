import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_install_referrer/play_install_referrer.dart';

class ReferrerService {
  static Future<void> initializeReferrer() async {
    // Guard against web or non-Android platforms since play_install_referrer is Android-specific.
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final referrerDetails = await PlayInstallReferrer.installReferrer;
        final referrerStr = referrerDetails.installReferrer;
        if (referrerStr != null && referrerStr.isNotEmpty) {
          debugPrint('Play Install Referrer: $referrerStr');
          final prefs = await SharedPreferences.getInstance();
          //helo
          // Referrer is formatted as a query string: utm_source=source&utm_medium=medium...
          final uri = Uri.tryParse('?$referrerStr');
          if (uri != null) {
            final utmSource = uri.queryParameters['utm_source'];
            if (utmSource != null && utmSource.isNotEmpty) {
              await prefs.setString('utm_source', utmSource);
              debugPrint('Saved utm_source: $utmSource');
            }
          }
        }
      } catch (e) {
        debugPrint('Error gettihikdnckjqnvdng Google Play Referrer: $e');
      }
    }
  }

  static Future<String?> getUtmSource() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('utm_source');
    } catch (_) {
      return null;
    }
  }
}
