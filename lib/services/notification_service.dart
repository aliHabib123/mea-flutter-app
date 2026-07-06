import 'dart:math';
import 'dart:async';
import 'dart:io' show Platform;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/screens/offer_details_screen.dart';
import 'package:mea_mobile/screens/service_detail_screen.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/navigation_service.dart';
import 'package:mea_mobile/models/notification_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  late Box<NotificationModel> _box;

  // Stream controller for notification count updates
  final _unreadCountController = StreamController<int>.broadcast();
  Stream<int> get unreadCountStream => _unreadCountController.stream;

  // Flag to track if notifications have been viewed
  bool _notificationsViewed = false;

  // Channel ID for Android notifications
  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';
  static const String _channelDescription =
      'This channel is used for important notifications.';

  Future<void> init() async {
    //print('========== INITIALIZING NOTIFICATION SERVICE ==========');

    // Print FCM token for debugging
    try {
      final fcmToken = await _messaging.getToken();
      //print('FCM Token: $fcmToken');

      if (fcmToken == null || fcmToken.isEmpty) {
        //print('WARNING: FCM Token is null or empty!');
      }

      // For iOS, also check APNS token
      if (Platform.isIOS) {
        final apnsToken = await _messaging.getAPNSToken();
        //print('APNS Token: $apnsToken');

        if (apnsToken == null || apnsToken.isEmpty) {
          //print('WARNING: APNS Token is null or empty!');
        }
      }
    } catch (e) {
      //print('ERROR getting FCM token: $e');
    }

    // Check for notifications received while app was in background
    await checkForPendingNotifications();

    // Ensure the box is open, if not, open it
    try {
      if (Hive.isBoxOpen('notifications')) {
        _box = Hive.box<NotificationModel>('notifications');
        //print('Notifications box was already open, got reference');
      } else {
        _box = await Hive.openBox<NotificationModel>('notifications');
        //print('Opened notifications box');
      }

      //print('Hive box status: isOpen=${_box.isOpen}, length=${_box.length}');

      // Log existing notifications
      // if (_box.isOpen && _box.length > 0) {
      //   print('Existing notifications in Hive:');
      //   for (var notification in _box.values) {
      //     print('  - ID: ${notification.id}, Title: ${notification.title}');
      //   }
      // } else {
      //   print('No existing notifications in Hive');
      // }
    } catch (e) {
      //print('ERROR initializing Hive box: $e');
    }

    // Initialize local notifications
    await _initLocalNotifications();

    // Request permissions for Firebase Messaging
    await _requestPermissions();

    // Set up Firebase Messaging interceptors
    await _setupInterceptors();

    // Set up token refresh listener
    _messaging.onTokenRefresh.listen((token) {
      debugPrint('FCM Token refreshed in NotificationService: $token');
      // Update the token on the backend
      _updateTokenOnBackend(token);
    });
  }
  
  /// Update the FCM token on the backend when it changes
  Future<void> _updateTokenOnBackend(String token) async {
    try {
      final authService = AuthService();
      final result = await authService.updateFcmToken(token);
      
      if (result) {
        debugPrint('Successfully updated FCM token on backend');
      } else {
        debugPrint('Failed to update FCM token on backend - user may not be logged in');
      }
    } catch (e) {
      debugPrint('Error during FCM token update: $e');
    }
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
              actions: [DarwinNotificationAction.plain('open', 'Open')],
              options: <DarwinNotificationCategoryOption>{
                DarwinNotificationCategoryOption.allowAnnouncement,
              },
            ),
          ],
        );

    // Initialize settings for all platforms
    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    // Initialize the plugin
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Local notification tapped: ${response.payload}');
        // Handle notification tap with deep linking
        if (response.payload != null) {
          _handleNotificationPayload(response.payload!);
        }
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
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<void> _requestPermissions() async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
  }

  Future<void> _setupInterceptors() async {
    debugPrint(
      '========== SETTING UP FIREBASE MESSAGING INTERCEPTORS ==========',
    );
    // Diagnostics only. On iOS getToken() throws `apns-token-not-set` when the
    // APNS token has not arrived yet (a startup race). This must NOT abort
    // interceptor setup or app startup, so log best-effort and carry on.
    try {
      debugPrint('FCM Token: ${await FirebaseMessaging.instance.getToken()}');
      debugPrint(
        'Notification Settings: ${await FirebaseMessaging.instance.getNotificationSettings()}',
      );
    } catch (e) {
      debugPrint('Skipping FCM token/settings log (APNS not ready yet): $e');
    }

    // Foreground message handler - save to Hive but don't show foreground notification
    FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) {
        debugPrint('========== FOREGROUND MESSAGE RECEIVED ==========');
        debugPrint('Message ID: ${message.messageId}');
        debugPrint('Notification Title: ${message.notification?.title}');
        debugPrint('Notification Body: ${message.notification?.body}');
        debugPrint('Data: ${message.data}');

        // Save notification to Hive
        _saveNotification(message);
        
        // Show foreground notification with proper payload for deep linking
        _showForegroundNotification(message);
      },
      onError: (error) {
        debugPrint('ERROR in FirebaseMessaging.onMessage: $error');
      },
      onDone: () {
        debugPrint('FirebaseMessaging.onMessage stream closed');
      },
    );
    debugPrint('Registered FirebaseMessaging.onMessage listener');

    // App opened from background/terminated state
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        debugPrint('========== BACKGROUND MESSAGE OPENED ==========');
        debugPrint('Message ID: ${message.messageId}');
        debugPrint('Notification Title: ${message.notification?.title}');
        debugPrint('Notification Body: ${message.notification?.body}');
        debugPrint('Data: ${message.data}');

        // Use the same saving logic as foreground to ensure consistency
        _saveNotification(message);
        
        // Handle deep linking based on notification data
        if (message.data.containsKey('mutual_id')) {
          final mutualId = message.data['mutual_id'];
          debugPrint('Background notification with mutual_id: $mutualId - Navigating to mutual screen');
          _navigateToMutualScreen(mutualId);
        } else if (message.data.containsKey('offer_id')) {
          final offerId = message.data['offer_id'];
          debugPrint('Background notification with offer_id: $offerId - Navigating to offer details');
          _navigateToOfferScreen(offerId);
        } else if (message.data.containsKey('service_id')) {
          final serviceId = message.data['service_id'];
          debugPrint('Background notification with service_id: $serviceId - Navigating to service details');
          _navigateToServiceScreen(serviceId);
        } else if (message.data.containsKey('type')) {
          final type = message.data['type'];
          debugPrint('Background notification with type: $type');
          
          // Handle different notification types
          switch (type) {
            case 'new_mutual':
              if (message.data.containsKey('mutual_id')) {
                final mutualId = message.data['mutual_id'];
                _navigateToMutualScreen(mutualId);
              }
              break;
            case 'new_offer':
              if (message.data.containsKey('offer_id')) {
                final offerId = message.data['offer_id'];
                _navigateToOfferScreen(offerId);
              }
              break;
            case 'new_service':
              if (message.data.containsKey('service_id')) {
                final serviceId = message.data['service_id'];
                _navigateToServiceScreen(serviceId);
              }
              break;
          }
        }
      },
      onError: (error) {
        debugPrint('ERROR in FirebaseMessaging.onMessageOpenedApp: $error');
      },
    );
    debugPrint('Registered FirebaseMessaging.onMessageOpenedApp listener');

    // Check for initial message (app opened from terminated state)
    try {
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('========== INITIAL MESSAGE ==========');
        debugPrint('Message ID: ${initialMessage.messageId}');
        debugPrint('Notification Title: ${initialMessage.notification?.title}');
        debugPrint('Notification Body: ${initialMessage.notification?.body}');
        debugPrint('Data: ${initialMessage.data}');
        
        // Save the initial message notification
        _saveNotification(initialMessage);
        
        // Handle deep linking for app opened from terminated state
        if (initialMessage.data.containsKey('mutual_id')) {
          final mutualId = initialMessage.data['mutual_id'];
          debugPrint('Initial message with mutual_id: $mutualId - Navigating to mutual screen');
          // Add slight delay to ensure app is ready for navigation
          Future.delayed(Duration(milliseconds: 500), () {
            _navigateToMutualScreen(mutualId);
          });
        } else if (initialMessage.data.containsKey('offer_id')) {
          final offerId = initialMessage.data['offer_id'];
          debugPrint('Initial message with offer_id: $offerId - Navigating to offer details');
          Future.delayed(Duration(milliseconds: 500), () {
            _navigateToOfferScreen(offerId);
          });
        } else if (initialMessage.data.containsKey('service_id')) {
          final serviceId = initialMessage.data['service_id'];
          debugPrint('Initial message with service_id: $serviceId - Navigating to service details');
          Future.delayed(Duration(milliseconds: 500), () {
            _navigateToServiceScreen(serviceId);
          });
        } else if (initialMessage.data.containsKey('type')) {
          final type = initialMessage.data['type'];
          debugPrint('Initial message with type: $type');
          
          // Handle different notification types
          switch (type) {
            case 'new_mutual':
              if (initialMessage.data.containsKey('mutual_id')) {
                final mutualId = initialMessage.data['mutual_id'];
                Future.delayed(Duration(milliseconds: 500), () {
                  _navigateToMutualScreen(mutualId);
                });
              }
              break;
            case 'new_offer':
              if (initialMessage.data.containsKey('offer_id')) {
                final offerId = initialMessage.data['offer_id'];
                Future.delayed(Duration(milliseconds: 500), () {
                  _navigateToOfferScreen(offerId);
                });
              }
              break;
            case 'new_service':
              if (initialMessage.data.containsKey('service_id')) {
                final serviceId = initialMessage.data['service_id'];
                Future.delayed(Duration(milliseconds: 500), () {
                  _navigateToServiceScreen(serviceId);
                });
              }
              break;
          }
        }
      } else {
        debugPrint('No initial message found');
      }
    } catch (e) {
      debugPrint('ERROR getting initial message: $e');
    }
  }

  // Show a foreground notification using flutter_local_notifications
  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    // Create payload string for deep linking
    String? payload = _createPayloadFromMessage(message);

    if (notification != null && android != null) {
      debugPrint('Showing Android foreground notification: ${notification.title}');

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            icon: android.smallIcon ?? '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: payload,
      );
    } else if (notification != null) {
      debugPrint('Showing iOS foreground notification: ${notification.title}');

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
    }
  }

  // Create a structured payload string from the message data
  String? _createPayloadFromMessage(RemoteMessage message) {
    if (message.data.isEmpty) {
      return null;
    }

    // Create a simple JSON string from the data
    return message.data.toString();
  }

  // Handle the notification payload for deep linking
  void _handleNotificationPayload(String payload) {
    debugPrint('Handling notification payload: $payload');
    
    try {
      // Extract data from the payload string
      // The payload is in format {key: value, key2: value2}
      final Map<String, String> data = {};
      final cleanPayload = payload.replaceAll('{', '').replaceAll('}', '');
      final pairs = cleanPayload.split(', ');
      
      for (var pair in pairs) {
        final keyValue = pair.split(': ');
        if (keyValue.length == 2) {
          data[keyValue[0]] = keyValue[1];
        }
      }
      
      debugPrint('Parsed notification data: $data');

      // Handle deep linking based on notification type
      if (data.containsKey('mutual_id')) {
        final mutualId = data['mutual_id'];
        debugPrint('Deep linking to mutual with ID: $mutualId');
        _navigateToMutualScreen(mutualId!);
      } else if (data.containsKey('offer_id')) {
        final offerId = data['offer_id'];
        debugPrint('Deep linking to offer with ID: $offerId');
        _navigateToOfferScreen(offerId!);
      } else if (data.containsKey('service_id')) {
        final serviceId = data['service_id'];
        debugPrint('Deep linking to service with ID: $serviceId');
        _navigateToServiceScreen(serviceId!);
      } else if (data.containsKey('type')) {
        final type = data['type'];
        debugPrint('Notification type: $type');
        
        // Handle other notification types as needed
        switch (type) {
          case 'new_mutual':
            if (data.containsKey('mutual_id')) {
              final mutualId = data['mutual_id'];
              _navigateToMutualScreen(mutualId!);
            }
            break;
          case 'new_offer':
            if (data.containsKey('offer_id')) {
              final offerId = data['offer_id'];
              _navigateToOfferScreen(offerId!);
            }
            break;
          case 'new_service':
            if (data.containsKey('service_id')) {
              final serviceId = data['service_id'];
              _navigateToServiceScreen(serviceId!);
            }
            break;
          // Add more cases as needed for different notification types
        }
      }
    } catch (e) {
      debugPrint('Error parsing notification payload: $e');
    }
  }
  
  // Static flag to indicate whether to navigate to mutual screen
  static bool shouldNavigateToMutualScreen = false;
  
  // Navigate to general mutuals screen (not specific mutual detail)
  void _navigateToMutualScreen(String mutualId) {
    // Note: We're ignoring the specific mutualId parameter since we've simplified the flow
    // to always navigate to the general Mutuals screen rather than specific mutual details
    debugPrint('Navigating to general mutuals screen using NavigationService');
    shouldNavigateToMutualScreen = true;
    
    // Find and mark any notifications with this mutual_id as read
    if (_box.isOpen) {
      for (var key in _box.keys) {
        final notification = _box.get(key);
        if (notification != null && 
            notification.payload != null && 
            notification.payload!['mutual_id'] == mutualId && 
            !notification.isRead) {
          // Mark as read
          notification.isRead = true;
          notification.save();
          debugPrint('Marked notification with mutual_id: $mutualId as read');
        }
      }
      // Update the unread count after marking read
      _updateUnreadCount();
    }
    
    Future.delayed(Duration.zero, () {
      try {
        // Use the NavigationService to navigate to the mutual screen
        // This works even if the app is already open on a different screen
        debugPrint('Actually navigating to /mutual route now');
        NavigationService.navigateTo('/mutual');
      } catch (e) {
        debugPrint('Error navigating to mutual screen: $e');
      }
    });
  }
  
  // Public method to navigate to offer details screen
  void navigateToOfferScreen(String offerId) {
    _navigateToOfferScreen(offerId);
  }
  
  // Private implementation to navigate to offer details screen
  void _navigateToOfferScreen(String offerId) {
    debugPrint('Navigating to offer details screen for offer ID: $offerId');
    
    // Find and mark any notifications with this offer_id as read
    if (_box.isOpen) {
      for (var key in _box.keys) {
        final notification = _box.get(key);
        if (notification != null && 
            notification.payload != null && 
            notification.payload!['offer_id'] == offerId && 
            !notification.isRead) {
          // Mark as read
          notification.isRead = true;
          notification.save();
          debugPrint('Marked notification with offer_id: $offerId as read');
        }
      }
      // Update the unread count after marking read
      _updateUnreadCount();
    }
    
    Future.delayed(Duration.zero, () {
      try {
        // Use the app's API service to fetch the offer details
        final apiService = ApiService();
        apiService.get('/api/offers/$offerId').then((response) {
          // API service returns the parsed JSON body
          if (response != null && response['success'] == true && response['data'] != null) {
            final offerData = response['data'];
            final offerModel = OfferModel.fromJson(offerData);
            
            // Navigate to offer details screen with the fetched offer model
            Navigator.of(NavigationService.navigatorKey.currentContext!).push(
              MaterialPageRoute(
                builder: (context) => OfferDetailsScreen(offer: offerModel),
              ),
            );
          } else {
            debugPrint('Failed to parse offer data from response');
          }
        }).catchError((error) {
          debugPrint('Error fetching offer data: $error');
        });
      } catch (e) {
        debugPrint('Error navigating to offer details screen: $e');
      }
    });
  }
  
  // Public method to navigate to service details screen
  void navigateToServiceScreen(String serviceId) {
    _navigateToServiceScreen(serviceId);
  }
  
  // Private implementation to navigate to service details screen
  void _navigateToServiceScreen(String serviceId) {
    debugPrint('Navigating to service details screen for service ID: $serviceId');
    
    // Find and mark any notifications with this service_id as read
    if (_box.isOpen) {
      for (var key in _box.keys) {
        final notification = _box.get(key);
        if (notification != null && 
            notification.payload != null && 
            notification.payload!['service_id'] == serviceId && 
            !notification.isRead) {
          // Mark as read
          notification.isRead = true;
          notification.save();
          debugPrint('Marked notification with service_id: $serviceId as read');
        }
      }
      // Update the unread count after marking read
      _updateUnreadCount();
    }
    
    Future.delayed(Duration.zero, () {
      try {
        // Use the app's API service to fetch the service details
        final apiService = ApiService();
        apiService.get('/api/services/$serviceId').then((response) {
          // API service returns the parsed JSON body
          if (response != null && response['success'] == true && response['data'] != null) {
            final serviceData = response['data'];
            final serviceModel = ServiceModel.fromJson(serviceData);
            
            // Navigate to service details screen with the fetched service model
            Navigator.of(NavigationService.navigatorKey.currentContext!).push(
              MaterialPageRoute(
                builder: (context) => ServiceDetailScreen(service: serviceModel),
              ),
            );
          } else {
            debugPrint('Failed to parse service data from response');
          }
        }).catchError((error) {
          debugPrint('Error fetching service data: $error');
        });
      } catch (e) {
        debugPrint('Error navigating to service details screen: $e');
      }
    });
  }

  Future<void> _saveNotification(RemoteMessage message) async {
    debugPrint('========== SAVING NOTIFICATION TO HIVE ==========');
    final notification = message.notification;

    if (notification != null) {
      debugPrint('Message ID: ${message.messageId}');
      debugPrint('Notification Title: ${notification.title}');
      debugPrint('Notification Body: ${notification.body}');
      debugPrint('Notification Data: ${message.data}');

      // Generate a unique ID if messageId is null
      final notificationId = message.messageId ?? _randomId().toString();
      debugPrint('Using notification ID: $notificationId');

      final model = NotificationModel(
        id: notificationId,
        title: notification.title ?? 'Notification',
        body: notification.body ?? '',
        receivedAt: DateTime.now(),
        isRead: false,
        payload: message.data, // Save the notification payload data
      );

      // Debug log before saving
      debugPrint(
        'Hive box status before saving: isOpen=${_box.isOpen}, length=${_box.length}',
      );

      // Print all existing notifications in Hive
      if (_box.isOpen && _box.length > 0) {
        debugPrint('Existing notifications in Hive before saving:');
        for (var key in _box.keys) {
          final existingNotification = _box.get(key);
          debugPrint('  - ID: $key, Title: ${existingNotification?.title}');
        }
      }

      try {
        // Ensure the box is open
        if (!_box.isOpen) {
          debugPrint('WARNING: Hive box is not open! Attempting to reopen...');
          _box = await Hive.openBox<NotificationModel>('notifications');
        }

        // Save the notification
        await _box.put(notificationId, model);
        debugPrint('Notification saved to Hive with ID: $notificationId');

        // Verify the notification was saved
        final saved = _box.get(notificationId);
        if (saved != null) {
          debugPrint(
            'VERIFICATION SUCCESS: Notification found in Hive after saving',
          );
          debugPrint(
            'Saved notification: ID=$notificationId, Title=${saved.title}, Body=${saved.body}',
          );
        } else {
          debugPrint(
            'VERIFICATION FAILED: Notification not found in Hive after saving!',
          );
        }

        // Print all notifications in Hive after saving
        debugPrint('All notifications in Hive after saving:');
        for (var key in _box.keys) {
          final existingNotification = _box.get(key);
          debugPrint('  - ID: $key, Title: ${existingNotification?.title}');
        }

        // When a new notification arrives, reset the viewed state
        _notificationsViewed = false;

        // Update unread count
        _updateUnreadCount();
      } catch (e) {
        debugPrint('ERROR saving notification to Hive: $e');
        debugPrint('Stack trace: ${StackTrace.current}');
      }
    } else {
      debugPrint(
        'Received message without notification payload: ${message.data}',
      );

      // Try to create a notification from data payload if possible
      if (message.data.containsKey('title')) {
        debugPrint('Creating notification from data payload');

        final notificationId = message.messageId ?? _randomId().toString();
        final model = NotificationModel(
          id: notificationId,
          title: message.data['title'] ?? 'Notification',
          body: message.data['body'] ?? '',
          receivedAt: DateTime.now(),
          isRead: false,
        );

        try {
          await _box.put(notificationId, model);
          debugPrint(
            'Notification created from data payload saved to Hive with ID: $notificationId',
          );

          // Reset viewed state and update count
          _notificationsViewed = false;
          _updateUnreadCount();
        } catch (e) {
          debugPrint('ERROR saving data-based notification to Hive: $e');
        }
      }
    }
  }

  List<NotificationModel> getNotifications() {
    debugPrint('========== RETRIEVING NOTIFICATIONS FROM HIVE ==========');
    // Mark as viewed when notifications are accessed
    _notificationsViewed = true;

    // Check if box is open
    if (!_box.isOpen) {
      debugPrint(
        'WARNING: Hive box is not open when retrieving notifications!',
      );
      return [];
    }

    // Get all notifications from Hive
    final notifications = _box.values.toList();
    
    // Sort notifications by receivedAt date (newest first)
    notifications.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));

    // Debug log the notifications
    debugPrint('Hive box status: isOpen=${_box.isOpen}, length=${_box.length}');
    debugPrint('Retrieved ${notifications.length} notifications from Hive:');

    if (notifications.isEmpty) {
      debugPrint('No notifications found in Hive');

      // Print all keys in the box
      debugPrint('All keys in Hive box: ${_box.keys.toList()}');
    } else {
      for (var notification in notifications) {
        debugPrint(
          '  - ID: ${notification.id}, Title: ${notification.title}, Read: ${notification.isRead}, Time: ${notification.receivedAt}',
        );
      }
    }

    return notifications;
  }

  int getUnreadCount() {
    return _box.values.where((n) => !n.isRead).length;
  }

  // Get unread count that hasn't been viewed yet
  int getNewUnreadCount() {
    if (_notificationsViewed) {
      return 0;
    }
    return getUnreadCount();
  }

  // Update the unread count stream
  void _updateUnreadCount() {
    final count = _notificationsViewed ? 0 : getUnreadCount();
    _unreadCountController.add(count);
  }

  // Public method to update the unread count
  void updateUnreadCount() {
    _updateUnreadCount();
  }

  // Check for notifications that were received while the app was in background
  // Public method that can be called when app is resumed
  Future<void> checkForPendingNotifications() async {
    debugPrint('========== CHECKING FOR PENDING NOTIFICATIONS ==========');

    try {
      // First check if Hive box is open
      if (!_box.isOpen) {
        debugPrint('WARNING: Hive box is not open, attempting to open it');
        try {
          _box = await Hive.openBox<NotificationModel>('notifications');
          debugPrint('Successfully opened notifications box');
        } catch (e) {
          debugPrint('ERROR opening Hive box: $e');
          return;
        }
      }

      // Get notification messages from system tray
      final NotificationAppLaunchDetails? launchDetails =
          await _localNotifications.getNotificationAppLaunchDetails();

      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        debugPrint(
          'App was launched by notification: ${launchDetails.notificationResponse?.payload}',
        );
      }

      // On iOS, check notification center
      if (Platform.isIOS) {
        debugPrint(
          'Checking iOS notification center for active notifications...',
        );
        final List<ActiveNotification>? activeNotifications =
            await _localNotifications
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.getActiveNotifications();

        if (activeNotifications != null && activeNotifications.isNotEmpty) {
          debugPrint(
            'SUCCESS: Found ${activeNotifications.length} active notifications in iOS notification center',
          );

          for (final notification in activeNotifications) {
            debugPrint(
              'Processing active notification: ID=${notification.id}, Title=${notification.title}',
            );

            // Check if this notification already exists in Hive
            bool isDuplicate = false;

            // First check by ID if not null
            if (notification.id != null) {
              final existingNotification = _box.get(notification.id.toString());
              if (existingNotification != null) {
                debugPrint(
                  'Notification already exists in Hive with same ID, skipping: ${notification.title}',
                );
                isDuplicate = true;
              }
            }

            // If ID check didn't find a duplicate, check by title and content
            if (!isDuplicate) {
              for (final existingNotification in _box.values) {
                // If title matches and it's a recent notification (within the last hour)
                if (existingNotification.title == notification.title) {
                  final timeDifference = DateTime.now().difference(
                    existingNotification.receivedAt,
                  );
                  if (timeDifference.inHours < 1) {
                    debugPrint(
                      'Similar notification found in Hive (same title, recent), skipping: ${notification.title}',
                    );
                    isDuplicate = true;
                    break;
                  }
                }
              }
            }

            if (isDuplicate) {
              continue;
            }

            // Create a notification model and save to Hive
            // Generate a unique ID if the notification ID is null
            final String notificationId =
                notification.id?.toString() ??
                'notification_${DateTime.now().millisecondsSinceEpoch}_${_randomId()}';

            final model = NotificationModel(
              id: notificationId,
              title: notification.title ?? 'Notification',
              body: notification.body ?? '',
              receivedAt: DateTime.now(),
              isRead: false,
            );

            await _box.put(model.id, model);
            debugPrint(
              'SAVED NEW notification to Hive: ID=${model.id}, Title=${model.title}',
            );
          }

          // Reset viewed state and update count
          _notificationsViewed = false;
          _updateUnreadCount();
        } else {
          debugPrint(
            'No active notifications found in iOS notification center',
          );
        }
      }
    } catch (e) {
      debugPrint('ERROR checking for pending notifications: $e');
    }
  }

  Future<void> markAllAsRead() async {
    for (final n in _box.values.where((n) => !n.isRead)) {
      n.isRead = true;
      await n.save();
    }
    _updateUnreadCount();
  }

  // Reset notification count when viewing notifications
  void resetNotificationCount() {
    _notificationsViewed = true;
    _updateUnreadCount();
  }

  // Clean up resources
  void dispose() {
    _unreadCountController.close();
  }

  // Generate a random integer ID for notifications
  int _randomId() {
    final rand = Random();
    return rand.nextInt(100000000);
  }
}
