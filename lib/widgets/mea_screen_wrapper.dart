import 'package:flutter/material.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_bottom_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_drawer.dart';
import 'package:mea_mobile/widgets/mea_secondary_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_top_navigation_bar.dart';

/// A wrapper widget that provides a consistent layout for all screens in the app.
///
/// This wrapper handles the top navigation bar, secondary navigation bar,
/// bottom navigation bar, and the sliding panel drawer. It also manages the
/// animation for the burger-to-X transition.
class MEAScreenWrapper extends StatefulWidget {
  final bool useSecondaryTheme;

  /// The title to display in the secondary navigation bar.
  final String title;

  /// The content to display in the main area of the screen.
  final Widget child;

  /// Whether this is the home screen.
  final bool isHomeScreen;

  /// The index of the selected bottom navigation bar item.
  final int selectedIndex;

  /// Callback when a bottom navigation bar item is tapped.
  final Function(int)? onBottomNavItemTapped;

  /// The current user, if logged in.
  final UserModel? user;

  /// Callback when the search field is submitted.
  final Function(String)? onSearch;

  final Widget? floatingActionButton;

  const MEAScreenWrapper({
    this.useSecondaryTheme = false,
    super.key,
    required this.title,
    required this.child,
    this.isHomeScreen = false,
    this.selectedIndex = 0,
    this.onBottomNavItemTapped,
    this.user,
    this.onSearch,
    this.floatingActionButton,
  });

  @override
  State<MEAScreenWrapper> createState() => _MEAScreenWrapperState();
}

class _MEAScreenWrapperState extends State<MEAScreenWrapper>
    with SingleTickerProviderStateMixin {
  bool _isMenuOpen = false;

  // Animation controller for burger to X transition
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    //print('DEBUG: MEAScreenWrapper initialized with selectedIndex: ${widget.selectedIndex}');

    // Initialize animation controller for burger to X transition
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // Prevent keyboard from causing overflow
      extendBody:
          true, // Allow content to extend behind the bottom navigation bar
      appBar: MEATopNavigationBar(
        user: widget.user,
        showLogo: true,
        showNotification: true,
        showProfilePicture: true,
      ),
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: MEABottomNavigationBar(
        selectedIndex: widget.selectedIndex,
        onItemTapped: widget.onBottomNavItemTapped ?? (index) {},
      ),
      body: Stack(
        children: [
          // Main column with secondary nav bar and content
          Column(
            children: [
              // Secondary navigation bar with title
              MEASecondaryNavigationBar(
                title: widget.title,
                isHomeScreen: widget.isHomeScreen,
                onMenuTap: () {
                  // Toggle sliding panel and animate burger icon
                  setState(() {
                    _isMenuOpen = !_isMenuOpen;
                    if (_isMenuOpen) {
                      _animationController.forward();
                    } else {
                      _animationController.reverse();
                    }
                  });
                },
                menuIcon: Center(
                  child: AnimatedIcon(
                    icon: AnimatedIcons.menu_close,
                    progress: _animationController,
                    color:
                        widget.useSecondaryTheme
                            ? Colors.white
                            : AppTheme.meaRed,
                    size: 40, // Consistent large icon size for all screens
                  ),
                ),
                onSearch: widget.onSearch,
                useSecondaryTheme: widget.useSecondaryTheme,
              ),

              // Main content
              Expanded(child: widget.child),
            ],
          ),

          // Sliding panel (custom drawer)
          if (_isMenuOpen)
            Positioned(
              // Position exactly below the secondary navigation bar
              top: 52, // Height of secondary nav bar
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                // Capture taps outside menu items to close the panel
                onTap: () {
                  setState(() {
                    _isMenuOpen = false;
                    _animationController.reverse();
                  });
                },
                child: MEADrawer(
                  user: widget.user,
                  onMenuItemTap: (route) {
                    setState(() {
                      _isMenuOpen = false;
                      _animationController.reverse();
                    });
                  },
                  onClose: () {
                    setState(() {
                      _isMenuOpen = false;
                      _animationController.reverse();
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
