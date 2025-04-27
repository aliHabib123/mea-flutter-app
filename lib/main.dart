import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import 'dart:async';
import 'package:mea_mobile/app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mea_mobile/models/notification_model.dart';
import 'package:mea_mobile/services/notification_service.dart';
import 'firebase_options.dart';

// Define a top-level function to handle background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Print debug info
  print('Handling a background message: ${message.messageId}');
  print('Background message title: ${message.notification?.title}');
  print('Background message body: ${message.notification?.body}');
  print('Background message data: ${message.data}');
}

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Set the background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Request notification permissions
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  
    // For iOS, we need a different approach to handle FCM token
  if (Platform.isIOS) {
    print('iOS platform detected, implementing robust token handling');
    
    // Request explicit notification permissions first
    final notificationSettings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    print('User notification settings: ${notificationSettings.authorizationStatus}');
    
    // Set foreground notification presentation options
    // Setting alert to false prevents iOS system from showing notifications in foreground
    // Our flutter_local_notifications will handle foreground notifications instead
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: false,  // Don't show system notification in foreground
      badge: true,   // Still update the app badge
      sound: true,   // Still play notification sound
    );
    
    // Print detailed iOS app information
    print('iOS Bundle ID: ${Platform.isIOS ? await FirebaseMessaging.instance.getAPNSToken() : "Not iOS"}');
    print('iOS App Group: ${Platform.isIOS ? "Check Xcode for App Group settings" : "Not iOS"}');
    print('iOS Notification Settings: ${await FirebaseMessaging.instance.getNotificationSettings()}');
    
    // Start a periodic timer to check for tokens
    int attempts = 0;
    Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;
      print('Token check attempt: $attempts');
      
      // Check notification settings
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      print('Current notification settings: ${settings.authorizationStatus}');
      
      // Check APNS token
      try {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        print('APNS Token check: $apnsToken');
        
        if (apnsToken != null) {
          // If we have an APNS token, try to get the FCM token
          try {
            final fcmToken = await FirebaseMessaging.instance.getToken();
            print('FCM Token obtained: $fcmToken');
            // Once we have both tokens, we can stop the timer
            if (fcmToken != null) {
              timer.cancel();
              print('Token monitoring completed successfully');
            }
          } catch (e) {
            print('Error getting FCM token: $e');
          }
        }
      } catch (e) {
        print('Error checking APNS token: $e');
      }
      
      // Limit attempts to avoid infinite checking
      if (attempts >= 20) {
        print('Reached maximum token check attempts. Stopping checks.');
        timer.cancel();
      }
    });
    
    // Set up a listener for token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((fcmToken) {
      print('FCM Token refreshed: $fcmToken');
      // Here you would typically send this token to your server
    }).onError((err) {
      print('FCM token refresh error: $err');
    });
  } else {
    // For non-iOS platforms, we can get the token directly
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      print('FCM Token: $fcmToken');
    } catch (e) {
      print('Error getting FCM token: $e');
    }
  }
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  Hive.registerAdapter(NotificationModelAdapter());
  await Hive.openBox<NotificationModel>('notifications');
  
  // Initialize NotificationService after Firebase and Hive are ready
  await NotificationService().init();
  
  // Set preferred orientations to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Run the app
  runApp(const App());
}
