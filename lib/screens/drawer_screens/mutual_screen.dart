import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class MutualScreen extends StatelessWidget {
  const MutualScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'MUTUAL',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: Center(
        child: Text(
          'Mutual Screen',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
