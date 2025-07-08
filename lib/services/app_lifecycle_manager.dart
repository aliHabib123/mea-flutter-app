import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/navigation_service.dart';

/// AppLifecycleManager handles the app's lifecycle events and executes
/// custom logic when the app starts or resumes from background.
class AppLifecycleManager extends StatefulWidget {
  final Widget child;
  
  const AppLifecycleManager({
    super.key,
    required this.child,
  });

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager> with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  AppLifecycleState? _lastLifecycleState;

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
    // the app is coming from background
    if ((_lastLifecycleState == AppLifecycleState.inactive || 
         _lastLifecycleState == AppLifecycleState.paused) && 
        state == AppLifecycleState.resumed) {
      _runResumeLogic();
    }
    
    _lastLifecycleState = state;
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
    
    try {
      // Check if token is valid
      final isTokenValid = await _authService.isTokenValid();
      developer.log('Token validity on startup: $isTokenValid');
      
      if (isTokenValid) {
        // If logged in, refresh token
        final refreshResult = await _authService.refreshToken();
        
        if (refreshResult == null) {
          // Token refresh failed, redirect to landing screen
          developer.log('Token refresh failed on startup, redirecting to landing');
          _navigateToLandingScreen();
          return;
        }
        
        developer.log('Token refreshed successfully on startup');
        // Continue with normal app flow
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
  
  /// Logic to run when app resumes from background
  Future<void> _runResumeLogic() async {
    developer.log('Running resume logic');
    
    try {
      // Check if token is valid
      final isTokenValid = await _authService.isTokenValid();
      developer.log('Token validity on resume: $isTokenValid');
      
      if (isTokenValid) {
        // If logged in, refresh token
        final refreshResult = await _authService.refreshToken();
        
        if (refreshResult == null) {
          // Token refresh failed, redirect to landing screen
          developer.log('Token refresh failed on resume, redirecting to landing');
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
