import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mea_mobile/constants/app_constants.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/screens/account/my_mutuals_screen.dart';
import 'package:mea_mobile/screens/account/my_reservations_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/personal_schedule_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/profile_picture_helper.dart';
import 'package:qr_flutter/qr_flutter.dart';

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

  // Build QR code icon on the right side of user info
  Widget _buildQRCodeIcon() {
    return GestureDetector(
      onTap: () {
        _showQRCodeDialog();
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.meaGrey.withAlpha(50),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.qr_code, size: 40, color: AppTheme.meaRed),
      ),
    );
  }

  // Show QR code in a dialog
  void _showQRCodeDialog() {
    if (widget.user?.id == null) {
      // Show error if user ID is not available
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User ID not available')));
      return;
    }

    // Create QR code data with user ID and timestamp
    final qrData = jsonEncode({
      'userId': widget.user!.id,
      'timestamp': DateTime.now().toIso8601String(),
    });

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  const Text(
                    'My QR Code',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // QR Code
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.meaGrey),
                    ),
                    child: QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 200.0,
                      backgroundColor: Colors.white,
                      errorStateBuilder:
                          (context, error) => Center(
                            child: Text(
                              'Error generating QR code: ${error.toString()}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Caption
                  const Text(
                    'Scan this code for user verification',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  // Close button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaRed,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('CLOSE'),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildProfilePicture() {
    const String heroTag = 'account_profile_picture_hero';
    final double size = 80.0;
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
                child: ClipOval(
                  child: Image.file(
                    File(_localProfilePicturePath!),
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.person,
                        size: size * 0.6,
                        color: Colors.white,
                      );
                    },
                  ),
                ),
              )
              : (widget.user?.profilePictureUrl != null
                  ? Hero(
                    tag: heroTag,
                    child: ClipOval(
                      child: Image.network(
                        widget.user!.profilePictureUrl!,
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.person,
                            size: size * 0.6,
                            color: Colors.white,
                          );
                        },
                      ),
                    ),
                  )
                  : CircleAvatar(
                    radius: size / 2,
                    backgroundColor: AppTheme.meaGrey,
                    child: Icon(
                      Icons.person,
                      size: size * 0.6,
                      color: Colors.white,
                    ),
                  )),
    );
  }

  // Widget _buildProfilePictureErrorHandler(double size) {
  //   return Container(
  //     width: size,
  //     height: size,
  //     decoration: const BoxDecoration(shape: BoxShape.circle),
  //     child: ClipRRect(
  //       borderRadius: BorderRadius.circular(size / 2),
  //       child: Image.asset(
  //         'assets/images/placeholder_profile.png',
  //         fit: BoxFit.cover,
  //         errorBuilder: (context, error, stackTrace) {
  //           return Icon(Icons.person, size: size * 0.6, color: Colors.white);
  //         },
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Profile picture and user info in a row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile picture (left column)
                  _buildProfilePicture(),

                  const SizedBox(width: 16),

                  // User info (middle column)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // User name
                        Text(
                          widget.user?.name ?? 'User',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 4),

                        // User email
                        Text(
                          widget.user?.email ?? 'No email',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // QR Code (right column)
                  _buildQRCodeIcon(),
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

              // Only show My Sales Box and My Mutuals for specific user types
              if (_isValidUserTypeForFeatures())
                _buildAccountOption(
                  icon: Icons.shopping_bag,
                  title: 'My Sales Box',
                  onTap: () {
                    // Navigate to my sales box screen using the ShellScreen route
                    Navigator.of(context).pushReplacementNamed('/my-sales-box');
                  },
                ),

              if (_isValidUserTypeForFeatures())
                _buildAccountOption(
                  icon: Icons.people,
                  title: 'My Mutuals',
                  onTap: () {
                    // Navigate to my mutuals screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyMutualsScreen(),
                      ),
                    );
                  },
                ),

              if (_isValidUserTypeForFeatures())
                _buildAccountOption(
                  icon: Icons.calendar_month,
                  title: 'My Personal Schedules',
                  onTap: () {
                    // Navigate to personal schedule screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PersonalScheduleScreen(),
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

              const SizedBox(height: 50),

              // Delete Account text link
              Center(
                child: GestureDetector(
                  onTap: _showDeleteAccountConfirmation,
                  child: Text(
                    'Delete Account',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      // decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),

              // Add adaptive padding to ensure the delete button is visible above the navigation bar on all device sizes
              SizedBox(
                height:
                    MediaQuery.of(context).viewInsets.bottom > 0
                        ? 16
                        : MediaQuery.of(context).padding.bottom + 80,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Check if user type is valid for My Sales Box and My Mutuals features
  bool _isValidUserTypeForFeatures() {
    // If user is null, return false
    if (widget.user == null) {
      return false;
    }

    // Get user type value from the user model
    String? userTypeValue;

    // Try to get user type from userType object first
    if (widget.user!.userType != null) {
      userTypeValue = widget.user!.userType!.name.toLowerCase();
    }
    // Fall back to userTypeString if userType is not available
    else if (widget.user!.userTypeString.isNotEmpty) {
      userTypeValue = widget.user!.userTypeString.toLowerCase();
    }

    // If no user type, return false
    if (userTypeValue == null || userTypeValue.isEmpty) {
      return false;
    }

    // Check if the user type is in the list of valid user types from app_constants.dart
    // We're checking against the 'value' field, not the 'display' field
    return userTypeOptions.any(
      (option) =>
          option['value'] == userTypeValue ||
          (userTypeValue!.contains(' ') &&
              option['value'] == userTypeValue.replaceAll(' ', '-')),
    );
  }

  // Show confirmation dialog for account deletion
  Future<void> _showDeleteAccountConfirmation() async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
                // Make the dialog wider
                insetPadding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Warning icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(255, 0, 0, 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title
                      const Text(
                        'Delete Account',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Warning message
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(13),
                          borderRadius: BorderRadius.circular(0),
                          border: Border.all(color: Colors.red.withAlpha(77)),
                        ),
                        child: const Text(
                          'Are you sure you want to delete your account? This action is irreversible and will permanently delete all your data.',
                          style: TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                side: const BorderSide(color: Colors.grey),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('CANCEL'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('DELETE'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ) ??
        false;

    if (confirmed && mounted) {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        // Call the delete account API
        final result = await _authService.deleteAccount();

        // Close the loading dialog
        if (mounted) Navigator.of(context).pop();

        if (result['success']) {
          // Show success message and logout
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(result['message'])));
            // Call the onLogout callback to navigate to login screen
            widget.onLogout();
          }
        } else {
          // Show error message
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(result['message'])));
          }
        }
      } catch (e) {
        // Close the loading dialog
        if (mounted) Navigator.of(context).pop();

        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to delete account. Please try again.'),
            ),
          );
        }
      }
    }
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
      // Use a custom Row instead of ListTile for more height control
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ), // Reduced vertical padding
          child: Row(
            children: [
              Icon(
                icon,
                color: isDestructive ? AppTheme.meaRed : AppTheme.meaBlue,
                size: 20,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDestructive ? AppTheme.meaRed : Colors.black87,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
