import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/screens/home_screen.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_icons.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // List of screens to display
  final List<Widget> _screens = [
    const HomeScreen(),
    const PlaceholderScreen(title: 'Explore'),
    const PlaceholderScreen(title: 'Offers'),
    const PlaceholderScreen(title: 'Services'),
    const PlaceholderScreen(title: 'Account'),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: SizedBox(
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
                          onTap: () => _onItemTapped(0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcons.bottomBarHome(
                                color:
                                    _selectedIndex == 0
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.black,
                                isActive: _selectedIndex == 0,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'HOME',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.normal,
                                  color:
                                      _selectedIndex == 0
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
                          onTap: () => _onItemTapped(1),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcons.bottomBarExplore(
                                color: AppTheme.meaRed,
                                isActive: _selectedIndex == 1,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'EXPLORE',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.normal,
                                  color:
                                      _selectedIndex == 1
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
                          onTap: () => _onItemTapped(3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcons.bottomBarServices(
                                color:
                                    _selectedIndex == 3
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.black,
                                isActive: _selectedIndex == 3,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'SERVICES',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.normal,
                                  color:
                                      _selectedIndex == 3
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
                          onTap: () => _onItemTapped(4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcons.bottomBarSettings(
                                color:
                                    _selectedIndex == 4
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.black,
                                isActive: _selectedIndex == 4,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'ACCOUNT',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.normal,
                                  color:
                                      _selectedIndex == 4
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
                onTap: () => _onItemTapped(2),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppTheme.meaRed,
                    shape: BoxShape.circle,
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.black.withOpacity(0.2),
                    //     blurRadius: 10,
                    //     offset: const Offset(0, 4),
                    //   ),
                    // ],
                  ),
                  child: Center(
                    child: AppIcons.bottomBarOffers(
                      color: AppTheme.meaYellow,
                      size: 50,
                      isActive: _selectedIndex == 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// A placeholder screen for tabs that aren't implemented yet
class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              '$title Screen',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            Text('Coming Soon', style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
