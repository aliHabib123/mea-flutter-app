import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'ABOUT US',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: Center(
        child: Text(
          'About Us Screen',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
