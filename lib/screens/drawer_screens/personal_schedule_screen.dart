import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class PersonalScheduleScreen extends StatelessWidget {
  const PersonalScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'PERSONAL SCHEDULE',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: Center(
        child: Text(
          'Personal Schedule Screen',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
