import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_icons.dart';

class MEABottomNavigationBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const MEABottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  State<MEABottomNavigationBar> createState() => _MEABottomNavigationBarState();
}

class _MEABottomNavigationBarState extends State<MEABottomNavigationBar> {
  String? _localProfilePicturePath;
  UserModel? _user;
  final AuthService _authService = AuthService();
  DateTime _lastRefreshTime = DateTime.now();
  StreamSubscription? _profilePictureSubscription;

  @override
  void initState() {
    super.initState();
    //print('DEBUG: MEABottomNavigationBar initialized with selectedIndex: ${widget.selectedIndex}');
    _loadUserData();

    // Listen for profile picture updates
    _profilePictureSubscription = AuthService.onProfilePictureRefreshed.listen((
      path,
    ) {
      // debugPrint(
      //   'BOTTOM NAV: Received profile picture update notification: $path',
      // );
      if (mounted) {
        setState(() {
          _localProfilePicturePath = path;
        });
      }
    });
  }

  @override
  void didUpdateWidget(MEABottomNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      // print(
      //   'DEBUG: MEABottomNavigationBar selectedIndex changed from ${oldWidget.selectedIndex} to ${widget.selectedIndex}',
      // );
    }
    _checkForProfilePictureRefresh();
  }

  @override
  void dispose() {
    // Cancel the subscription when the widget is disposed
    _profilePictureSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkForProfilePictureRefresh() async {
    // Only refresh if it's been at least 2 seconds since the last refresh
    // This prevents excessive refreshes during rebuilds
    final now = DateTime.now();
    if (now.difference(_lastRefreshTime).inSeconds >= 2) {
      _lastRefreshTime = now;
      await _loadUserData();
    }
  }

  Future<void> _loadUserData() async {
    //debugPrint('BOTTOM NAV: Loading profile picture and user data');

    // Load profile picture path
    final path = await _authService.getProfilePicturePath();
    if (path != null && mounted) {
      //debugPrint('BOTTOM NAV: Found profile picture at $path');
      setState(() {
        _localProfilePicturePath = path;
      });
    } else {
      //debugPrint('BOTTOM NAV: No profile picture found or widget unmounted');
    }

    // Load user data
    final user = await _authService.getCurrentUser();
    if (user != null && mounted) {
      //debugPrint('BOTTOM NAV: Loaded user data for ${user.name}');
      setState(() {
        _user = user;
      });
    } else {
      //debugPrint('BOTTOM NAV: No user data found or widget unmounted');
    }
  }

  Widget _buildProfileIcon() {
    // First try to use local profile picture if available
    if (_localProfilePicturePath != null) {
      final file = File(_localProfilePicturePath!);
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          file,
          // Add a key based on the file path to force rebuild when the path changes
          key: ValueKey('profile_icon_$_localProfilePicturePath'),
          width: 24,
          height: 24,
          fit: BoxFit.cover,
          // Disable caching to ensure we always load the latest image
          cacheWidth: null,
          cacheHeight: null,
          errorBuilder: (context, error, stackTrace) {
            //debugPrint('BOTTOM NAV: Error loading profile icon: $error');
            return Icon(
              Icons.person,
              color:
                  widget.selectedIndex == 4
                      ? Theme.of(context).colorScheme.primary
                      : Colors.black,
              size: 24,
            );
          },
        ),
      );
    }

    // If no local picture, try to use the URL from user model
    if (_user?.profilePictureUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          _user!.profilePictureUrl!,
          width: 24,
          height: 24,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.person,
              color:
                  widget.selectedIndex == 4
                      ? Theme.of(context).colorScheme.primary
                      : Colors.black,
              size: 24,
            );
          },
        ),
      );
    }

    // Fallback to icon
    return Icon(
      Icons.person,
      color:
          widget.selectedIndex == 4
              ? Theme.of(context).colorScheme.primary
              : Colors.black,
      size: 24,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Check if we're on iOS
    final isiOS = Theme.of(context).platform == TargetPlatform.iOS;
    
    // Debug info for troubleshooting
    debugPrint('MEABottomNavigationBar - Platform is iOS: $isiOS');
    debugPrint('MEABottomNavigationBar - Bottom padding: ${MediaQuery.of(context).padding.bottom}');
    
    // Create a taller container to ensure the overflow area is included in the touch area
    // The extendBody: true flag must be set on the Scaffold that uses this widget
    return SafeArea(
      // Only add bottom padding on Android to ensure the navigation bar appears above system buttons
      // On iOS, we don't want this extra padding
      bottom: !isiOS,
      child: SizedBox(
        height: 75, // Increased height to include the overflowed button
        child: Stack(
          clipBehavior: Clip.none, // Allow overflow
          children: [
            // Bottom part with white background (actual navigation bar)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 75, // Navigation bar height
                decoration: BoxDecoration(
                  color:
                      AppTheme
                          .meaGrey, // More transparent to see content behind
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                // Main navigation items
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 16.0,
                    right: 16.0,
                    top: 8.0,
                  ),
                  child: Column(
                    children: [
                      // Main navigation row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Home
                          Expanded(
                            flex: 4,
                            child: GestureDetector(
                              onTap: () {
                                // Always call onItemTapped, even if already selected
                                widget.onItemTapped(0);
                              },
                              // Make sure the gesture detector is always responsive
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppIcons.bottomBarHome(
                                    color:
                                        widget.selectedIndex == 0
                                            ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                            : Colors.black,
                                    isActive: widget.selectedIndex == 0,
                                  ),
                                  const SizedBox(height: 0),
                                  Text(
                                    'HOME',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.normal,
                                      color:
                                          widget.selectedIndex == 0
                                              ? Theme.of(
                                                context,
                                              ).colorScheme.primary
                                              : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Explore
                          Expanded(
                            flex: 4,
                            child: GestureDetector(
                              onTap: () {
                                widget.onItemTapped(1);
                              },
                              // Make sure the gesture detector is always responsive
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppIcons.bottomBarExplore(
                                    color: AppTheme.meaRed,
                                    isActive: widget.selectedIndex == 1,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'EXPLORE',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.normal,
                                      color:
                                          widget.selectedIndex == 1
                                              ? AppTheme.meaRed
                                              : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Empty space for the center button
                          Expanded(flex: 5, child: Container()),
                          // Services
                          Expanded(
                            flex: 4,
                            child: GestureDetector(
                              onTap: () {
                                widget.onItemTapped(3);
                              },
                              // Make sure the gesture detector is always responsive
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppIcons.bottomBarServices(
                                    color:
                                        widget.selectedIndex == 3
                                            ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                            : Colors.black,
                                    isActive: widget.selectedIndex == 3,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'SERVICES',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.normal,
                                      color:
                                          widget.selectedIndex == 3
                                              ? Theme.of(
                                                context,
                                              ).colorScheme.primary
                                              : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Account
                          Expanded(
                            flex: 4,
                            child: GestureDetector(
                              onTap: () {
                                widget.onItemTapped(4);
                              },
                              // Make sure the gesture detector is always responsive
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildProfileIcon(),
                                  const SizedBox(height: 8),
                                  Text(
                                    'ACCOUNT',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.normal,
                                      color:
                                          widget.selectedIndex == 4
                                              ? Theme.of(
                                                context,
                                              ).colorScheme.primary
                                              : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Small spacer at bottom
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
            ),
            // Center button (Offers) - Make it fully clickable while maintaining overflow
            Positioned(
              left: 0,
              right: 0,
              top: -25, // Position at the top of our taller container
              child: Center(
                child: Material(
                  color: Colors.transparent, // Important for touch events
                  child: InkWell(
                    // Using InkWell instead of GestureDetector for better touch response
                    borderRadius: BorderRadius.circular(
                      45,
                    ), // Match the circle radius
                    splashColor: Colors.transparent, // No splash effect
                    highlightColor: Colors.transparent, // No highlight effect
                    onTap: () {
                      widget.onItemTapped(2);
                    },
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: AppTheme.meaRed,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: AppIcons.bottomBarOffers(
                          color: AppTheme.meaYellow,
                          size: 35,
                          isActive: widget.selectedIndex == 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
