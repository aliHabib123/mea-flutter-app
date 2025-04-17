import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/user_model.dart';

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 0.0),
          child: Column(
            children: [
              // Drawer menu items
              ..._buildMenuItems(context),

              // Add some space before the WhatsApp button
              const SizedBox(height: 24),

              // Bottom section (e.g., WhatsApp group button)
              _buildBottomSection(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    // Placeholder menu items - these will be replaced with actual items later
    final menuItems = [
      {'title': 'PERSONAL SCHEDULE', 'icon': 'calendar.png', 'size': 40.0},
      {'title': 'MUTUAL', 'icon': 'mutual.png', 'size': 40.0},
      {'title': 'REQUEST FORM', 'icon': 'draw.png', 'size': 40.0},
      {'title': 'VOTING', 'icon': 'vote.png', 'size': 50.0},
      {
        'title': 'TRANSPORT COMPLAINT',
        'icon': 'transport-complaint.png',
        'size': 36.0,
      },
      {'title': 'COMPLAINT', 'icon': 'complaint.png', 'size': 40.0},
      {'title': 'INSURANCE', 'icon': 'insurance.png', 'size': 40.0},
      {
        'title': 'EVENTS RESERVATION',
        'icon': 'events-reservation.png',
        'size': 38.0,
      },
      {'title': 'MEDIA', 'icon': 'news.png', 'size': 40.0},
      {'title': 'ANNUAL LEAVES', 'icon': 'annual-leaves.png', 'size': 40.0},
      {'title': 'ABOUT US', 'icon': 'about-us.png', 'size': 60.0},
      {'title': 'CONTACT US', 'icon': 'contact-us.png', 'size': 50.0},
    ];

    // Calculate number of rows needed (3 items per row)
    final int rowCount = (menuItems.length / 3).ceil();
    final List<Widget> rows = [];

    // Add a small padding at the top
    rows.add(const SizedBox(height: 12));

    // Create rows with 3 items each
    for (int i = 0; i < rowCount; i++) {
      final List<Widget> rowItems = [];

      // Add up to 3 items in this row
      for (int j = 0; j < 3; j++) {
        final int index = i * 3 + j;
        if (index < menuItems.length) {
          rowItems.add(
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: _buildMenuItem(
                  context,
                  menuItems[index]['title'] as String,
                  menuItems[index]['icon'] as String,
                  menuItems[index]['size'] as double,
                ),
              ),
            ),
          );
        } else {
          // Add empty space if we don't have enough items to fill the row
          rowItems.add(Expanded(child: Container()));
        }
      }

      // Add this row to our list of rows
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: rowItems,
          ),
        ),
      );
    }

    return rows;
  }

  Widget _buildMenuItem(
    BuildContext context,
    String title,
    String iconName,
    double iconSize,
  ) {
    return GestureDetector(
      onTap: () {
        if (onMenuItemTap != null) {
          onMenuItemTap!(title);
        }
        // Close the drawer
        if (onClose != null) {
          onClose!();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Square container with gradient background
          LayoutBuilder(
            builder: (context, constraints) {
              // Calculate the available width for the square
              final availableWidth = constraints.maxWidth;

              return Container(
                width:
                    availableWidth * 0.7, // Reduce width to create more spacing
                height:
                    availableWidth *
                    0.7, // Same as width to ensure square shape
                margin: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.0),
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: [0.1, 1.0], // Start gradient at 10% from bottom
                    colors: [
                      Color(0xFF98BBE4), // Light blue at bottom
                      Color(0xFF223263), // Dark blue at top
                    ],
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/$iconName',
                    width: iconSize,
                    height: iconSize,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),

          // Text below the image
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 0.0),
            height: 30, // Fixed height for text container
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Center(
            child: ElevatedButton.icon(
              icon: Image.asset(
                'assets/icons/whatsapp.png',
                width: 24,
                height: 24,
                color: Colors.white,
              ),
              label: Text(
                'JOIN OUR WHATSAPP GROUP',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF33A93E),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 12.0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onPressed: () {
                // WhatsApp group join logic will be implemented later
              },
            ),
          ),
        ),
        // Add spacer at the bottom
        const SizedBox(height: 40),
      ],
    );
  }
}
