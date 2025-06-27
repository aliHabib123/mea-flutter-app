import 'package:flutter/material.dart';
import 'package:mea_mobile/models/vendor_model.dart';
import 'package:mea_mobile/screens/qr_scanner_screen.dart';
import 'package:mea_mobile/screens/vendor/vendor_visits_screen.dart';
import 'package:mea_mobile/services/auth/vendor_auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';

class VendorHomeScreen extends StatefulWidget {
  const VendorHomeScreen({super.key});

  @override
  State<VendorHomeScreen> createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends State<VendorHomeScreen> {
  final VendorAuthService _vendorAuthService = VendorAuthService();
  VendorModel? _vendor;
  bool _isLoading = true;
  int _selectedIndex = 0; // Selected index for bottom navigation

  @override
  void initState() {
    super.initState();
    _loadVendorData();
  }

  Future<void> _loadVendorData() async {
    try {
      final vendor = await _vendorAuthService.getCurrentVendor();
      setState(() {
        _vendor = vendor;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error loading vendor data: $e');
    }
  }

  Future<void> _logout() async {
    try {
      await _vendorAuthService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    } catch (e) {
      debugPrint('Error during logout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error logging out. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _navigateToQRScanner() async {
    try {
      // Navigate to QR scanner and await result
      final result = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(builder: (context) => const QRScannerScreen()),
      );

      // Make sure we're still mounted before showing any UI
      if (!mounted) return;

      // Check if we got a success result
      if (result != null && result['success'] == true) {
        // Clear any existing snackbars first
        ScaffoldMessenger.of(context).clearSnackBars();

        // Add a slight delay to ensure the navigation has completed
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          
          // Extract user data from the response
          final userData = result['data']?['user'];
          
          // Debug the received user data
          debugPrint('User data from scan: $userData');
          
          // Properly extract user information
          final userName = userData != null && userData['full_name'] != null ? userData['full_name'] : 'Unknown';
          final userEmail = userData != null && userData['email'] != null ? userData['email'] : 'Not provided';
          final userPhone = userData != null && userData['phone_number'] != null ? userData['phone_number'] : 'Not provided';

          // Use a more prominent success message with user details
          showDialog(
            context: context,
            builder: (context) => Dialog(
              // Remove rounded corners by setting zero border radius
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              // Make dialog bigger
              insetPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "User Verified Successfully",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // User details
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Name: $userName", style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 8),
                          Text("Email: $userEmail", style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 8),
                          Text("Phone: $userPhone", style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Redirect to home screen
                        setState(() {
                          _selectedIndex = 0;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaRed,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error in QR scan navigation: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Wrap with WillPopScope to disable back gesture
    return WillPopScope(
      onWillPop: () async => false, // Prevent back gesture navigation
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _vendor != null
                ? 'Welcome, ${_vendor!.companyName}'
                : 'Business Portal',
          ),
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.meaBlue,
          elevation: 1,
          automaticallyImplyLeading: false, // Remove back button
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _logout,
              tooltip: 'Logout',
            ),
          ],
        ),
        body: _selectedIndex == 0
            ? _buildHomeContent()
            : const VendorVisitsScreen(),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex == 0 ? 0 : 2, // Highlight Home or Visits tab
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.meaRed,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
            BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Visits'),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    // If scan button is tapped, don't change the selected index
    if (index == 1) {
      _navigateToQRScanner();
      return;
    }
    
    // Otherwise, update the selected index
    setState(() {
      // Adjust index for proper navigation (0=Home, 2=Visits → 0=Home, 1=Visits)
      _selectedIndex = index > 1 ? index - 1 : index;
    });
  }

  Widget _buildHomeContent() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(AppAssets.logo, width: 120, height: 120),
            const SizedBox(height: 24),
            Text(
              'Business Portal',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.meaBlue,
              ),
            ),
            const SizedBox(height: 16),
            if (_vendor != null) ...[
              Text(
                'Company: ${_vendor!.companyName}',
                style: const TextStyle(fontSize: 18, color: Colors.black),
              ),
              const SizedBox(height: 8),
              Text(
                'Contact: ${_vendor!.fullName}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Email: ${_vendor!.email}',
                style: const TextStyle(fontSize: 16),
              ),
            ],
            const SizedBox(height: 32),
            const Text(
              'Welcome to LCCA Business Portal',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Use the QR scanner button below to verify customer identities',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check the Visits tab to view customer history',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
