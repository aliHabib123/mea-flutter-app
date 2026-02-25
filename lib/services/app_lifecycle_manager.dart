import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/navigation_service.dart';

/// AppLifecycleManager handles the app's lifecycle events and executes
/// custom logic when the app starts or resumes from background.
class AppLifecycleManager extends StatefulWidget {
  final Widget child;

  const AppLifecycleManager({super.key, required this.child});

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  AppLifecycleState? _lastLifecycleState;
  DateTime _lastAuthCheckTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Run startup logic when the app first initializes
    _runStartupLogic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    developer.log('App lifecycle state changed to: $state');

    // If previous state was inactive/paused and new state is resumed,
    // the app is coming from background - BUT only if enough time has passed
    if ((_lastLifecycleState == AppLifecycleState.inactive ||
            _lastLifecycleState == AppLifecycleState.paused) &&
        state == AppLifecycleState.resumed) {
      // Only run resume logic if app was in background for a significant time
      // This prevents interference with normal app usage
      final now = DateTime.now();
      final timeSinceLastCheck = now.difference(_lastAuthCheckTime);
      if (timeSinceLastCheck.inMinutes > 5) {
        // Only check every 5 minutes
        _runResumeLogic();
      } else {
        developer.log(
          'Skipping resume logic - too soon since last check (${timeSinceLastCheck.inMinutes} minutes)',
        );
      }
    }

    _lastLifecycleState = state;
  }

  /// Clear user data from SharedPreferences
  /// This ensures we don't have stale or invalid data when a token refresh fails
  Future<void> _clearUserData() async {
    try {
      // Use the AuthService's internal methods to clear user data
      await _authService.logout();
      developer.log('User data cleared successfully');
    } catch (e) {
      developer.log('Error clearing user data: $e');
    }
  }

  /// Navigate to landing screen
  void _navigateToLandingScreen() {
    // Use a post-frame callback to avoid navigation during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        // Use the global NavigationService instead of context
        NavigationService.navigateToAndRemoveUntil('/');
        developer.log('Navigation to landing screen requested');
      } catch (e) {
        developer.log('Navigation error: $e');
        // As a fallback, try again after a short delay
        Future.delayed(const Duration(milliseconds: 500), () {
          try {
            NavigationService.navigateToAndRemoveUntil('/');
          } catch (e) {
            developer.log('Second navigation attempt failed: $e');
          }
        });
      }
    });
  }

  /// Logic to run when app first starts
  Future<void> _runStartupLogic() async {
    developer.log('Running startup logic');
    _lastAuthCheckTime = DateTime.now();

    try {
      // Check if user is logged in
      final isLoggedIn = await _authService.isLoggedIn();

      if (isLoggedIn) {
        // Try to refresh the token
        final refreshedUser = await _authService.refreshToken();

        if (refreshedUser == null) {
          // Token refresh failed, clear user data and redirect to landing screen
          developer.log(
            'Token refresh failed on startup, clearing user data and redirecting to landing',
          );
          await _clearUserData();
          _navigateToLandingScreen();
          return;
        }

        developer.log('Startup logic completed successfully');
      } else {
        // Not logged in, redirect to landing screen
        developer.log('Not logged in on startup, redirecting to landing');
        _navigateToLandingScreen();
      }
    } catch (e) {
      developer.log('Error during startup logic: $e');
      // On any error, redirect to landing screen
      _navigateToLandingScreen();
    }
  }

  /// Check if the user is already logged out
  /// This is more reliable than checking routes, as it directly checks
  /// the authentication state
  Future<bool> _isUserLoggedOut() async {
    // Check if the user is already logged in
    // If they're not logged in, we don't need to redirect them
    final bool isLoggedIn = await _authService.isLoggedIn();

    developer.log('User logged in status: $isLoggedIn');
    return !isLoggedIn;
  }

  /// Logic to run when app resumes from background
  Future<void> _runResumeLogic() async {
    developer.log('Running resume logic');
    _lastAuthCheckTime = DateTime.now();

    // Skip authentication check if user is already logged out
    // This means they're either on an auth screen or have explicitly logged out
    if (await _isUserLoggedOut()) {
      developer.log(
        'User is already logged out, skipping auth check on resume',
      );
      return;
    }

    try {
      // Check if token is valid
      final isTokenValid = await _authService.isTokenValid();
      developer.log('Token validity on resume: $isTokenValid');

      if (isTokenValid) {
        // If logged in, refresh token
        final refreshResult = await _authService.refreshToken();

        if (refreshResult == null) {
          // Token refresh failed, clear user data and redirect to landing screen
          developer.log(
            'Token refresh failed on resume, clearing user data and redirecting to landing',
          );
          await _clearUserData();
          _navigateToLandingScreen();
          return;
        }

        developer.log('Token refreshed successfully on resume');
        // Stay on current screen since we're already logged in
      } else {
        // Not logged in, redirect to landing screen
        developer.log('Not logged in on resume, redirecting to landing');
        _navigateToLandingScreen();
      }
    } catch (e) {
      developer.log('Error during resume logic: $e');
      // On any error, redirect to landing screen
      _navigateToLandingScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
