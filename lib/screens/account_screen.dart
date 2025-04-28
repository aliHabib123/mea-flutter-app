import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/screens/account/my_reservations_screen.dart';
import 'package:mea_mobile/screens/account/my_sales_box_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class AccountScreen extends StatefulWidget {
  final UserModel? user;
  final Function() onLogout;

  const AccountScreen({super.key, required this.user, required this.onLogout});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();
  String? _localProfilePicturePath;
  DateTime _lastRefreshTime = DateTime.now();
  StreamSubscription? _profilePictureSubscription;

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();

    // Listen for profile picture updates
    _profilePictureSubscription = AuthService.onProfilePictureRefreshed.listen((
      path,
    ) {
      debugPrint(
        'ACCOUNT SCREEN: Received profile picture update notification: $path',
      );
      if (mounted) {
        setState(() {
          _localProfilePicturePath = path;
        });
      }
    });
  }

  @override
  void didUpdateWidget(AccountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check if we should refresh the profile picture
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
      await _loadProfilePicture();
    }
  }

  Future<void> _loadProfilePicture() async {
    debugPrint('ACCOUNT SCREEN: Loading profile picture');
    final path = await _authService.getProfilePicturePath();
    if (path != null && mounted) {
      debugPrint('ACCOUNT SCREEN: Found profile picture at $path');
      setState(() {
        _localProfilePicturePath = path;
      });
    } else {
      debugPrint(
        'ACCOUNT SCREEN: No profile picture found or widget unmounted',
      );
    }
  }

  Widget _buildProfilePicture() {
    final double size = 80.0;

    // First try to use local profile picture if available
    if (_localProfilePicturePath != null) {
      // Use a Container with Image instead of CircleAvatar to have more control
      return Container(
        width: size,
        height: size,
        // Add a key based on the path to force rebuild when the path changes
        key: ValueKey('profile_picture_$_localProfilePicturePath'),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.meaGrey,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.file(
          File(_localProfilePicturePath!),
          fit: BoxFit.cover,
          // Disable caching to ensure we always load the latest image
          cacheWidth: null,
          cacheHeight: null,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('ACCOUNT SCREEN: Error loading profile picture: $error');
            return Icon(Icons.person, size: size * 0.6, color: Colors.white);
          },
        ),
      );
    }

    // If no local picture, try to use the URL from user model
    if (widget.user?.profilePictureUrl != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: AppTheme.meaGrey,
        backgroundImage: NetworkImage(widget.user!.profilePictureUrl!),
        child: _buildProfilePictureErrorHandler(size),
      );
    }

    // Fallback to placeholder
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppTheme.meaGrey,
      child: Icon(Icons.person, size: size * 0.6, color: Colors.white),
    );
  }

  Widget _buildProfilePictureErrorHandler(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.asset(
          'assets/images/placeholder_profile.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.person, size: size * 0.6, color: Colors.white);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),

            // Profile picture and user info in a row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile picture (left column)
                _buildProfilePicture(),
                
                const SizedBox(width: 16),
                
                // User info (right column)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // User name
                      Text(
                        widget.user?.name ?? 'User',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // User email
                      Text(
                        widget.user?.email ?? 'No email',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Account options
            _buildAccountOption(
              icon: Icons.person,
              title: 'Edit Profile',
              onTap: () {
                // Navigate to edit profile screen
                Navigator.pushNamed(context, '/edit-profile');
              },
            ),

            _buildAccountOption(
              icon: Icons.calendar_today,
              title: 'My Reservations',
              onTap: () {
                // Navigate to my reservations screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyReservationsScreen(),
                  ),
                );
              },
            ),

            _buildAccountOption(
              icon: Icons.shopping_bag,
              title: 'My Sales Box',
              onTap: () {
                // Navigate to my sales box screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MySalesBoxScreen(),
                  ),
                );
              },
            ),

            _buildAccountOption(
              icon: Icons.logout,
              title: 'Logout',
              onTap: widget.onLogout,
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              red: 0,
              green: 0,
              blue: 0,
              alpha: 0.05,
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? AppTheme.meaRed : AppTheme.meaBlue,
          size: 28,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isDestructive ? AppTheme.meaRed : Colors.black87,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
