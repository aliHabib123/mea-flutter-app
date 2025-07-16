import 'package:flutter/material.dart';
import 'dart:math';

/// Utility class for UI-related helper methods
class UIHelper {
  /// Calculates appropriate bottom padding for screens with bottom navigation bar
  /// to handle different navigation styles (gesture vs 3-button navigation)
  ///
  /// This helps ensure proper spacing at the bottom of scrollable content
  /// without excessive empty space on devices with 3-button navigation
  static double calculateBottomPadding(BuildContext context) {
    // Get the bottom padding from MediaQuery (system navigation height)
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // Most devices with 3-button navigation have a bottom padding of ~48 pixels
    // Devices with gesture navigation typically have smaller values
    debugPrint('bottomPadding: $bottomPadding');
    // For devices with minimal bottom padding (gesture navigation)
    if (bottomPadding == 75) {
      return 75; // Minimal padding for breathing room
    }

    // For devices with 3-button navigation, we subtract the navigation button height
    // to avoid excessive empty space, since our navigation bar already accounts for some padding
    return max(
      0,
      bottomPadding,
    ); // Typically results in minimal padding on 3-button nav devices
  }
}
