import 'package:flutter/material.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/screens/account_screen.dart';
import 'package:mea_mobile/screens/cabin_crew_sales_screen.dart';
import 'package:mea_mobile/screens/home_screen.dart';
import 'package:mea_mobile/screens/offers_screen.dart';
import 'package:mea_mobile/screens/loyalty_points_screen.dart';
import 'package:mea_mobile/screens/services_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_bottom_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_drawer.dart';
import 'package:mea_mobile/widgets/mea_secondary_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_top_navigation_bar.dart';

// Import drawer screen components
import 'package:mea_mobile/screens/drawer_screens/about_us_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/annual_leaves_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/complaint_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/contact_us_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/events_reservation_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/insurance_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/media_screen.dart' as drawer;
import 'package:mea_mobile/screens/drawer_screens/mutual_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/personal_schedule_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/request_form_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/transport_complaint_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/voting_screen.dart';
import 'package:mea_mobile/screens/account/my_sales_box_screen.dart';

/// A shell screen that contains the persistent navigation elements and
/// switches content based on the current route.
class ShellScreen extends StatefulWidget {
  final String initialRoute;

  const ShellScreen({super.key, this.initialRoute = '/home'});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = true;
  int _selectedIndex = 0;
  bool _isMenuOpen = false;
  String _currentRoute = '/home';

  // Animation controller for burger to X transition
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Set current route from initial route
    _currentRoute = widget.initialRoute;

