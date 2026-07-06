import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:mea_mobile/app.dart';
import 'package:mea_mobile/services/navigation_service.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart'; // Use static methods only, do not instantiate
import 'dart:io';
import 'package:mea_mobile/screens/drawer_screens/personal_schedule_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mea_mobile/models/notification_model.dart';
import 'package:mea_mobile/services/notification_service.dart';
import 'package:mea_mobile/services/logging/shipbook_service.dart';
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

  // Initialize ShipBook logging
  await ShipBookService().initialize();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Log error to ShipBook
    ShipBookService.getLogger('FlutterError').e(details.exception.toString());
  };

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // If Firebase is already initialized, this will catch the error
    ShipBookService.getLogger('Firebase').w('Firebase initialization error: $e');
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
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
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
  // Never let notification setup failures (e.g. APNS token not ready yet on
  // iOS) prevent the app from launching. Startup must always reach runApp().
  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('NotificationService init failed (continuing startup): $e');
  }

  WidgetsBinding.instance.addObserver(_AppLifecycleObserver());
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(ShareHandlerApp());
}

class ShareHandlerApp extends StatefulWidget {
  const ShareHandlerApp({super.key});
  @override
  State<ShareHandlerApp> createState() => _ShareHandlerAppState();
}

class _ShareHandlerAppState extends State<ShareHandlerApp> {
  StreamSubscription? _intentDataStreamSubscription;
  File? _sharedPdfFile;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _isInitialSharedPdfHandled = false;
  bool _appIsFullyInitialized = false;

  @override
  void initState() {
    super.initState();
    //print('DEBUG: ShareHandlerApp initState called');
    // Listen for incoming shared files while app is running
    // Listen for incoming shared PDFs while app is running
    // Use static methods for receive_sharing_intent (do not instantiate)
    // Use singleton instance for receive_sharing_intent >=1.4.5
    _intentDataStreamSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen(
          (List<SharedMediaFile> value) {
            if (value.isNotEmpty &&
                value.first.path.toLowerCase().endsWith('.pdf')) {
              setState(() {
                _sharedPdfFile = File(value.first.path);
              });
              // Navigate to PersonalScheduleScreen with the shared PDF
              _openPersonalScheduleWithSharedPdf(_sharedPdfFile!);
            }
          },
          onError: (err) {
            //print("getMediaStream error: $err");
          },
        );

    // For app launch from share
    // For app launch from share intent
    // Use singleton instance for receive_sharing_intent >=1.4.5
    ReceiveSharingIntent.instance
        .getInitialMedia()
        .then((List<SharedMediaFile> value) {
          //print('DEBUG: getInitialMedia returned ${value.length} files');
          if (value.isNotEmpty &&
              value.first.path.toLowerCase().endsWith('.pdf')) {
            //print('DEBUG: Found shared PDF at app launch: ${value.first.path}');
            setState(() {
              _sharedPdfFile = File(value.first.path);
              // Mark that we need to handle this file once the app is fully initialized
              _isInitialSharedPdfHandled = false;
            });
            // We'll handle navigation in the didChangeDependencies instead of here
            // This ensures the app is fully initialized before navigating
          } else if (value.isNotEmpty) {
            //print('DEBUG: Received non-PDF file: ${value.first.path}');
          } else {
            //print('DEBUG: No initial shared files found');
          }
        })
        .catchError((error) {
          //print('DEBUG: Error in getInitialMedia: $error');
        });
  }

  void _openPersonalScheduleWithSharedPdf(File sharedPdf) {
    //print(
    //  'DEBUG: _openPersonalScheduleWithSharedPdf called with file: ${sharedPdf.path}',
    //);
    //print(
    //  'DEBUG: Navigator key state: ${_navigatorKey.currentState != null ? "Available" : "NULL"}',
    //);
    //print('DEBUG: App fully initialized: $_appIsFullyInitialized');

    // Use the navigator key instead of context for more reliable navigation
    // This works even when the app is launched from a share intent
    if (_navigatorKey.currentState != null && _appIsFullyInitialized) {
      //print('DEBUG: Using navigatorKey for navigation');
      _navigatorKey.currentState!.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => PersonalScheduleScreen(sharedPdf: sharedPdf),
        ),
        (route) => false,
      );
    } else {
      //print('DEBUG: Navigator not available yet, saving file for later');
      // If navigator isn't ready yet, save the file and let the app handle it in build
      setState(() {
        _sharedPdfFile = sharedPdf;
        _isInitialSharedPdfHandled = false;
      });
    }
  }

  @override
  void dispose() {
    _intentDataStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    //print('DEBUG: didChangeDependencies called');

    // Handle any pending shared PDF after the app is fully initialized
    // This avoids the "Failed to handle route information in Flutter" error on iOS
    if (_sharedPdfFile != null && !_isInitialSharedPdfHandled) {
      //print(
      //  'DEBUG: Found pending shared PDF, scheduling navigation with delay',
      //);
      // Use a longer delay to ensure everything is ready
      Future.delayed(const Duration(milliseconds: 1500), () {
        //print('DEBUG: Delayed navigation timer fired');
        if (mounted && _sharedPdfFile != null) {
          //print('DEBUG: Widget still mounted, proceeding with navigation');
          _isInitialSharedPdfHandled = true;
          _appIsFullyInitialized = true;
          _openPersonalScheduleWithSharedPdf(_sharedPdfFile!);
        } else {
          //print('DEBUG: Widget no longer mounted or file is null');
        }
      });
    } else {
      // Mark app as initialized after first frame on normal startup
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() => _appIsFullyInitialized = true);
          //print('DEBUG: App marked as fully initialized');
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //print(
    //  'DEBUG: ShareHandlerApp build called, sharedPdf: ${_sharedPdfFile?.path}',
    //);
    return App(navigatorKey: NavigationService.navigatorKey, initialSharedPdf: _sharedPdfFile);
  }
}
