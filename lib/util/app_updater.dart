import 'package:flutter/material.dart';
import '../services/update_service.dart';
import 'package:in_app_update/in_app_update.dart';

class AppUpdater {
  static final AppUpdater _instance = AppUpdater._internal();
  final UpdateService _updateService = UpdateService();
  
  factory AppUpdater() {
    return _instance;
  }
  
  AppUpdater._internal();
  
  /// Check for app updates
  /// Call this method in the initState of your main screen or home page
  Future<void> checkForUpdates(BuildContext context) async {
    // Add a small delay to ensure the app is fully loaded
    await Future.delayed(const Duration(seconds: 2));
    
    // Check for updates
    await _updateService.checkForUpdates(context);
  }
  
  /// For Android only: Complete a flexible update if one was started
  /// Call this when appropriate, e.g., from a button press or after certain actions
  Future<void> completeFlexibleUpdate() async {
    try {
      // This will only have an effect if a flexible update was previously started
      await InAppUpdate.completeFlexibleUpdate();
    } catch (e) {
      debugPrint('Failed to complete flexible update: $e');
    }
  }
}
