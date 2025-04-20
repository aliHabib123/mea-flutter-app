import 'package:flutter/material.dart';

/// Extension to AppIcons class to add media-related icons
class AppIconsMedia {
  // Media icon for bottom navigation
  static Widget bottomBarMedia({
    required Color color,
    bool isActive = false,
    double size = 24.0,
  }) {
    return Icon(
      Icons.newspaper,
      color: color,
      size: size,
    );
  }
}
