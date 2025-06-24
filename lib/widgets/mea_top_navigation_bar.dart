import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/screens/announcements_screen.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/screens/qr_scanner_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/notification_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/widgets/profile_picture_helper.dart';

class MEATopNavigationBar extends StatefulWidget
    implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(80);

  final String title;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final double elevation;
  final UserModel? user;
  final bool showLogo;
  final bool showNotification;
  final bool showProfilePicture;
  final int notificationCount;
  final bool showScanIconForVendor; // New property for scan icon

  const MEATopNavigationBar({
    super.key,
    this.title = '',
    this.onBackPressed,
    this.actions,
    this.centerTitle = true,
    this.elevation = 1.0,
    this.user,
    this.showLogo = true,
    this.showNotification = true,
    this.showProfilePicture = true,
    this.notificationCount = 0,
    this.showScanIconForVendor = true,
  });

  @override
  State<MEATopNavigationBar> createState() => _MEATopNavigationBarState();
}

class _MEATopNavigationBarState extends State<MEATopNavigationBar> {
  String? _localProfilePicturePath;
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();
  DateTime _lastRefreshTime = DateTime.now();
  StreamSubscription? _profilePictureSubscription;
  StreamSubscription? _notificationSubscription;
  int _unreadNotificationCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
    _initNotifications();
  }

  void _initNotifications() {
    // Get initial unread count
    _unreadNotificationCount = _notificationService.getUnreadCount();

    // Force an initial update of the unread count
    _notificationService.updateUnreadCount();

    // Listen for notification count updates
    _notificationSubscription = _notificationService.unreadCountStream.listen((
      count,
    ) {
      setState(() {
        _unreadNotificationCount = count;
      });
    });

    // Listen for profile picture updates
    _profilePictureSubscription = AuthService.onProfilePictureRefreshed.listen((
      path,
    ) {
      //debugPrint('TOP NAV: Received profile picture update notification: $path');
      if (mounted) {
        setState(() {
          _localProfilePicturePath = path;
        });
      }
    });
  }

  @override
  void didUpdateWidget(MEATopNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check if we should refresh the profile picture
    _checkForProfilePictureRefresh();
  }

  @override
  void dispose() {
    // Cancel the subscription when the widget is disposed
    _profilePictureSubscription?.cancel();
    _notificationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkForProfilePictureRefresh() async {
    // Only refresh if it's been at least 2 seconds since the last refresh
    // This prevents excessive refreshes during rebuilds
    final now = DateTime.now();
    if (now.difference(_lastRefreshTime).inSeconds >= 2) {
      _lastRefreshTime = now;
      await _loadProfilePicture();
    }
  }

  Future<void> _loadProfilePicture() async {
    //debugPrint('TOP NAV: Loading profile picture');
    final path = await _authService.getProfilePicturePath();
    if (path != null && mounted) {
      //debugPrint('TOP NAV: Found profile picture at $path');
      setState(() {
        _localProfilePicturePath = path;
      });
    } else {
      //debugPrint('TOP NAV: No profile picture found or widget unmounted');
    }
  }

  // Check if the current user is a vendor (dummy implementation for now)
  bool _isVendor() {
    return true;
    // TODO: Replace with actual implementation that checks user role/permissions
    // For now, we'll return true if the user ID contains 'vendor' or user type contains 'vendor'
    if (widget.user == null) {
      return false;
    }

    // Check user ID
    String idStr = widget.user!.id.toString();
    if (idStr.toLowerCase().contains('vendor')) {
      return true;
    }

    // Check user type
    String userType = '';

    if (widget.user!.userType != null &&
        widget.user!.userType!.name.isNotEmpty) {
      userType = widget.user!.userType!.name.toLowerCase();
    } else if (widget.user!.userTypeString.isNotEmpty) {
      userType = widget.user!.userTypeString.toLowerCase();
    }

    return userType.contains('vendor');
  }

  // Navigate to QR code scanner screen
  void _navigateToQRScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );
  }

  Widget _buildProfilePicture() {
    const String heroTag = 'profile_picture_hero';
    return GestureDetector(
      onTap: () {
        showProfilePictureFullScreen(
          context: context,
          localProfilePicturePath: _localProfilePicturePath,
          networkProfilePictureUrl: widget.user?.profilePictureUrl,
          heroTag: heroTag,
        );
      },
      child:
          _localProfilePicturePath != null
              ? Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.file(
                    File(_localProfilePicturePath!),
                    key: ValueKey('profile_image_$_localProfilePicturePath'),
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.person,
                        color: AppTheme.meaRed,
                        size: 28,
                      );
                    },
                  ),
                ),
              )
              : (widget.user?.profilePictureUrl != null
                  ? Hero(
                    tag: heroTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.network(
                        widget.user!.profilePictureUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.person,
                            color: AppTheme.meaRed,
                            size: 28,
                          );
                        },
                      ),
                    ),
                  )
                  : Icon(Icons.person, color: AppTheme.meaRed, size: 28)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFEAEAEA),
      elevation: widget.elevation,
      automaticallyImplyLeading: false,
      toolbarHeight: 80,
      flexibleSpace: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEAEAEA),
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                red: 0,
                green: 0,
                blue: 0,
                alpha: 0.3,
              ),
              blurRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Logo on the left
              if (widget.showLogo)
                Image.asset(AppAssets.logo, width: 100, height: 100),
              const SizedBox(width: 8),

              // Welcome text and user name
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Welcome Back,',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      (widget.user?.name ?? 'FULL NAME').toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.normal,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              // Notification bell with badge
              if (widget.showNotification)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: Image.asset(
                        AppAssets.notificationsIcon,
                        width: 26,
                        height: 26,
                      ),
                      onPressed: () {
                        // Reset notification count when opening announcements screen
                        _notificationService.resetNotificationCount();

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AnnouncementsScreen(),
                          ),
                        );
                      },
                    ),
                    if (_unreadNotificationCount > 0)
                      Positioned(
                        left: 0,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.meaRed,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _unreadNotificationCount > 99
                                ? '99+'
                                : _unreadNotificationCount.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

              // Scan QR Code icon for vendors
              // if (widget.showScanIconForVendor && _isVendor())
              //   IconButton(
              //     icon: const Icon(
              //       Icons.qr_code_scanner,
              //       color: AppTheme.meaRed,
              //       size: 26,
              //     ),
              //     onPressed: () {
              //       // Navigate to QR code scanner page (will implement later)
              //       _navigateToQRScanner();
              //     },
              //   ),

              // Profile picture
              if (widget.showProfilePicture)
                GestureDetector(
                  onTap: () {
                    showProfilePictureFullScreen(
                      context: context,
                      localProfilePicturePath: _localProfilePicturePath,
                      networkProfilePictureUrl: widget.user?.profilePictureUrl,
                      heroTag: 'profile_picture_hero',
                    );
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          _localProfilePicturePath == null &&
                                  widget.user?.profilePictureUrl == null
                              ? AppTheme.meaRed.withValues(
                                red: AppTheme.meaRed.r / 255,
                                green: AppTheme.meaRed.g / 255,
                                blue: AppTheme.meaRed.b / 255,
                                alpha: 0.1,
                              )
                              : null,
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: _buildProfilePicture(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
