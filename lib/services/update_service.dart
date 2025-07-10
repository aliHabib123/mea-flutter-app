import 'dart:io';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart'; // Using your existing url_launcher
import 'package:http/http.dart' as http; // Using your existing http
import 'package:in_app_update/in_app_update.dart';
import 'dart:convert';

class UpdateService {
  static final UpdateService _instance = UpdateService._internal();

  // Singleton pattern
  factory UpdateService() {
    return _instance;
  }

  UpdateService._internal();

  /// Package name for the app on Google Play (Android)
  /// This needs to match your actual package name
  final String _androidPackageName = 'com.lcca.app';

  /// App ID for the iOS App Store
  /// This should be your actual App Store ID
  final String _iOSAppId = '6745181531';

  /// iOS App Store URL with placeholder for app ID
  String get _appStoreUrl => 'https://apps.apple.com/app/id$_iOSAppId';

  /// Google Play Store URL with placeholder for package name
  String get _playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$_androidPackageName';

  /// Check if app needs update
  Future<void> checkForUpdates(BuildContext context) async {
    try {
      if (Platform.isAndroid) {
        await _checkAndroidUpdate(context);
      } else if (Platform.isIOS) {
        await _checkIOSUpdate(context);
      }
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
  }

  /// Check for Android updates using in_app_update package
  Future<void> _checkAndroidUpdate(BuildContext context) async {
    try {
      // Use Android's in-app update feature
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        if (updateInfo.immediateUpdateAllowed) {
          // Perform immediate update if available
          await InAppUpdate.performImmediateUpdate();
        } else if (updateInfo.flexibleUpdateAllowed) {
          // Or start flexible update if available
          await InAppUpdate.startFlexibleUpdate();
        } else {
          // Fallback to manual update through Play Store
          await _showUpdateDialog(
            context,
            'Update Available',
            'A new version is available. Would you like to update now?',
          );
        }
      }
    } catch (e) {
      debugPrint('Android update check failed: $e');
      // Fallback to manual update option if the in-app update fails
      await _showUpdateDialog(
        context,
        'Update Available',
        'A new version may be available. Would you like to check the Play Store?',
      );
    }
  }

  /// Check for iOS updates directly using App Store lookup
  Future<void> _checkIOSUpdate(BuildContext context) async {
    try {
      // Get current app version
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Lookup App Store version
      final url = 'https://itunes.apple.com/lookup?id=$_iOSAppId';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        debugPrint('Failed to check iOS app version: ${response.statusCode}');
        return;
      }

      final jsonResult = json.decode(response.body);
      final results = jsonResult['results'];

      if (results.isEmpty) {
        debugPrint('No app info found for iOS app ID: $_iOSAppId');
        return;
      }

      final storeVersion = results[0]['version'];

      // Compare versions
      if (_isVersionNewer(storeVersion, currentVersion)) {
        await _showUpdateDialog(
          context,
          'Update Available',
          'A new version is available on the App Store. Would you like to update now?',
          canDismiss: true,
        );
      } else {
        debugPrint(
          'App is up to date. Current: $currentVersion, Store: $storeVersion',
        );
      }
    } catch (e) {
      debugPrint('iOS version check failed: $e');
    }
  }

  /// Compare version strings (simple implementation)
  bool _isVersionNewer(String newVersion, String currentVersion) {
    List<int> current = currentVersion.split('.').map(int.parse).toList();
    List<int> latest = newVersion.split('.').map(int.parse).toList();

    // Compare major, minor, patch versions
    for (int i = 0; i < 3; i++) {
      if (latest[i] > current[i]) return true;
      if (latest[i] < current[i]) return false;
    }

    return false; // versions are equal
  }

  /// Show update dialog
  Future<void> _showUpdateDialog(
    BuildContext context,
    String title,
    String message, {
    bool canDismiss = true,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: canDismiss,
      builder:
          (context) => WillPopScope(
            onWillPop: () async => canDismiss,
            child: AlertDialog(
              title: Text(title),
              content: Text(message),
              actions: [
                if (canDismiss)
                  TextButton(
                    child: const Text('Later'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                TextButton(
                  child: const Text('Update Now'),
                  onPressed: () async {
                    final url = Platform.isIOS ? _appStoreUrl : _playStoreUrl;
                    final Uri uri = Uri.parse(url);

                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }

                    if (canDismiss) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
          ),
    );
  }
}
