import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';

/// A reusable footer component for internal screens
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.black.withValues(red: 0, green: 0, blue: 0, alpha: 0.8),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Footer navigation links
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildFooterItem(
                icon: Icons.home,
                label: 'Home',
                onTap: () {
                  Navigator.of(context).pushReplacementNamed('/home');
                },
                isActive: true,
              ),
              _buildFooterItem(
                icon: Icons.event,
                label: 'Events',
                onTap: () {
                  // Navigate to events page when implemented
                },
              ),
              _buildFooterItem(
                icon: Icons.notifications,
                label: 'Notifications',
                onTap: () {
                  // Navigate to notifications page when implemented
                },
              ),
              _buildFooterItem(
                icon: Icons.person,
                label: 'Profile',
                onTap: () {
                  // Navigate to profile page when implemented
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Copyright text
          Text(
            '© ${DateTime.now().year} Middle East Airlines. All rights reserved.',
            style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFooterItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppTheme.meaRed : Colors.white,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isActive ? AppTheme.meaRed : Colors.white,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
