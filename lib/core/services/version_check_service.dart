import 'dart:developer';
import 'dart:math' as math;
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:parcel_mate/core/config/app_config.dart';

enum VersionStatus {
  upToDate,
  flexibleUpdate,
  forceUpdate,
  maintenance,
}

class VersionCheckService {
  final FirebaseRemoteConfig? _remoteConfig;

  VersionCheckService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? (AppConfig.isFirebaseAvailable ? FirebaseRemoteConfig.instance : null);

  // Configuration values (fallback mock values by default)
  String _minimumVersion = '';
  String _latestVersion = '';
  bool _forceUpdate = true;
  bool _maintenanceMode = false;

  String get minimumVersion => _minimumVersion;
  String get latestVersion => _latestVersion;
  bool get forceUpdate => _forceUpdate;
  bool get maintenanceMode => _maintenanceMode;

  /// Setup simulated mock variables for testing or development
  void setMockValues({
    required String minimumVersion,
    required String latestVersion,
    required bool forceUpdate,
    required bool maintenanceMode,
  }) {
    _minimumVersion = minimumVersion;
    _latestVersion = latestVersion;
    _forceUpdate = forceUpdate;
    _maintenanceMode = maintenanceMode;
  }

  Future<void> initialize() async {
    if (AppConfig.isFirebaseAvailable && _remoteConfig != null) {
      try {
        // Set default values for Firebase Remote Config
        // await _remoteConfig.setDefaults({
        //   'minimum_version': '37.0.0',
        //   'latest_version': '38.2.1',
        //   'force_update': true,
        //   'maintenance_mode': false,
        // });

        // Set config settings (e.g. cache expiration)
        await _remoteConfig.setConfigSettings(RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(seconds: 4),
        ));

        // Fetch and activate
        await _remoteConfig.fetchAndActivate();
        log(_remoteConfig.getString('minimum_version'));
        _minimumVersion = _remoteConfig.getString('minimum_version');
        _latestVersion = _remoteConfig.getString('latest_version');
        _forceUpdate = _remoteConfig.getBool('force_update');
        _maintenanceMode = _remoteConfig.getBool('maintenance_mode');
        
        debugPrint('Firebase Remote Config loaded successfully: min=$_minimumVersion, latest=$_latestVersion, force=$_forceUpdate, maintenance=$_maintenanceMode');
      } catch (e) {
        debugPrint('Error initializing Firebase Remote Config: $e. Falling back to default values.');
      }
    } else {
      debugPrint('Firebase not available. Running VersionCheckService in mock mode.');
    }
  }

  /// Check version status by comparing package info version against remote configuration
  Future<VersionStatus> checkVersionStatus() async {
    // 1. Check Maintenance Mode
    if (_maintenanceMode) {
      return VersionStatus.maintenance;
    }

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      
      debugPrint('VersionCheck: Current=$currentVersion, Min=$_minimumVersion, Latest=$_latestVersion, Force=$_forceUpdate');

      // 2. Check Force Update
      if (_forceUpdate && _compareVersions(currentVersion, _minimumVersion) < 0) {
        return VersionStatus.forceUpdate;
      }

      // 3. Check Flexible Update
      if (_compareVersions(currentVersion, _latestVersion) < 0) {
        return VersionStatus.flexibleUpdate;
      }
    } catch (e) {
      debugPrint('Error checking package version: $e');
    }

    return VersionStatus.upToDate;
  }

  /// Helper to compare two semantic version strings.
  /// Returns < 0 if v1 < v2, > 0 if v1 > v2, and 0 if v1 == v2.
  int _compareVersions(String v1, String v2) {
    // Clean build number or suffixes if present (e.g., "1.0.0+1" or "37.0.0-beta" -> "1.0.0")
    final cleanV1 = v1.split('+').first.split('-').first;
    final cleanV2 = v2.split('+').first.split('-').first;

    final List<int> parts1 = cleanV1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final List<int> parts2 = cleanV2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final int maxLen = math.max(parts1.length, parts2.length);
    for (int i = 0; i < maxLen; i++) {
      final int val1 = i < parts1.length ? parts1[i] : 0;
      final int val2 = i < parts2.length ? parts2[i] : 0;
      if (val1 < val2) return -1;
      if (val1 > val2) return 1;
    }
    return 0;
  }
}
