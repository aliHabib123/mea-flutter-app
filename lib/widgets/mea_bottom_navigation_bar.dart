import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_icons.dart';

class MEABottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const MEABottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90, // Taller container to accommodate the protruding button
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bottom part with white background (actual navigation bar)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 70, // Standard navigation bar height
              decoration: BoxDecoration(
                color: AppTheme.meaGrey,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              // Main navigation items
              child: Padding(
                padding: const EdgeInsets.only(
                  bottom: 8.0,
                  left: 16.0,
                  right: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Home
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        onTap: () => onItemTapped(0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIcons.bottomBarHome(
                              color:
                                  selectedIndex == 0
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.black,
                              isActive: selectedIndex == 0,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'HOME',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.normal,
                                color:
                                    selectedIndex == 0
                                        ? Theme.of(
                                          context,
                                        ).colorScheme.primary
                                        : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Explore
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        onTap: () => onItemTapped(1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIcons.bottomBarExplore(
                              color: AppTheme.meaRed,
                              isActive: selectedIndex == 1,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'EXPLORE',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.normal,
                                color:
                                    selectedIndex == 1
                                        ? AppTheme.meaRed
                                        : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Empty space for the center button
                    Expanded(flex: 5, child: Container()),
                    // Services
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        onTap: () => onItemTapped(3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIcons.bottomBarServices(
                              color:
                                  selectedIndex == 3
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.black,
                              isActive: selectedIndex == 3,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SERVICES',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.normal,
                                color:
                                    selectedIndex == 3
                                        ? Theme.of(
                                          context,
                                        ).colorScheme.primary
                                        : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Account
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        onTap: () => onItemTapped(4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIcons.bottomBarSettings(
                              color:
                                  selectedIndex == 4
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.black,
                              isActive: selectedIndex == 4,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ACCOUNT',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.normal,
                                color:
                                    selectedIndex == 4
                                        ? Theme.of(
                                          context,
                                        ).colorScheme.primary
                                        : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Center button (Offers)
          Positioned(
            left: 0,
            right: 0,
            top: -30,
            child: GestureDetector(
              onTap: () => onItemTapped(2),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppTheme.meaRed,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcons.bottomBarOffers(
                    color: AppTheme.meaYellow,
                    size: 50,
                    isActive: selectedIndex == 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
