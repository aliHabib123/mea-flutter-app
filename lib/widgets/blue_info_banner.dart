import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/screens/loyalty_points_screen.dart';

enum BannerType { loyalty, social }

class BlueInfoBanner extends StatefulWidget {
  final BannerType type;

  // Social media links with default values
  final Map<String, String> socialLinks;
  final bool showButton;

  const BlueInfoBanner({
    super.key,
    required this.type,
    this.socialLinks = const {
      'facebook': 'https://www.facebook.com/MiddleEastAirlines.AirLiban',
      'twitter': 'https://x.com/MEAAIRLIBAN',
      'instagram': 'https://www.instagram.com/mea_airliban',
      'youtube': 'https://www.youtube.com/@MEA1945',
      'tiktok': 'https://www.tiktok.com/@middleeastairlines',
    },
    this.showButton = true,
  });

  @override
  State<BlueInfoBanner> createState() => _BlueInfoBannerState();
}

class _BlueInfoBannerState extends State<BlueInfoBanner> {
  int _loyaltyPoints = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLoyaltyPoints();
  }

  Future<void> _loadLoyaltyPoints() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_data');
      if (userJson != null) {
        final userMap = jsonDecode(userJson);
        setState(() {
          _loyaltyPoints = userMap['loyalty_points'] ?? 0;
          _loading = false;
        });
      } else {
        setState(() {
          _loyaltyPoints = 0;
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _loyaltyPoints = 0;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.type == BannerType.loyalty) {
      return Container(
        width: double.infinity,
        color: AppTheme.meaBlue,
        padding: const EdgeInsets.symmetric(vertical: 50.0, horizontal: 24.0),
        child: _buildLoyaltyContent(context),
      );
    } else {
      return Container(
        width: double.infinity,
        color: AppTheme.meaBlue,
        padding: const EdgeInsets.only(
          top: 40.0,
          bottom: 60.0,
          left: 24.0,
          right: 24.0,
        ),
        child: _buildSocialContent(),
      );
    }
  }

  Widget _buildLoyaltyContent(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Column 1: Loyalty icon
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Image.asset(
            'assets/icons/loyalty.png',
            width: 100,
            fit: BoxFit.contain,
          ),
        ),
        // Column 2: Text content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOU HAVE',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.normal,
                  color: Colors.white,
                ),
              ),
              Text(
                '$_loyaltyPoints Loyalty pts.',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              // if (widget.showButton)
              //   Transform.translate(
              //     offset: const Offset(0, 0), // Move up to reduce space
              //     child: TextButton(
              //       onPressed: () {
              //         Navigator.push(
              //           context,
              //           MaterialPageRoute(
              //             builder: (context) => const LoyaltyPointsScreen(),
              //           ),
              //         );
              //       },
              //       style: TextButton.styleFrom(
              //         padding: EdgeInsets.zero,
              //         minimumSize: Size.zero,
              //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              //       ),
              //       child: Text(
              //         'START COLLECTING POINTS',
              //         style: GoogleFonts.poppins(
              //           fontSize: 9,
              //           fontWeight: FontWeight.w600,
              //           color: Colors.white,
              //           decoration: TextDecoration.underline,
              //           decorationColor: Colors.white,
              //         ),
              //       ),
              //     ),
              //   ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'FOLLOW US',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Let\'s get Social',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),

        // Social media icons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialIcon(FontAwesomeIcons.facebook, 'facebook', 'Facebook'),
            const SizedBox(width: 12),
            _buildSocialIcon(FontAwesomeIcons.twitter, 'twitter', 'Twitter/X'),
            const SizedBox(width: 12),
            _buildSocialIcon(
              FontAwesomeIcons.instagram,
              'instagram',
              'Instagram',
            ),
            const SizedBox(width: 12),
            _buildSocialIcon(FontAwesomeIcons.youtube, 'youtube', 'YouTube'),
            const SizedBox(width: 12),
            _buildSocialIcon(FontAwesomeIcons.tiktok, 'tiktok', 'TikTok'),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String key, String platform) {
    return InkWell(
      onTap: () => _launchSocialMedia(key),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(child: FaIcon(icon, color: Colors.white, size: 20)),
      ),
    );
  }

  // Method to launch social media URLs
  Future<void> _launchSocialMedia(String platform) async {
    final url = widget.socialLinks[platform];
    if (url != null) {
      try {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          debugPrint('Could not launch $url');
        }
      } catch (e) {
        debugPrint('Error launching URL: $e');
      }
    }
  }
}
