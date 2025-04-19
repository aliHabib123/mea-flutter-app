import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class AccountScreen extends StatefulWidget {
  final UserModel? user;
  final Function() onLogout;

  const AccountScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();
  String? _localProfilePicturePath;

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
  }

  Future<void> _loadProfilePicture() async {
    final path = await _authService.getProfilePicturePath();
    if (path != null && mounted) {
      setState(() {
        _localProfilePicturePath = path;
      });
    }
  }

  Widget _buildProfilePicture() {
    final double size = 120.0;
    
    // First try to use local profile picture if available
    if (_localProfilePicturePath != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: AppTheme.meaGrey,
        backgroundImage: FileImage(File(_localProfilePicturePath!)),
        child: _buildProfilePictureErrorHandler(size),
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
      child: Icon(
        Icons.person,
        size: size * 0.6,
        color: Colors.white,
      ),
    );
  }

  Widget _buildProfilePictureErrorHandler(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.asset(
          'assets/images/placeholder_profile.png',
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
            
            // Profile picture
            _buildProfilePicture(),
            
            const SizedBox(height: 16),
            
            // User name
            Text(
              widget.user?.name ?? 'User',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            // User email
            Text(
              widget.user?.email ?? 'No email',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Account options
            _buildAccountOption(
              icon: Icons.person,
              title: 'View Profile Information',
              onTap: () {
                // Navigate to profile details screen
                // For now, just show a dialog with user info
                _showProfileInfoDialog();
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
            color: Colors.black.withValues(red: 0, green: 0, blue: 0, alpha: 0.05),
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
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showProfileInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileInfoItem('Name', widget.user?.name ?? 'N/A'),
            _buildProfileInfoItem('Email', widget.user?.email ?? 'N/A'),
            _buildProfileInfoItem('Phone', widget.user?.mobile ?? 'N/A'),
            _buildProfileInfoItem('Staff Number', widget.user?.staffNumber ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
