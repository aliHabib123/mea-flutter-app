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
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Required for more than 3 items
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.black,
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        items: [
          BottomNavigationBarItem(
            icon: AppIcons.bottomBarHome(
              color: Colors.black,
              isActive: false,
            ),
            activeIcon: AppIcons.bottomBarHome(
              color: Theme.of(context).colorScheme.primary,
              isActive: true,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: AppIcons.bottomBarExplore(
              color: AppTheme.meaRed,
              isActive: false,
            ),
            activeIcon: AppIcons.bottomBarExplore(
              color: AppTheme.meaRed,
              isActive: true,
            ),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: AppIcons.bottomBarOffers(
              color: Colors.black,
              isActive: false,
            ),
            activeIcon: AppIcons.bottomBarOffers(
              color: Theme.of(context).colorScheme.primary,
              isActive: true,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: AppIcons.bottomBarServices(
              color: Colors.black,
              isActive: false,
            ),
            activeIcon: AppIcons.bottomBarServices(
              color: Theme.of(context).colorScheme.primary,
              isActive: true,
            ),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: AppIcons.bottomBarSettings(
              color: Colors.black,
              isActive: false,
            ),
            activeIcon: AppIcons.bottomBarSettings(
              color: Theme.of(context).colorScheme.primary,
              isActive: true,
            ),
            label: 'Account',
          ),
        ],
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
