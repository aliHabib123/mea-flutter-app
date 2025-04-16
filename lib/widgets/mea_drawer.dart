import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';

/// A full-width drawer that opens when the burger menu icon is tapped.
///
/// This drawer contains navigation options and user information.
class MEADrawer extends StatelessWidget {
  /// The current user, if logged in.
  final UserModel? user;

  /// Callback when a menu item is tapped.
  final Function(String)? onMenuItemTap;

  /// Callback when the close button is tapped.
  final VoidCallback? onClose;

  const MEADrawer({super.key, this.user, this.onMenuItemTap, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 16.0,
      child: Container(
        width: MediaQuery.of(context).size.width, // Full width drawer
        color: Colors.white,
        child: Column(
          children: [
            // Drawer header with close button
            //_buildDrawerHeader(context),

            // Drawer menu items
            Expanded(
              child: SingleChildScrollView(
                child: Column(children: _buildMenuItems(context)),
              ),
            ),

            // Bottom section (e.g., WhatsApp group button)
            _buildBottomSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: AppTheme.meaRed,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // User info if logged in
          user != null
              ? Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: AppTheme.meaRed),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    user!.name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
              : Text(
                'Menu',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

          // Close button
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 28),
            onPressed: onClose ?? () => Navigator.of(context).pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            iconSize: 28,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    // Add a small padding at the top
    final List<Widget> widgets = [const SizedBox(height: 8)];

    // Placeholder menu items - these will be replaced with actual items later
    final menuItems = [
      'Special Offers',
      'Services',
      'Cabin Sales Box',
      'Personal Schedule',
      'Mutual Swap',
      'Request Form',
      'Voting',
      'Transport Complaint',
      'Complaint',
      'Insurance',
      'Events Calendar',
      'MECA',
      'Annual Leaves',
      'About Us',
      'Contact Us',
    ];

    // Add menu items to widgets list
    widgets.addAll(
      menuItems.map((item) {
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24.0,
            vertical: 4.0,
          ),
          dense: false,
          title: Text(
            item,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          onTap: () {
            if (onMenuItemTap != null) {
              onMenuItemTap!(item);
            }
            // Close the drawer
            if (onClose != null) {
              onClose!();
            } else {
              Navigator.of(context).pop();
            }
          },
        );
      }).toList(),
    );

    return widgets;
  }

  Widget _buildBottomSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: ElevatedButton.icon(
        icon: Icon(Icons.chat, color: Colors.white),
        label: Text(
          'JOIN OUR WHATSAPP GROUP',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        onPressed: () {
          // WhatsApp group join logic will be implemented later
        },
      ),
    );
  }
}
