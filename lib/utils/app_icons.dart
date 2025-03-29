import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A utility class for managing custom icons in the MEA Mobile app.
///
/// This class provides methods to easily access SVG, PNG, and JPEG icons
/// with consistent sizing and coloring options.
class AppIcons {
  // Private constructor to prevent instantiation
  AppIcons._();

  // Base paths for icons
  static const String _basePath = 'assets/icons/';
  static const String _bottomBarPath = 'assets/icons/bottombar/';

  /// Returns an SVG icon as a widget
  ///
  /// [name] - The name of the SVG file without extension
  /// [size] - The size of the icon (both width and height)
  /// [color] - Optional color to tint the SVG
  /// [isBottomBar] - Whether this icon is from the bottombar directory
  static Widget svg(
    String name, {
    double size = 24.0,
    Color? color,
    BoxFit fit = BoxFit.contain,
    bool isBottomBar = false,
  }) {
    final String path = isBottomBar ? _bottomBarPath : _basePath;
    return SvgPicture.asset(
      '$path$name.svg',
      width: size,
      height: size,
      colorFilter:
          color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null,
      fit: fit,
    );
  }

  /// Returns a PNG or JPEG image as a widget
  ///
  /// [name] - The name of the image file with extension (e.g., 'logo.png')
  /// [width] - Optional width of the image
  /// [height] - Optional height of the image
  static Widget image(
    String name, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      '$_basePath$name',
      width: width,
      height: height,
      fit: fit,
    );
  }

  /// Constants for commonly used icons
  /// Add your custom icon names here as you create them
  static const String home = 'home';
  static const String explore = 'explore';
  static const String notifications = 'notifications';
  static const String services = 'services';
  static const String settings = 'settings';
  static const String logo = 'logo.png';
  static const String envelope = 'envelope.png';
  static const String lock = 'lock.png';

  /// Bottom bar icons
  static Widget bottomBarServices({
    double size = 24.0,
    Color? color,
    bool isActive = false,
  }) {
    return svg('services', size: size, color: color, isBottomBar: true);
  }

  static Widget bottomBarExplore({
    double size = 24.0,
    Color? color,
    bool isActive = false,
  }) {
    return svg('explore', size: size, color: color, isBottomBar: true);
  }

  static Widget bottomBarHome({
    double size = 24.0,
    Color? color,
    bool isActive = false,
  }) {
    // Using services icon as placeholder until a dedicated home icon is added
    return svg('services', size: size, color: color, isBottomBar: true);
  }

  static Widget bottomBarOffers({
    double size = 24.0,
    Color? color,
    bool isActive = false,
  }) {
    return svg('offers', size: size, color: color, isBottomBar: true);
  }

  static Widget bottomBarSettings({
    double size = 24.0,
    Color? color,
    bool isActive = false,
  }) {
    // Using services icon as placeholder until a dedicated settings/account icon is added
    return svg('services', size: size, color: color, isBottomBar: true);
  }
}
