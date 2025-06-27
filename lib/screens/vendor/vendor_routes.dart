import 'package:flutter/material.dart';
import 'package:mea_mobile/screens/vendor/vendor_auth_check_screen.dart';
import 'package:mea_mobile/screens/vendor/vendor_home_screen.dart';
import 'package:mea_mobile/screens/vendor/vendor_login_screen.dart';
import 'package:mea_mobile/services/auth/vendor_auth_service.dart';

/// Helper class for handling vendor-related routing
class VendorRoutes {
  static const String authCheck = '/vendor-auth-check';
  static const String login = '/vendor-login';
  static const String home = '/vendor-home';
  
  /// Register vendor routes with the app
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      authCheck: (context) => const VendorAuthCheckScreen(),
      login: (context) => const VendorLoginScreen(),
      home: (context) => const VendorHomeScreen(),
    };
  }
  
  /// Navigate to vendor home or login based on authentication state
  static Future<void> navigateBasedOnAuth(BuildContext context) async {
    final vendorAuthService = VendorAuthService();
    
    try {
      final isLoggedIn = await vendorAuthService.isLoggedIn();
      
      if (!context.mounted) return;
      
      if (isLoggedIn) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          VendorRoutes.home, 
          (route) => false,
        );
      } else {
        Navigator.of(context).pushNamed(VendorRoutes.login);
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pushNamed(VendorRoutes.login);
    }
  }
}
