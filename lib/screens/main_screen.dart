import 'package:flutter/material.dart';
import 'package:mea_mobile/screens/home_screen.dart';
import 'package:mea_mobile/widgets/mea_bottom_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_top_navigation_bar.dart';

class MainScreen extends StatefulWidget {
  final bool showBottomBar;
  final bool showTopBar;
  final String screenTitle;
  final List<Widget>? topBarActions;
  final VoidCallback? onBackPressed;

  const MainScreen({
    super.key,
    this.showBottomBar = true,
    this.showTopBar = true,
    this.screenTitle = '',
    this.topBarActions,
    this.onBackPressed,
  });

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
      appBar: widget.showTopBar ? _buildTopNavigationBar() : null,
      body: _screens[_selectedIndex],
      bottomNavigationBar:
          widget.showBottomBar ? _buildBottomNavigationBar() : null,
    );
  }

  Widget _buildBottomNavigationBar() {
    return MEABottomNavigationBar(
      selectedIndex: _selectedIndex,
      onItemTapped: _onItemTapped,
    );
  }

  PreferredSizeWidget _buildTopNavigationBar() {
    return MEATopNavigationBar(
      title: widget.screenTitle,
      actions: widget.topBarActions,
      onBackPressed: widget.onBackPressed,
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
              color: Theme.of(context).colorScheme.primary.withAlpha(128),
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
