import 'package:flutter/material.dart';
import 'package:mea_mobile/screens/vendor/vendor_login_screen.dart';
import 'package:mea_mobile/services/auth/vendor_auth_service.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mea_mobile/utils/app_assets.dart';

/// A screen that checks if the vendor is already logged in
/// and redirects to the appropriate screen
class VendorAuthCheckScreen extends StatefulWidget {
  const VendorAuthCheckScreen({super.key});

  @override
  State<VendorAuthCheckScreen> createState() => _VendorAuthCheckScreenState();
}

class _VendorAuthCheckScreenState extends State<VendorAuthCheckScreen> {
  final VendorAuthService _authService = VendorAuthService();

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Add a small delay to ensure everything is initialized properly
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // Check if vendor is logged in
      final isLoggedIn = await _authService.isLoggedIn();

      if (!mounted) return;

      if (isLoggedIn) {
        // Vendor is logged in, go to vendor home screen
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/vendor-home',
          (route) => false, // Remove all previous routes
        );
      } else {
        // No token or token is invalid, go to vendor login screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const VendorLoginScreen()),
        );
      }
    } catch (e) {
      // Error occurred, go to vendor login screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const VendorLoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Just display the logo
            Image.asset(AppAssets.logo, width: 220),
            const SizedBox(height: 20),
            // Animated text with shimmer effect
            Shimmer.fromColors(
              baseColor: Colors.grey[400]!,
              highlightColor: Colors.grey[100]!,
              child: const Text(
                'Please wait...',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
