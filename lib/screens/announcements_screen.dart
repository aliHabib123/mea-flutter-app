import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';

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
    return Container(
      color: const Color(0xFFEBEBEB),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 170,
            child: Image.asset(
              'assets/images/banner-test.webp',
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 0),
              itemCount: 5, // static list of 5 for now
              itemBuilder:
                  (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFF000000),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 16),
                            child: Icon(
                              Icons.campaign,
                              color: AppTheme.meaRed,
                              size: 32,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'We have listed a new restaurant with a 20% discount',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
          const SizedBox(height: 140),
        ],
      ),
    );
  }
}
