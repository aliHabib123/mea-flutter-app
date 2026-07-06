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

  /// Logic to run when app first starts.
  ///
  /// Cold-start auth is owned by AuthCheckScreen (the initial route), which
  /// validates and, if needed, refreshes the session. This method intentionally
  /// does NOT validate/refresh/navigate: doing so here raced with AuthCheckScreen
  /// and, because refreshing blacklists the previous token on the backend, the
  /// second refresh could fail with a "blacklisted token" error and log the user
  /// out. We only record the time so the resume throttle below works correctly.
  Future<void> _runStartupLogic() async {
    developer.log('Running startup logic');
    _lastAuthCheckTime = DateTime.now();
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
      // Ensure the session is usable. This keeps a still-valid token as-is and
      // transparently refreshes an expired-but-refreshable one, so returning to
      // the app after a long time in the background no longer logs the user out
      // unless their session genuinely cannot be recovered.
      final sessionValid = await _authService.ensureValidSession();
      developer.log('Session valid on resume: $sessionValid');

      if (!sessionValid) {
        // Session cannot be recovered: clear data and redirect to landing.
        developer.log(
          'Session could not be recovered on resume, clearing user data and redirecting to landing',
        );
        await _clearUserData();
        _navigateToLandingScreen();
      }
      // Otherwise stay on the current screen; the user remains logged in.
    } catch (e) {
      // Do NOT force a logout on an unexpected error (e.g. a transient network
      // failure). Keep the user where they are; a real auth failure surfaces as
      // a false result from ensureValidSession above, not as an exception.
      developer.log('Error during resume logic (staying signed in): $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
