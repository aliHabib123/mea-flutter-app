import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  // Static method to get just the content without the wrapper
  static Widget getContent() {
    return const AnnouncementsContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      useSecondaryTheme: true,
      title: 'ANNOUNCEMENTS',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {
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

class AnnouncementsContent extends StatelessWidget {
  const AnnouncementsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No announcements yet.',
        style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey),
      ),
    );
  }
}