    // Check if we need to navigate to a specific tab based on route arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        // Check if initialTabIndex is provided
        if (args.containsKey('initialTabIndex')) {
          final tabIndex = args['initialTabIndex'] as int;
          _onBottomNavItemTapped(tabIndex);

          // If selectedOfferId is provided, pass it to the offers screen
          if (tabIndex == 2 && args.containsKey('selectedOfferId')) {
            // Handle selected offer ID if needed
            // This could be implemented later when needed
          }
        }
      }
    });

    // Load user data
    _loadUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final user = await _authService.getCurrentUser();
    if (mounted) {
      setState(() {
        _user = user;
        _isLoading = false;
      });
    }
  }

  void _onBottomNavItemTapped(int index) {
    debugPrint(
      'DEBUG: Bottom nav item tapped with index: $index, current selectedIndex: $_selectedIndex',
    );

    // Check if we're in a drawer screen (selectedIndex == -1) or if tapping the same tab
    bool isDrawerScreen = _selectedIndex == -1;
    bool isSameTab = _selectedIndex == index;

    // If we're in a drawer screen or tapping the same tab, navigate directly
    if (isDrawerScreen || isSameTab) {
      debugPrint(
        'DEBUG: In drawer screen or tapping same tab, navigating directly',
      );
      switch (index) {
        case 0:
          _navigateTo('/home');
          break;
        case 1:
          _navigateTo('/cabin-crew-sales');
          break;
        case 2:
          _navigateTo('/offers');
          break;
        case 3:
          _navigateTo('/services');
          break;
        case 4:
          _navigateTo('/account');
          break;
      }
      return;
    }

    // Otherwise, just update the selected index
    setState(() {
      _selectedIndex = index;
      debugPrint('DEBUG: Setting _selectedIndex to $index');

      // Close drawer if open for any tab selection
      if (_isMenuOpen) {
        _isMenuOpen = false;
        _animationController.reverse();
      }
    });
  }

  // Handle logout
  Future<void> _handleLogout() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const Center(
            child: CircularProgressIndicator(color: AppTheme.meaRed),
          ),
    );

    try {
      // Perform logout
      await _authService.logout();

      // After async operation, check if widget is still mounted
      if (!mounted) return;

      // Close loading dialog
      Navigator.of(context).pop();

      // Navigate back to landing screen
      Navigator.of(context).pushReplacementNamed('/');
    } catch (e) {
      // Handle logout error
      if (!mounted) return;

      // Close loading dialog
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error logging out: $e')));
    }
  }

  void _navigateTo(String route) {
    // First update the state
    setState(() {
      _currentRoute = route;
      _isMenuOpen = false;
      _animationController.reverse();

      // Reset selected index when navigating to a non-account screen
      // This ensures the account screen content doesn't remain visible
      if (route == '/home') {
        _selectedIndex = 0; // Home tab
        debugPrint('DEBUG: Setting selectedIndex to 0 for Home');
      } else if (route.contains('cabin-crew-sales')) {
        _selectedIndex = 1; // Explore tab
        debugPrint('DEBUG: Setting selectedIndex to 1 for Cabin Crew Sales');
      } else if (route.contains('offers')) {
        _selectedIndex = 2; // Offers tab
        debugPrint('DEBUG: Setting selectedIndex to 2 for Offers');
      } else if (route.contains('services')) {
        _selectedIndex = 3; // Services tab
        debugPrint('DEBUG: Setting selectedIndex to 3 for Services');
      } else if (route.contains('account')) {
        _selectedIndex = 4; // Account tab
        debugPrint('DEBUG: Setting selectedIndex to 4 for Account');
      } else {
        // For all other routes, reset to no bottom tab selected
        // This prevents the account screen from showing when it shouldn't
        _selectedIndex = -1;
        debugPrint(
          'DEBUG: Setting selectedIndex to -1 for drawer screen: $route',
        );
      }
    });

    // Then use pushReplacementNamed to navigate to the route
    // This prevents navigation stack buildup
    Navigator.of(context).pushReplacementNamed(route);
  }

  // Helper method to build drawer screen content without wrapping it in MEAScreenWrapper
  // This prevents duplicate navigation elements
  Widget _buildDrawerScreenContent(Widget screen) {
    // Check if the screen has a getContent static method
    if (screen is MutualScreen) {
      return MutualScreen.getContent();
    } else if (screen is PersonalScheduleScreen) {
      return PersonalScheduleScreen.getContent();
    } else if (screen is RequestFormScreen) {
      return RequestFormScreen.getContent();
    } else if (screen is VotingScreen) {
      return VotingScreen.getContent();
    } else if (screen is TransportComplaintScreen) {
      return TransportComplaintScreen.getContent();
    } else if (screen is ComplaintScreen) {
      return ComplaintScreen.getContent();
    } else if (screen is InsuranceScreen) {
      return InsuranceScreen.getContent();
    } else if (screen is EventsReservationScreen) {
      return EventsReservationScreen.getContent();
    } else if (screen is drawer.MediaScreen) {
      return drawer.MediaScreen.getContent();
    } else if (screen is AnnualLeavesScreen) {
      return AnnualLeavesScreen.getContent();
    } else if (screen is AboutUsScreen) {
      return AboutUsScreen.getContent();
    } else if (screen is ContactUsScreen) {
      return ContactUsScreen.getContent();
    } else if (screen is LoyaltyPointsScreen) {
      return LoyaltyPointsScreen.getContent();
    } else if (screen is MySalesBoxScreen) {
      return MySalesBoxScreen.getContent();
    } else {
      // For screens that don't have a getContent method yet, just return the screen with padding
      // In the future, we can update all drawer screens to have a getContent method
      return Padding(padding: const EdgeInsets.all(16.0), child: screen);
    }
  }

  String _getScreenTitle() {
    // Check if explore tab is selected
    if (_selectedIndex == 1) {
      return 'CREW SALES BOX';
    }

    // Check if offers tab is selected
    if (_selectedIndex == 2) {
      return 'SPECIAL OFFERS';
    }

    // Check if services tab is selected
    if (_selectedIndex == 3) {
      return 'SERVICES';
    }

    // Otherwise, get title based on route
    switch (_currentRoute) {
      case '/home':
        return '';
      case '/cabin-crew-sales':
        return 'CREW SALES BOX';
      case '/personal-schedule':
        return 'PERSONAL SCHEDULE';
      case '/mutual':
        return 'MUTUAL';
      case '/request-form':
        return 'REQUEST FORM';
      case '/voting':
        return 'VOTING';
      case '/transport-complaint':
        return 'TRANSPORT COMPLAINT';
      case '/complaint':
        return 'COMPLAINT';
      case '/insurance':
        return 'INSURANCE';
      case '/events-reservation':
        return 'EVENTS RESERVATION';
      case '/media':
        return 'MEDIA';
      case '/annual-leaves':
        return 'ANNUAL LEAVES';
      case '/about-us':
        return 'ABOUT US';
      case '/contact-us':
        return 'CONTACT US';
      case '/loyalty-points':
        return 'LOYALTY PTS.';
      case '/my-sales-box':
        return 'MY SALES BOX';
      default:
        return '';
    }
  }

  bool _isHomeScreen() {
    // Return false for cabin crew sales, offers and services tabs to show them as internal pages
    if (_selectedIndex == 1 || _selectedIndex == 2 || _selectedIndex == 3) {
      return false;
    }

    // Otherwise, check if current route is home
    return _currentRoute == '/home';
  }

  Widget _buildCurrentScreen() {
    // Check if a bottom nav tab is selected
    if (_selectedIndex == 1) {
      // Explore tab (Cabin Crew Sales)
      return const CrewSalesBoxScreen();
    } else if (_selectedIndex == 2) {
      // Offers tab
      return const OffersScreen();
    } else if (_selectedIndex == 3) {
      // Services tab
      return const ServicesScreen();
    } else if (_selectedIndex == 4) {
      // Account tab
      return AccountScreen(user: _user, onLogout: _handleLogout);
    }

    // Otherwise, show screen based on current route
    // Import screens as needed when implementing actual content
    // For now, we'll use placeholder content
    switch (_currentRoute) {
      case '/home':
        return _isLoading
            ? const Center(
              child: CircularProgressIndicator(color: AppTheme.meaRed),
            )
            : HomeScreen.getContent();
      case '/cabin-crew-sales':
        return CrewSalesBoxScreen.getContent();
      case '/personal-schedule':
        return _buildDrawerScreenContent(const PersonalScheduleScreen());
      case '/mutual':
        return _buildDrawerScreenContent(const MutualScreen());
      case '/request-form':
        return _buildDrawerScreenContent(const RequestFormScreen());
      case '/voting':
        return _buildDrawerScreenContent(const VotingScreen());
      case '/transport-complaint':
        return _buildDrawerScreenContent(const TransportComplaintScreen());
      case '/complaint':
        return _buildDrawerScreenContent(const ComplaintScreen());
      case '/insurance':
        return _buildDrawerScreenContent(const InsuranceScreen());
      case '/events-reservation':
        return _buildDrawerScreenContent(const EventsReservationScreen());
      case '/media':
        return _buildDrawerScreenContent(const drawer.MediaScreen());
      case '/annual-leaves':
        return _buildDrawerScreenContent(const AnnualLeavesScreen());
      case '/about-us':
        return _buildDrawerScreenContent(const AboutUsScreen());
      case '/contact-us':
        return _buildDrawerScreenContent(const ContactUsScreen());
      case '/loyalty-points':
        return _buildDrawerScreenContent(const LoyaltyPointsScreen());
      case '/my-sales-box':
        return _buildDrawerScreenContent(const MySalesBoxScreen());
      default:
        return const Center(child: Text('Screen not found'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> noBackNavigationRoutes = [
      '/home',
      '/mutual',
      '/personal-schedule',
      '/voting',
      '/transport-complaint',
      '/complaint',
      '/insurance',
      '/events-reservation',
      '/media',
      '/annual-leaves',
      '/about-us',
      '/contact-us',
      '/loyalty-points',
    ];

    // Check if current route is in the list of routes that should not allow back
    final bool allowBackNavigation =
        !noBackNavigationRoutes.contains(_currentRoute);
    return PopScope(
      canPop: allowBackNavigation,
      child: Scaffold(
        extendBody:
            true, // Allow content to extend behind the bottom navigation bar
        appBar: MEATopNavigationBar(
          user: _user,
          showLogo: true,
          showNotification: true,
          showProfilePicture: true,
        ),
        bottomNavigationBar: MEABottomNavigationBar(
          selectedIndex: _selectedIndex,
          onItemTapped: _onBottomNavItemTapped,
        ),
        body: Stack(
          children: [
            // Main column with secondary nav bar and content
            Column(
              children: [
                // Secondary navigation bar with title
                MEASecondaryNavigationBar(
                  title: _getScreenTitle(),
                  isHomeScreen: _isHomeScreen(),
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
                      color: AppTheme.meaRed,
                      size: 40, // Consistent large icon size for all screens
                    ),
                  ),
                  // Removed custom onSearch handler to use default search navigation
                ),

                // Main content
                Expanded(child: _buildCurrentScreen()),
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
                    user: _user,
                    onMenuItemTap: (title) {
                      // Handle menu item tap based on title
                      switch (title) {
                        case 'PERSONAL SCHEDULE':
                          _navigateTo('/personal-schedule');
                          break;
                        case 'MUTUAL':
                          _navigateTo('/mutual');
                          break;
                        case 'REQUEST FORM':
                          _navigateTo('/request-form');
                          break;
                        case 'VOTING':
                          _navigateTo('/voting');
                          break;
                        case 'TRANSPORT COMPLAINT':
                          _navigateTo('/transport-complaint');
                          break;
                        case 'COMPLAINT':
                          _navigateTo('/complaint');
                          break;
                        case 'INSURANCE':
                          _navigateTo('/insurance');
                          break;
                        case 'EVENTS RESERVATION':
                          _navigateTo('/events-reservation');
                          break;
                        case 'MEDIA':
                          _navigateTo('/media');
                          break;
                        case 'ANNUAL LEAVES':
                          _navigateTo('/annual-leaves');
                          break;
                        case 'ABOUT US':
                          _navigateTo('/about-us');
                          break;
                        case 'CONTACT US':
                          _navigateTo('/contact-us');
                          break;
                      }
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
      ),
    );
  }
}

// Content widgets for each screen
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Home Content'));
  }
}

class PersonalScheduleContent extends StatelessWidget {
  const PersonalScheduleContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Personal Schedule Content'));
  }
}

class MutualContent extends StatelessWidget {
  const MutualContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Mutual Content'));
  }
}

class RequestFormContent extends StatelessWidget {
  const RequestFormContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Request Form Content'));
  }
}

class VotingContent extends StatelessWidget {
  const VotingContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Voting Content'));
  }
}

class TransportComplaintContent extends StatelessWidget {
  const TransportComplaintContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Transport Complaint Content'));
  }
}

class ComplaintContent extends StatelessWidget {
  const ComplaintContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Complaint Content'));
  }
}

class InsuranceContent extends StatelessWidget {
  const InsuranceContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Insurance Content'));
  }
}

class EventsReservationContent extends StatelessWidget {
  const EventsReservationContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Events Reservation Content'));
  }
}

class MediaContent extends StatelessWidget {
  const MediaContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Media Content'));
  }
}

class AnnualLeavesContent extends StatelessWidget {
  const AnnualLeavesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Annual Leaves Content'));
  }
}

class AboutUsContent extends StatelessWidget {
  const AboutUsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('About Us Content'));
  }
}

class ContactUsContent extends StatelessWidget {
  const ContactUsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Contact Us Content'));
  }
}
