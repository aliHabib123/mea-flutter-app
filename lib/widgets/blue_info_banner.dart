import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/screens/loyalty_points_screen.dart';

enum BannerType { loyalty, social }

class BlueInfoBanner extends StatelessWidget {
  final BannerType type;
  final int? loyaltyPoints;
  final VoidCallback? onStartCollectingPressed;
  final List<String>? socialLinks;
  final bool showButton;

  const BlueInfoBanner({
    super.key,
    required this.type,
    this.loyaltyPoints,
    this.onStartCollectingPressed,
    this.socialLinks,
    this.showButton = true,
  }) : assert(
         (type == BannerType.loyalty && loyaltyPoints != null) ||
             (type == BannerType.social),
         'Loyalty points must be provided for loyalty banner type',
       );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.meaBlue,
      padding: const EdgeInsets.symmetric(vertical: 50.0, horizontal: 24.0),
      child:
          type == BannerType.loyalty
              ? _buildLoyaltyContent(context)
              : _buildSocialContent(),
    );
  }

  Widget _buildLoyaltyContent(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Column 1: Loyalty icon
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Image.asset(
            'assets/icons/loyalty.png',
            width: 100,
            // height: 80,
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
                '$loyaltyPoints Loyalty pts.',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              if (showButton)
                Transform.translate(
                  offset: const Offset(0, 0), // Move up to reduce space
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoyaltyPointsScreen(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'START COLLECTING POINTS',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
                  ),
                ),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialIcon(Icons.facebook, 'Facebook'),
            const SizedBox(width: 12),
            _buildSocialIcon(Icons.webhook, 'Twitter/X'),
            const SizedBox(width: 12),
            _buildSocialIcon(Icons.camera_alt, 'Instagram'),
            const SizedBox(width: 12),
            _buildSocialIcon(Icons.play_circle_filled, 'YouTube'),
            const SizedBox(width: 12),
            _buildSocialIcon(Icons.music_note, 'TikTok'),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String platform) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Center(child: Icon(icon, color: Colors.white, size: 20)),
    );
  }
}
