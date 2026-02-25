import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/constants/app_constants.dart';
import 'package:mea_mobile/screens/account/my_sales_box_screen.dart';
import 'package:mea_mobile/screens/announcements_screen.dart';
import 'package:mea_mobile/services/notification_service.dart';
// ShellScreen import removed as it's no longer used
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mea_mobile/widgets/full_width_banner.dart';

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

  // Helper method to launch WhatsApp group without BuildContext usage across async gaps
  void _launchWhatsAppGroup(BuildContext context) {
    const url = 'https://chat.whatsapp.com/GCvWAdf1s1ADN4sJGFmOlI';

    // Get the ScaffoldMessenger before any async operations
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // Use a separate async function to handle the URL launching
    _handleUrlLaunch(url, scaffoldMessenger);
  }

  // This method handles the async operations without using BuildContext
  Future<void> _handleUrlLaunch(
    String url,
    ScaffoldMessengerState scaffoldMessenger,
  ) async {
    try {
      final uri = Uri.parse(url);
      final canLaunch = await canLaunchUrl(uri);
      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Show error message using the captured ScaffoldMessengerState
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Could not launch WhatsApp')),
        );
      }
    } catch (e) {
      // Show error message using the captured ScaffoldMessengerState
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final NotificationService _notificationService = NotificationService();
    // Check if there are any notifications (read or unread)
    final hasNotifications = _notificationService.getNotifications().isNotEmpty;
    // If there are notifications, use grey; if none, use red
    final Color announcementsButtonColor =
        hasNotifications ? Colors.grey : AppTheme.meaRed;
    return Material(
      elevation: 16.0,
      child: Container(
        width: MediaQuery.of(context).size.width, // Full width drawer
        color: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 0.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dynamic banner at the top
              FullWidthBanner(
                locationSlug: 'burger-menu',
                height: 170,
                showDots: true,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                autoPlayAnimationDuration: const Duration(milliseconds: 1000),
              ),

              // Microphone button for announcements
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.campaign,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: Text(
                      'ANNOUNCEMENTS',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: announcementsButtonColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 12.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close the drawer

                      // Navigate to the announcements screen
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AnnouncementsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Drawer menu items
              ..._buildMenuItems(context),

              // Add some space before the WhatsApp button
              const SizedBox(height: 24),

              // Bottom section (e.g., WhatsApp group button)
              _buildBottomSection(context),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    // Menu items with their icons, sizes, and target routes
    final allMenuItems = [
      {
        'title': 'PERSONAL SCHEDULE',
        'icon': 'calendar.png',
        'size': 40.0,
        'route': '/personal-schedule',
        'access_key': 'personal-schedule',
      },
      {
        'title': 'MUTUAL PLATFORM',
        'icon': 'mutual.png',
        'size': 40.0,
        'route': '/mutual',
        'access_key': 'mutual',
      },
      {
        'title': 'MUTUAL',
        'icon': 'mutual-new.png',
        'size': 40.0,
        'route': '/mutual-external', // Add a route for consistency
        'access_key': 'mutual-external',
      },
      {
        'title': 'REQUEST FORM',
        'icon': 'draw.png',
        'size': 40.0,
        'route': '/request-form',
        'access_key': 'request-form',
      },
      {
        'title': 'VOTING',
        'icon': 'vote.png',
        'size': 50.0,
        'route': '/voting',
        'access_key': 'voting',
      },
      {
        'title': 'TRANSPORT COMPLAINT',
        'icon': 'transport-complaint.png',
        'size': 36.0,
        'route': '/transport-complaint',
        'access_key': 'transport-complaint',
      },
      {
        'title': 'CANDIDATE REQUEST',
        'icon': 'complaint.png',
        'size': 40.0,
        'route': '/complaint',
        'access_key': 'complaint',
      },
      {
        'title': 'INSURANCE',
        'icon': 'insurance.png',
        'size': 40.0,
        'route': '/insurance',
        'access_key': 'insurance',
      },
      {
        'title': 'EVENTS RESERVATION',
        'icon': 'events-reservation.png',
        'size': 38.0,
        'route': '/events-reservation',
        'access_key': 'events-reservation',
      },
      {
        'title': 'MEDIA',
        'icon': 'news.png',
        'size': 40.0,
        'route': '/media',
        'access_key': 'media',
      },
      {
        'title': 'ANNUAL LEAVES',
        'icon': 'annual-leaves.png',
        'size': 40.0,
        'route': '/annual-leaves',
        'access_key': 'annual-leaves',
      },
      {
        'title': 'ABOUT US',
        'icon': 'about-us.png',
        'size': 60.0,
        'route': '/about-us',
        'access_key': 'about-us',
      },
      {
        'title': 'CONTACT US',
        'icon': 'contact-us.png',
        'size': 50.0,
        'route': '/contact-us',
        'access_key': 'contact-us',
      },
    ];

    // Filter menu items based on user's canAccess permissions
    final List<Map<String, dynamic>> menuItems = [];

    if (user != null && user!.canAccess.isNotEmpty) {
      // Only show menu items that the user has access to
      for (final item in allMenuItems) {
        final String accessKey = item['access_key'] as String;
        if (user!.canAccess.contains(accessKey)) {
          menuItems.add(item);
        }
      }

      // Log which menu items are accessible
      debugPrint(
        'Showing ${menuItems.length} menu items out of ${allMenuItems.length}',
      );
    } else {
      // If no user or no canAccess data, show all menu items
      menuItems.addAll(allMenuItems);
      debugPrint('No access restrictions found, showing all menu items');
    }

    // Calculate number of rows needed (3 items per row)
    final int rowCount = (menuItems.length / 3).ceil();
    final List<Widget> rows = [];

    // Add a small padding at the top
    // rows.add(const SizedBox(height: 12));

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
                child: _buildMenuItem(context, menuItems[index]),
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

  Widget _buildMenuItem(BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () async {
        // Close the drawer first
        if (onClose != null) {
          onClose!();
        }

        // Log which menu item was clicked for debugging
        debugPrint('Drawer item clicked: ${item['title']}');

        // This block is no longer needed as we handle each external link with a specific case
        // if (item['is_external_link'] == true && item['url'] != null) {
        //   final url = Uri.parse(item['url']);
        //   if (await canLaunchUrl(url)) {
        //     await launchUrl(url, mode: LaunchMode.externalApplication);
        //   } else {
        //     debugPrint('Could not launch ${item['url']}');
        //   }
        //   return;
        // }

        // Special case: Open MEA request form in browser
        if (item['access_key'] == 'request-form') {
          final url = Uri.parse(kMeaRequestFormUrl);
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } else {
            debugPrint('Could not launch $kMeaRequestFormUrl');
          }
          return;
        }

        // Special case: Open MEA mutual external link in browser
        if (item['access_key'] == 'mutual-external') {
          final url = Uri.parse(kMutualUrl);
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } else {
            debugPrint('Could not launch $kMutualUrl');
          }
          return;
        }

        // Navigate directly using pushReplacementNamed to prevent stack buildup
        if (item.containsKey('route')) {
          debugPrint('Navigating directly to: ${item['route']}');
          Navigator.of(context).pushReplacementNamed(item['route']);
        }

        // Also notify parent about the menu item tap for backward compatibility
        if (onMenuItemTap != null) {
          onMenuItemTap!(item['title']);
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
                    'assets/icons/${item['icon']}',
                    width: item['size'],
                    height: item['size'],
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
                item['title'],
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
          child: Row(
            children: [
              // Cabin Crew Sales button
              Expanded(
                flex: 2, // Smaller flex compared to WhatsApp button
                child: SizedBox(
                  height: 48, // Fixed height for both buttons
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close the drawer

                      // Navigate to the MySalesBoxScreen
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MySalesBoxScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaBlue,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12.0,
                        horizontal: 6.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: Text(
                      'MY SALES BOX',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8.0), // Spacing between buttons
              // WhatsApp button
              if (user?.staffNumber != null && user!.staffNumber!.isNotEmpty)
                Expanded(
                  flex: 3, // Larger flex compared to Cabin Crew button
                  child: SizedBox(
                    height: 48, // Fixed height for both buttons
                    child: ElevatedButton.icon(
                      icon: Image.asset(
                        'assets/icons/whatsapp.png',
                        width: 24,
                        height: 24,
                        color: Colors.white,
                      ),
                      label: Text(
                        'JOIN WHATSAPP',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF33A93E),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 12.0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      onPressed: () {
                        // Launch WhatsApp group without using context after async gap
                        _launchWhatsAppGroup(context);
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
