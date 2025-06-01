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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Optionally, log or report the error
  };

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // If Firebase is already initialized, this will catch the error
  }

  try {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    // Intentionally left empty: background message handler registration may fail if already set or not needed
  }

  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (Platform.isIOS) {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: true,
    );
    int attempts = 0;
    Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;
      final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken != null) {
        final fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          timer.cancel();
        }
      }
      if (attempts >= 20) {
        timer.cancel();
      }
    });
    FirebaseMessaging.instance.onTokenRefresh.listen((fcmToken) {});
  } else {
    try {
      await FirebaseMessaging.instance.getToken();
    } catch (e) {
      // Intentionally left empty: non-fatal error during FCM token retrieval on non-iOS platforms
    }
  }

  await Hive.initFlutter();
  Hive.registerAdapter(NotificationModelAdapter());
  await Hive.openBox<NotificationModel>('notifications');
  await NotificationService().init();

  WidgetsBinding.instance.addObserver(_AppLifecycleObserver());
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const App());
}

