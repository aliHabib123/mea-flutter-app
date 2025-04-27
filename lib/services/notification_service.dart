import 'dart:math';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';
import 'package:mea_mobile/models/notification_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  late Box<NotificationModel> _box;
  
  // Channel ID for Android notifications
  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';
  static const String _channelDescription = 'This channel is used for important notifications.';

  Future<void> init() async {
    _box = Hive.box<NotificationModel>('notifications');
    
    // Initialize local notifications
    await _initLocalNotifications();
    
    // Request permissions for Firebase Messaging
    await _requestPermissions();
    
    // Set up Firebase Messaging interceptors
    await _setupInterceptors();
    
    // Set up token refresh listener
    _messaging.onTokenRefresh.listen((token) {
      print('FCM Token refreshed in NotificationService: $token');
      // Here you would typically send this token to your server
    });
  }
  
  Future<void> _initLocalNotifications() async {
    // Initialize settings for Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // Initialize settings for iOS with enhanced settings
    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: false, // We'll request this through Firebase
      requestBadgePermission: false, // We'll request this through Firebase
      requestSoundPermission: false, // We'll request this through Firebase
      // Add notification categories for iOS
      notificationCategories: [
        DarwinNotificationCategory(
          'basicCategory',
          actions: [
            DarwinNotificationAction.plain('open', 'Open'),
          ],
          options: <DarwinNotificationCategoryOption>{
            DarwinNotificationCategoryOption.allowAnnouncement,
          },
        ),
      ],
    );
    
    // Initialize settings for all platforms
    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    
    // Initialize the plugin
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        print('Local notification tapped: ${response.payload}');
        // Handle notification tap
      },
    );
    
    // Create notification channel for Android
    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.high,
    );
    
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _setupInterceptors() async {
    // Foreground message handler - only save to Hive, no foreground notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.notification?.title}');
      // Save notification to Hive but don't show foreground notification
      _saveNotification(message);
      print('Notification saved to Hive only (no foreground display)');
    });
    
    // App opened from background/terminated state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Background message opened: ${message.notification?.title}');
      _saveNotification(message);
    });
    
    // Check for initial message (app opened from terminated state)
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      print('Initial message: ${initialMessage.notification?.title}');
      _saveNotification(initialMessage);
    }
  }
  
  // Note: We've removed the _showForegroundNotification method as we're now only saving notifications to Hive
  // and not showing foreground notifications

  Future<void> _saveNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      print('Saving notification: ${notification.title}');
      print('Notification data: ${message.data}');
      
      final model = NotificationModel(
        id: message.messageId ?? _randomId().toString(),
        title: notification.title ?? 'Notification',
        body: notification.body ?? '',
        receivedAt: DateTime.now(),
        isRead: false,
      );
      await _box.put(model.id, model);
      print('Notification saved to Hive with ID: ${model.id}');
    } else {
      print('Received message without notification: ${message.data}');
    }
  }

  List<NotificationModel> getNotifications() {
    return _box.values.toList().reversed.toList();
  }

  int getUnreadCount() {
    return _box.values.where((n) => !n.isRead).length;
  }

  Future<void> markAllAsRead() async {
    for (final n in _box.values.where((n) => !n.isRead)) {
      n.isRead = true;
      await n.save();
    }
  }

  // Generate a random integer ID for notifications
  int _randomId() {
    final rand = Random();
    return rand.nextInt(100000000);
  }
}
