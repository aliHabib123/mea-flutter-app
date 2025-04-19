import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class EventsReservationScreen extends StatelessWidget {
  const EventsReservationScreen({super.key});
  
  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return Center(
      child: Text(
        'Events Reservation Screen',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'EVENTS RESERVATION',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}
