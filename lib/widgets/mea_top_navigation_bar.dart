import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/screens/announcements_screen.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/notification_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';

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

  // Show profile picture in full-screen view
  void _showProfilePictureFullScreen(BuildContext context) {
    // Check if we have a profile picture to show
    if (_localProfilePicturePath == null &&
        widget.user?.profilePictureUrl == null) {
      // No profile picture available
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No profile picture available')));
      return;
    }

    // Use a simple fixed tag for the hero animation
    const String heroTag = 'profile_picture_hero';
    
    // Get screen size to calculate image dimensions
    final screenWidth = MediaQuery.of(context).size.width;
    final imageSize = screenWidth * 0.8; // 80% of screen width

    // Determine which image source to use
    Widget imageWidget;
    if (_localProfilePicturePath != null) {
      // Use local file
      imageWidget = Material(
        color: Colors.transparent,
        child: Hero(
          tag: heroTag,
          child: ClipOval(
            child: SizedBox(
              width: imageSize,
              height: imageSize,
              child: Image.file(
                File(_localProfilePicturePath!),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      );
    } else if (widget.user?.profilePictureUrl != null) {
      // Use network image
      imageWidget = Material(
        color: Colors.transparent,
        child: Hero(
          tag: heroTag,
          child: ClipOval(
            child: SizedBox(
              width: imageSize,
              height: imageSize,
              child: Image.network(
                widget.user!.profilePictureUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value:
                          loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                      color: AppTheme.meaRed,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    } else {
      // This shouldn't happen due to our earlier check
      return;
    }

    // Show the full-screen dialog with Material as parent for Hero animation
    showDialog(
      context: context,
      barrierDismissible: true, // Dismiss when tapping outside
      barrierColor: Colors.black.withAlpha(150), // Semi-transparent barrier
      builder: (context) => GestureDetector(
        onTap: () => Navigator.of(context).pop(), // Dismiss on tap anywhere
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: 10,
            sigmaY: 10,
          ), // Blurry background
          child: Dialog(
            backgroundColor: Colors.transparent, // Transparent dialog background
            elevation: 0, // No shadow
            insetPadding: EdgeInsets.zero, // No padding
            child: GestureDetector(
              onTap: () {}, // Prevent dismissing when tapping on the image
              child: Center(child: imageWidget),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePicture() {
    // Use the same fixed hero tag as in _showProfilePictureFullScreen
    const String heroTag = 'profile_picture_hero';

    // First try to use local profile picture if available
    if (_localProfilePicturePath != null) {
      final file = File(_localProfilePicturePath!);
      return Hero(
        tag: heroTag,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Image.file(
            file,
            // Add a key based on the file path to force rebuild when the path changes
            key: ValueKey('profile_image_$_localProfilePicturePath'),
            fit: BoxFit.cover,
            // Disable caching to ensure we always load the latest image
            cacheWidth: null,
            cacheHeight: null,
            errorBuilder: (context, error, stackTrace) {
              //debugPrint('TOP NAV: Error loading profile image: $error');
              return Icon(Icons.person, color: AppTheme.meaRed, size: 28);
            },
          ),
        ),
      );
    }

    // If no local picture, try to use the URL from user model
    if (widget.user?.profilePictureUrl != null) {
      return Hero(
        tag: heroTag,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Image.network(
            widget.user!.profilePictureUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              //debugPrint('TOP NAV: Error loading profile image: $error');
              return Icon(Icons.person, color: AppTheme.meaRed, size: 28);
            },
          ),
        ),
      );
    }

    // Fallback to icon
    return Icon(Icons.person, color: AppTheme.meaRed, size: 28);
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

              // Profile picture
              if (widget.showProfilePicture)
                GestureDetector(
                  onTap: () {
                    // Open profile picture in full-screen view
                    _showProfilePictureFullScreen(context);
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
