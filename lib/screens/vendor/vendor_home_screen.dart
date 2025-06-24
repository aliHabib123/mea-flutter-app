import 'package:flutter/material.dart';
import 'package:mea_mobile/models/vendor_model.dart';
import 'package:mea_mobile/screens/qr_scanner_screen.dart';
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
  int _currentIndex = 0;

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

  void _navigateToQRScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_vendor != null ? 'Welcome, ${_vendor!.companyName}' : 'Business Portal'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.meaBlue,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Home tab content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  AppAssets.logo,
                  width: 120,
                  height: 120,
                ),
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
                    style: const TextStyle(
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Contact: ${_vendor!.fullName}',
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Email: ${_vendor!.email}',
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _navigateToQRScanner,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.meaRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('SCAN QR CODE'),
                ),
              ],
            ),
          ),
          
          // Scan tab content (placeholder, actual scanning happens in QRScannerScreen)
          const Center(
            child: Text('Tap the scan button below to start scanning'),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 1) {
            // Directly navigate to QR scanner when scan tab is tapped
            _navigateToQRScanner();
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        backgroundColor: Colors.white,
        selectedItemColor: AppTheme.meaRed,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
        ],
      ),
    );
  }
}
