import 'package:flutter/material.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/auth/vendor_auth_service.dart';
import 'package:shimmer/shimmer.dart';

/// A screen that checks if the user is already logged in
/// and redirects to the appropriate screen
class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  final AuthService _authService = AuthService();
  final VendorAuthService _vendorAuthService = VendorAuthService();

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Add a small delay to ensure everything is initialized properly
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // First check if vendor is logged in
      final isVendorLoggedIn = await _vendorAuthService.isLoggedIn();
      
      if (isVendorLoggedIn && mounted) {
        // Vendor is logged in, go directly to vendor home screen
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/vendor-home',
          (route) => false,
        );
        return; // Exit early
      }
      
      // If not logged in as vendor, check regular user login.
      // ensureValidSession() will transparently refresh an expired-but-still
      // refreshable token, so a user returning after a long time is only sent
      // to the landing screen when their session truly cannot be recovered.
      final isUserValid = await _authService.ensureValidSession();

      if (!mounted) return;

      if (isUserValid) {
        // User session is valid (or was just refreshed), go to home screen
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        // No recoverable session found, go to landing screen
        Navigator.of(context).pushReplacementNamed('/');
      }
    } catch (e) {
      // Error occurred, go to landing screen
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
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
            // Just display the logo normally
            Image.asset('assets/images/logo.png', width: 220),
            const SizedBox(height: 20),
            // Animated text with shimmer effect
            Shimmer.fromColors(
              baseColor: Colors.grey,
              highlightColor: Colors.white,
              period: const Duration(milliseconds: 1500),
              child: Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
