import 'dart:math';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive/hive.dart';
import 'package:mea_mobile/models/notification_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  late Box<NotificationModel> _box;

  Future<void> init() async {
    _box = Hive.box<NotificationModel>('notifications');
    await _requestPermissions();
    await _setupInterceptors();
  }

  Future<void> _requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _setupInterceptors() async {
    // Foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _saveNotification(message);
    });
    // App opened from terminated/background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _saveNotification(message);
    });
  }

  Future<void> _saveNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      final model = NotificationModel(
        id: message.messageId ?? _randomId(),
        title: notification.title ?? 'Notification',
        body: notification.body ?? '',
        receivedAt: DateTime.now(),
        isRead: false,
      );
      await _box.put(model.id, model);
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

  String _randomId() {
    final rand = Random();
    return List.generate(12, (_) => rand.nextInt(10)).join();
  }
}
