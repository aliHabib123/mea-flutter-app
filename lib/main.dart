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
  // IMPORTANT: This function runs in a separate isolate (background process)
  // It will not display logs in the main console unless you're debugging

  // Ensure Firebase is initialized
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Print debug info
  // print('========== BACKGROUND MESSAGE HANDLER TRIGGERED ==========');
  // print('Message ID: ${message.messageId}');
  // print('Message Type: ${message.notification != null ? "Notification" : "Data only"}');
  // print('Notification Title: ${message.notification?.title}');
  // print('Notification Body: ${message.notification?.body}');
  // print('Data Payload: ${message.data}');
  // print('Sent Time: ${message.sentTime}');
  // print('TTL: ${message.ttl}');

  try {
    // Initialize Hive
    await Hive.initFlutter();
    Hive.registerAdapter(NotificationModelAdapter());
    final box = await Hive.openBox<NotificationModel>('notifications');

    //print('Hive initialized in background handler, box open: ${box.isOpen}');

    // Always create a notification model regardless of message type
    // First try to use the notification payload
    final notification = message.notification;
    String notificationId =
        message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString();
    String title;
    String body;

    if (notification != null) {
      // Use notification payload
      title = notification.title ?? 'New Notification';
      body = notification.body ?? '';
      //print('Creating notification model from notification payload');
    } else if (message.data.containsKey('title')) {
      // Use data payload if it has title
      title = message.data['title'] ?? 'New Notification';
      body = message.data['body'] ?? '';
      //print('Creating notification model from data payload');
    } else if (message.data.isNotEmpty) {
      // Use generic title with data
      title = 'New Message';
      body = 'You have received a new message';
      //print('Creating generic notification for data-only message');
    } else {
      // Fallback for empty messages
      title = 'New Notification';
      body = 'You have received a new notification';
      //print('Creating fallback notification for empty message');
    }

    // Create the notification model
    final model = NotificationModel(
      id: notificationId,
      title: title,
      body: body,
      receivedAt: DateTime.now(),
      isRead: false,
    );

    // Save to Hive
    await box.put(model.id, model);
    //print('Background notification saved to Hive with ID: ${model.id}');

    // Verify it was saved
    final saved = box.get(model.id);
    if (saved != null) {
      // print('VERIFICATION SUCCESS: Notification saved to Hive');
      // print('Title: ${saved.title}');
      // print('Body: ${saved.body}');
    } else {
      // print(
      //   'VERIFICATION FAILED: Notification not found in Hive after saving!',
      // );
    }
  } catch (e) {
    //print('ERROR in background message handler: $e');
  }
}

// Observer to handle app lifecycle changes
class _AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    //print('========== APP LIFECYCLE CHANGED: $state ==========');

    if (state == AppLifecycleState.resumed) {
      // App resumed from background, check for notifications
      //print(
      //  'App resumed from background, checking for pending notifications...',
      //);

      // Create a small delay to ensure everything is initialized
      Future.delayed(const Duration(milliseconds: 500), () {
        //print('Executing delayed check for pending notifications');
        NotificationService().checkForPendingNotifications();
      });
    } else if (state == AppLifecycleState.paused) {
      //print('App paused (going to background)');
    } else if (state == AppLifecycleState.inactive) {
      //print('App inactive (may be switching to another app)');
    } else if (state == AppLifecycleState.detached) {
      //print('App detached (may be terminated)');
    }
  }
}

void main() {
  // Wrap the entire initialization in a try-catch to prevent white screens
  runZonedGuarded(
    () async {
      // Ensure Flutter is initialized
      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Firebase with options
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } catch (e) {
        // If Firebase is already initialized, this will catch the error
        // This can happen if Firebase was already initialized by the native code
        //print('Firebase initialization error (may be already initialized): $e');
      }

      // Set the background message handler
      try {
        //print('Registering Firebase background message handler...');
        FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler,
        );
        //print('Successfully registered Firebase background message handler');
      } catch (e) {
        //print('ERROR registering background message handler: $e');
      }

      // Request notification permissions
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // For iOS, we need a different approach to handle FCM token
      if (Platform.isIOS) {
        //print('iOS platform detected, implementing robust token handling');

        // Request explicit notification permissions first
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        // Permission settings are not being used since debug prints are commented out

        // Set foreground notification presentation options
        // Setting alert to false prevents iOS system from showing notifications in foreground
        // Our flutter_local_notifications will handle foreground notifications instead
        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
              alert: false, // Don't show system notification in foreground
              badge: true, // Still update the app badge
              sound: true, // Still play notification sound
            );

        // Print detailed iOS app information
        //print(
        //  'iOS Bundle ID: ${Platform.isIOS ? await FirebaseMessaging.instance.getAPNSToken() : "Not iOS"}',
        //);
        //print(
        //  'iOS App Group: ${Platform.isIOS ? "Check Xcode for App Group settings" : "Not iOS"}',
        //);
        //print(
        //  'iOS Notification Settings: ${await FirebaseMessaging.instance.getNotificationSettings()}',
        //);

        // Start a periodic timer to check for tokens
        int attempts = 0;
        Timer.periodic(const Duration(seconds: 5), (timer) async {
          attempts++;
          //print('Token check attempt: $attempts');

          // Notification settings check removed since it's not being used
          // Previously checked with: await FirebaseMessaging.instance.getNotificationSettings()

          // Check APNS token
          try {
            final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            //print('APNS Token check: $apnsToken');

            if (apnsToken != null) {
              // If we have an APNS token, try to get the FCM token
              try {
                final fcmToken = await FirebaseMessaging.instance.getToken();
                //print('FCM Token obtained: $fcmToken');
                // Once we have both tokens, we can stop the timer
                if (fcmToken != null) {
                  timer.cancel();
                  //print('Token monitoring completed successfully');
                }
              } catch (e) {
                //print('Error getting FCM token: $e');
              }
            }
          } catch (e) {
            //print('Error checking APNS token: $e');
          }

          // Limit attempts to avoid infinite checking
          if (attempts >= 20) {
            //print('Reached maximum token check attempts. Stopping checks.');
            timer.cancel();
          }
        });

        // Set up a listener for token refresh
        FirebaseMessaging.instance.onTokenRefresh
            .listen((fcmToken) {
              //print('FCM Token refreshed: $fcmToken');
              // Here you would typically send this token to your server
            })
            .onError((err) {
              //print('FCM token refresh error: $err');
            });
      } else {
        // For non-iOS platforms, we can get the token directly
        try {
          // Get token but don't store it since we're not using it
          await FirebaseMessaging.instance.getToken();
          // FCM token retrieval successful but not used (print statements commented out)
        } catch (e) {
          // Error handling for token retrieval (print statement commented out)
        }
      }

      // Initialize Hive for local storage
      await Hive.initFlutter();
      Hive.registerAdapter(NotificationModelAdapter());
      await Hive.openBox<NotificationModel>('notifications');

      // Initialize NotificationService after Firebase and Hive are ready
      await NotificationService().init();

      // Add app lifecycle observer to check for notifications when app is resumed
      WidgetsBinding.instance.addObserver(_AppLifecycleObserver());

      // Set preferred orientations to portrait only
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      // Run the app
      runApp(const App());
    },
    (error, stack) {
      // Handle any errors that occur during initialization
      debugPrint('Fatal error during app initialization: $error');
      debugPrint(stack.toString());

      // Attempt to run a minimal app that at least shows something
      // rather than a white screen
      runApp(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/logo.png', width: 220),
                  const SizedBox(height: 20),
                  const Text(
                    'Something went wrong',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      // Try to restart the app
                      main();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
