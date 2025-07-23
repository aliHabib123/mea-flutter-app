import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

/// Utility class for testing FCM token refresh functionality
class FcmTokenTester {
  /// Force a token refresh by deleting the current token and getting a new one
  /// This simulates what happens when a token naturally refreshes
  static Future<void> simulateTokenRefresh() async {
    try {
      debugPrint('🧪 Testing: Starting FCM token refresh simulation');
      
      // Get the current token for comparison
      final currentToken = await FirebaseMessaging.instance.getToken();
      debugPrint('🧪 Testing: Current FCM token: $currentToken');
      
      // Delete the token to force Firebase to generate a new one
      await FirebaseMessaging.instance.deleteToken();
      debugPrint('🧪 Testing: Deleted FCM token');
      
      // Request a new token
      final newToken = await FirebaseMessaging.instance.getToken();
      debugPrint('🧪 Testing: New FCM token: $newToken');
      
      // Compare tokens
      if (currentToken != newToken) {
        debugPrint('🧪 Testing: FCM token successfully changed');
      } else {
        debugPrint('🧪 Testing: FCM token did not change - unexpected behavior');
      }
    } catch (e) {
      debugPrint('🧪 Testing: Error during FCM token refresh simulation: $e');
    }
  }
  
  /// Show a simple dialog to test FCM token refresh
  static void showTestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test FCM Token Refresh'),
        content: const Text(
          'This will delete your current FCM token and request a new one to simulate a token refresh event.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              simulateTokenRefresh();
              Navigator.of(context).pop();
              
              // Show confirmation
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('FCM token refresh simulated. Check the logs for details.'),
                  duration: Duration(seconds: 5),
                ),
              );
            },
            child: const Text('Simulate Token Refresh'),
          ),
        ],
      ),
    );
  }
}
