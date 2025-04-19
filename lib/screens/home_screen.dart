import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_bottom_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_drawer.dart';
import 'package:mea_mobile/widgets/mea_secondary_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_top_navigation_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = true;
  int _selectedIndex = 0;
  bool _isMenuOpen = false; // Track if the sliding panel is open
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Animation controller for burger to X transition
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _loadUserData();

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

  Future<void> _loadUserData() async {
    final user = await _authService.getCurrentUser();
    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // If user taps the profile icon (usually index 4), show logout option
    if (index == 4) {
      _logout();
    }
  }

  void _handleSearch(String query) {
    // Placeholder for search functionality
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Searching for: $query')));
  }

  void _handleMenuItemTap(String menuItem) {
    // Placeholder for menu item tap handling
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Selected: $menuItem')));
  }

  Future<void> _logout() async {
    // Store the context before any async operations
    final currentContext = context;

    final shouldLogout =
        await showDialog<bool>(
          context: currentContext,
          builder:
              (dialogContext) => AlertDialog(
                title: Text(
                  'Logout',
                  style: GoogleFonts.playfairDisplay(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: Text(
                  'Are you sure you want to logout?',
                  style: GoogleFonts.poppins(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(color: Colors.grey.shade700),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaRed,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Logout', style: GoogleFonts.poppins()),
                  ),
                ],
              ),
        ) ??
        false;

    if (!shouldLogout || !mounted) return;

    // Show loading indicator
    setState(() {
      _isLoading = true;
    });

    // Show a loading overlay
    if (mounted) {
      showDialog(
        context: currentContext,
        barrierDismissible: false,
        builder: (dialogContext) {
          return const Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Center(
              child: SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(color: AppTheme.meaRed),
              ),
            ),
          );
        },
      );
    }

    try {
      // Logout from the server and clear local storage
      await _authService.logout();

      // After async operation, check if widget is still mounted
      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged out successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // After async operation, check if widget is still mounted
      if (!mounted) return;

      // Close loading dialog in case of error
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error logging out: $e')));
      return; // Exit early on error
    }

    // After async operation, check if widget is still mounted
    if (!mounted) return;

    // Close loading dialog
    Navigator.of(context).pop();

    // Navigate back to landing screen
    Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    // Use PreferredSize to customize the app bar height to include both navigation bars
    final topNavBar = MEATopNavigationBar(
      user: _user,
      showLogo: true,
      showNotification: true,
      showProfilePicture: true,
    );

    // We'll use a Stack with a sliding panel instead of a drawer

    return Scaffold(
      //extendBody: true, // Allow content to extend behind the bottom navigation bar
      key: _scaffoldKey,
      // Use only the top navigation bar in the app bar
      appBar: topNavBar,
      // Use a Stack to position the sliding panel and main content
      body: Stack(
        children: [
          // Main column with secondary nav bar and content
          Column(
            children: [
              // Secondary navigation bar
              MEASecondaryNavigationBar(
                isHomeScreen: true,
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
                    size: 40, // Increased icon size
                  ),
                ),
                onSearch: _handleSearch,
              ),
              // Main content
              Expanded(
                child:
                    _isLoading
                        ? const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.meaRed,
                          ),
                        )
                        : _buildUserContent(),
              ),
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
                  onMenuItemTap: (route) {
                    _handleMenuItemTap(route);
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
      // Body is handled above
      bottomNavigationBar: MEABottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildUserContent() {
    if (_user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Session expired. Please login again.',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed:
                  () => Navigator.of(context).pushReplacementNamed('/signin'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: const Text('Sign In'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${_user!.name}',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.meaRed,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You have successfully registered as a Cabin Crew member',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // User information card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Profile Information',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  _buildInfoRow('Staff Number', _user!.staffNumber ?? 'N/A'),
                  _buildInfoRow('Username', _user!.username ?? 'N/A'),
                  _buildInfoRow('Email', _user!.email),
                  _buildInfoRow('Mobile', _user!.mobile ?? 'N/A'),
                  _buildInfoRow('Address', _user!.address ?? 'N/A'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: GoogleFonts.poppins(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
