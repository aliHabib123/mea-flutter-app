import 'package:flutter/material.dart';

/// Utility functions for device-specific behavior and detection
class DeviceUtils {
  /// Checks if the app is running in compatibility mode on an iPad
  /// 
  /// This detects when an iPhone app is running letterboxed on an iPad
  /// by comparing the app's reported size with the actual window size.
  /// A significant difference indicates letterboxing is present.
  static bool isRunningInCompatibilityMode(BuildContext context) {
    // Get the app's reported screen size
    final screenSize = MediaQuery.of(context).size;
    
    // Get the actual device window size
    final windowSize = WidgetsBinding.instance.window.physicalSize / 
                      WidgetsBinding.instance.window.devicePixelRatio;
    
    // When an app runs in compatibility mode, the app's reported size doesn't match
    // the actual window size due to letterboxing (with some tolerance for rounding)
    return (screenSize.width < windowSize.width - 10) || 
           (screenSize.height < windowSize.height - 10);
  }
}
