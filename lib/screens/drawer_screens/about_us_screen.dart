import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/util/ui_helper.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:mea_mobile/widgets/full_width_banner.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const AboutUsContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'ABOUT US',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {
        // Use pushReplacementNamed to maintain navigation pattern
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child: getContent(),
    );
  }
}

class AboutUsContent extends StatefulWidget {
  const AboutUsContent({super.key});

  @override
  State<AboutUsContent> createState() => _AboutUsContentState();
}

class _AboutUsContentState extends State<AboutUsContent> {
  // Handle banner button presses
  void _handleBannerButtonPress(String buttonLink) {
    // Handle screen navigation with 'screen:' prefix
    if (buttonLink.startsWith('screen:')) {
      final screenName = buttonLink.substring(7); // Remove 'screen:' prefix

      // Navigate to the specified screen
      switch (screenName) {
        case 'about-us':
          Navigator.of(context).pushReplacementNamed('/about-us');
          break;
        case 'offers':
          Navigator.of(context).pushReplacementNamed('/offers');
          break;
        case 'services':
          Navigator.of(context).pushReplacementNamed('/services');
          break;
        // Add more screen cases as needed
        default:
          debugPrint('Unknown screen: $screenName');
      }
    }
    // Handle screen navigation with 'page:' prefix (alternative format)
    else if (buttonLink.startsWith('page:')) {
      final pageName = buttonLink.substring(5); // Remove 'page:' prefix

      // Convert page name to route path
      final routePath = '/$pageName';
      debugPrint('Navigating to route: $routePath');

      // Navigate to the specified page
      Navigator.of(context).pushReplacementNamed(routePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Full-width banner at the top with no rounded corners
          FullWidthBanner(
            locationSlug: 'about-us',
            height: 240,
            onButtonPressed: _handleBannerButtonPress,
          ),

          // Main content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Company overview section
                // _buildSectionTitle('Company Overview'),
                // _buildParagraph(
                //   'MEA Syndicate is a premier organization dedicated to providing exceptional services and offers to our members. '
                //   'Founded in 2020, we have grown to become a trusted name in the industry, serving thousands of satisfied members across the region.',
                // ),
                _buildParagraph(
                  'LCCA is a premier organization dedicated to providing exceptional services and offers to our members as well as the general public. '
                  'Founded in 2020, we have grown to become a trusted name in the industry, serving thousands of satisfied users across Lebanon.',
                ),
                const SizedBox(height: 24),

                // Image after company overview
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/mission.jpg',
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 24),

                // Mission section
                _buildSectionTitle('Our Mission'),
                _buildParagraph(
                  'Our mission is to deliver outstanding value to our members and the general public through exclusive offers, premium services, and innovative solutions. '
                  'We strive to exceed expectations and create meaningful experiences that enhance the lives of our members and the general public.',
                ),
                const SizedBox(height: 24),

                // Image after mission section
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/vision.jpg',
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 24),

                // Vision section
                _buildSectionTitle('Our Vision'),
                _buildParagraph(
                  'To be the leading membership organization known for excellence, innovation, and member satisfaction. '
                  'We aim to set new standards in the industry and continuously evolve to meet the changing needs of our members and the general public.',
                ),
                const SizedBox(height: 24),

                // Values section
                // _buildSectionTitle('Our Values'),
                // _buildValueItem(
                //   'Excellence',
                //   'We pursue excellence in everything we do.',
                // ),
                // _buildValueItem(
                //   'Integrity',
                //   'We operate with honesty and transparency.',
                // ),
                // _buildValueItem(
                //   'Innovation',
                //   'We embrace change and continuously improve.',
                // ),
                // _buildValueItem(
                //   'Member-Centric',
                //   'Our members are at the heart of all our decisions.',
                // ),
                const SizedBox(height: 40),

                // Social Media Banner
                const BlueInfoBanner(type: BannerType.social),

                SizedBox(height: UIHelper.calculateBottomPadding(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for building UI components
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: Colors.black87,
        height: 1.5,
      ),
    );
  }

  // Widget _buildValueItem(String title, String description) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Container(
  //           width: 24,
  //           height: 24,
  //           decoration: BoxDecoration(
  //             color: AppTheme.meaGreen,
  //             shape: BoxShape.circle,
  //           ),
  //           child: const Icon(Icons.check, color: Colors.white, size: 16),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 title,
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.w600,
  //                   color: Colors.black,
  //                 ),
  //               ),
  //               const SizedBox(height: 4),
  //               Text(
  //                 description,
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 14,
  //                   color: Colors.black87,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildContactInfo(String label, String value) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         SizedBox(
  //           width: 80,
  //           child: Text(
  //             label,
  //             style: GoogleFonts.poppins(
  //               fontSize: 16,
  //               fontWeight: FontWeight.w600,
  //               color: Colors.black,
  //             ),
  //           ),
  //         ),
  //         Expanded(
  //           child: Text(
  //             value,
  //             style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
