import 'package:flutter/material.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Add a small delay to ensure everything is initialized properly
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // Check if we have a token
      final token = await _authService.getToken();

      if (!mounted) return;

      if (token != null) {
        // We have a token, check if it's valid by trying to get the current user
        final user = await _authService.getCurrentUser();

        if (!mounted) return;

        if (user != null) {
          // Token is valid and we have user data, go to home screen
          Navigator.of(context).pushReplacementNamed('/home');
        } else {
          // Token exists but we couldn't get user data, go to landing screen
          Navigator.of(context).pushReplacementNamed('/');
        }
      } else {
        // No token, go to landing screen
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
