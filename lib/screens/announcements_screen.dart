import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:mea_mobile/services/notification_service.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/models/notification_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:intl/intl.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:mea_mobile/widgets/full_width_banner.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  // Static method to get just the content without the wrapper
  static Widget getContent() {
    return const AnnouncementsContent();
  }

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _authService.getCurrentUser();
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      useSecondaryTheme: true,
      title: 'ANNOUNCEMENTS',
      selectedIndex: 0,
      user: _user, // Pass the user to the MEAScreenWrapper
      onBottomNavItemTapped: (index) {
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : AnnouncementsScreen.getContent(),
    );
  }
}

class AnnouncementsContent extends StatefulWidget {
  const AnnouncementsContent({super.key});

  @override
  State<AnnouncementsContent> createState() => _AnnouncementsContentState();
}

class _AnnouncementsContentState extends State<AnnouncementsContent>
    with WidgetsBindingObserver {
  late List<NotificationModel> _notifications;
  final NotificationService _notificationService = NotificationService();
  StreamSubscription? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotifications();

    // Listen for new notifications
    _notificationSubscription = FirebaseMessaging.onMessage.listen((
      RemoteMessage message,
    ) {
      //print(
      //  'AnnouncementsScreen received foreground message: ${message.notification?.title}',
      //);

      // Wait a moment for the notification to be saved to Hive
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            //print('AnnouncementsScreen refreshing notifications list after new message');
            _loadNotifications();
          });
        }
      });
    });
  }

  void _loadNotifications() {
    //print('AnnouncementsScreen: Loading notifications from service');

    // Reset notification count when viewing this screen
    _notificationService.resetNotificationCount();

    // Get notifications from Hive
    _notifications = _notificationService.getNotifications();

    //print('AnnouncementsScreen: Loaded ${_notifications.length} notifications');
  }

  @override
  void dispose() {
    // print(
    //   'AnnouncementsScreen: Disposing and marking all notifications as read',
    // );

    // No longer mark all as read automatically when leaving the screen
    // We now handle read status for individual notifications when tapped

    WidgetsBinding.instance.removeObserver(this);
    _notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh notifications when app is resumed
      setState(() {
        _loadNotifications();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the bottom padding to account for the navigation bar
    final bottomPadding =
        MediaQuery.of(context).padding.bottom + 80; // 80px for bottom nav

    return Container(
      color: const Color(0xFFEBEBEB),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Dynamic banner for announcements
          FullWidthBanner(
            locationSlug: 'announcements',
            height: 170,
            showDots: true,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 1000),
          ),
          
          // Toolbar with Mark All as Read button
          if (_notifications.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _notificationService.markAllAsRead();
                        // Reload to refresh UI with updated read status
                        _loadNotifications();
                      });
                    },
                    child: Text(
                      'Mark All as Read',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.meaRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Expanded with a SingleChildScrollView to handle overflow
          Expanded(
            child: SingleChildScrollView(
              // Add padding at the bottom to prevent content from being hidden behind keyboard
              padding: EdgeInsets.only(bottom: bottomPadding),
              physics: const AlwaysScrollableScrollPhysics(),
              child:
                  _notifications.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                        // Use shrinkWrap with a non-scrollable ListView inside a SingleChildScrollView
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 0),
                        itemCount: _notifications.length,
                        itemBuilder: (context, index) {
                          final notification = _notifications[index];
                          return _buildNotificationItem(notification);
                        },
                      ),
            ),
          ),
          // Removed fixed height SizedBox that was causing overflow
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You will see notifications here when they arrive',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    return GestureDetector(
      onTap: () {
        // Mark this specific notification as read when tapped
        setState(() {
          if (!notification.isRead) {
            notification.isRead = true;
            notification.save();
            // No need to reset the counter as it's already reset on screen open
          }
        });
        
        // Handle different types of notifications based on payload
        if (notification.hasMutualId()) {
          debugPrint('Tapped notification with mutual_id: ${notification.getMutualId()}');
          // Navigate to the mutual screen
          Navigator.pushNamed(context, '/mutual');
        } else if (notification.payload != null && notification.payload!.containsKey('offer_id')) {
          final offerId = notification.payload!['offer_id'];
          debugPrint('Tapped notification with offer_id: $offerId');
          // Use the public navigation method from notification service
          _notificationService.navigateToOfferScreen(offerId);
        } else if (notification.payload != null && notification.payload!.containsKey('service_id')) {
          final serviceId = notification.payload!['service_id'];
          debugPrint('Tapped notification with service_id: $serviceId');
          // Use the public navigation method from notification service
          _notificationService.navigateToServiceScreen(serviceId);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF000000), width: 1),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 16, top: 2),
                    child: Icon(Icons.campaign, color: AppTheme.meaRed, size: 50),
                  ),
                  // Show an indicator dot for unread notifications
                  if (!notification.isRead)
                    Positioned(
                      top: 0,
                      right: 14,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Text(
                    //   notification.title,
                    //   style: GoogleFonts.poppins(
                    //     fontSize: 13,
                    //     fontWeight:
                    //         notification.isRead
                    //             ? FontWeight.bold
                    //             : FontWeight.bold,
                    //     color: Colors.black87,
                    //   ),
                    // ),
                    // const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w600,
                        color: notification.isRead ? Colors.black54 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat(
                        'MMM d, yyyy • h:mm a',
                      ).format(notification.receivedAt),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
