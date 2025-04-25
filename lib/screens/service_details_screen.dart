import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/service_category_model.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/screens/service_detail_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/services/service_details_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:mea_mobile/widgets/mea_bottom_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_drawer.dart';
import 'package:mea_mobile/widgets/mea_secondary_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_top_navigation_bar.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final ServiceCategoryModel category;

  const ServiceDetailsScreen({super.key, required this.category});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen>
    with SingleTickerProviderStateMixin {
  final ServiceDetailsService _serviceDetailsService = ServiceDetailsService();
  final AuthService _authService = AuthService();
  UserModel? _user;
  List<ServiceModel> _services = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _hasMoreData = false;
  int _currentPage = 1;
  final int _perPage = 10;
  bool _isMenuOpen = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _loadServices();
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
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  Future<void> _loadServices({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _currentPage = 1;
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final services = await _serviceDetailsService.getServices(
        categoryId: widget.category.id,
        page: _currentPage,
        perPage: _perPage,
      );

      setState(() {
        if (refresh || _currentPage == 1) {
          _services = services;
        } else {
          _services.addAll(services);
        }
        _isLoading = false;
        _hasError = false;
        // Check if we have more data to load
        _hasMoreData = services.length >= _perPage;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load services: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadMoreServices() async {
    if (_hasMoreData && !_isLoading) {
      setState(() {
        _currentPage++;
      });
      await _loadServices();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody:
          true, // Allow content to extend behind the bottom navigation bar
      appBar: MEATopNavigationBar(
        user: _user,
        showLogo: true,
        showNotification: true,
        showProfilePicture: true,
      ),
      bottomNavigationBar: MEABottomNavigationBar(
        selectedIndex: 3, // Services tab
        onItemTapped: (index) {
          if (index == 3) {
            // If services tab is clicked while already on services list,
            // go back to the services category page
            Navigator.pop(context);
          } else if (index == 2) {
            // For Offers tab, navigate to the shell screen with the Offers tab selected
            Navigator.pushReplacementNamed(
              context,
              '/home',
              arguments: 2, // Pass the Offers tab index
            );
          } else {
            // For other tabs, navigate to the shell screen with the appropriate tab selected
            Navigator.pushReplacementNamed(
              context,
              '/home',
              arguments: index, // Pass the selected tab index
            );
          }
        },
      ),
      body: Stack(
        children: [
          // Main column with secondary nav bar and content
          Column(
            children: [
              // Secondary navigation bar with title
              MEASecondaryNavigationBar(
                title: widget.category.name.toUpperCase(),
                isHomeScreen: false,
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
                    size: 40,
                  ),
                ),
                onSearch: (query) {
                  // Handle search
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Searching for: $query')),
                  );
                },
              ),

              // Content area
              Expanded(
                child: Column(
                  children: [
                    // Show either loading state or content
                    _isLoading && _services.isEmpty
                        ? Expanded(child: _buildLoadingState())
                        : Expanded(
                          child: Column(
                            children: [
                              // Services list with refresh indicator and banner
                              Expanded(
                                child: RefreshIndicator(
                                  onRefresh: () => _loadServices(refresh: true),
                                  child:
                                      _hasError && _services.isEmpty
                                          ? _buildErrorState()
                                          : _services.isEmpty
                                          ? _buildEmptyState()
                                          : _buildServicesGridViewWithBanner(),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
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
                  // No need to provide onMenuItemTap callback - let the drawer handle navigation directly
                  // The MEADrawer will use pushReplacementNamed to navigate directly to the route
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

  Widget _buildServicesGridViewWithBanner() {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          _loadMoreServices();
        }
        return true;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner image at the top of scrollable area
            Image.asset(
              'assets/images/service.jpg',
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),

            // Services grid with padding
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Services grid
                  _buildServicesGrid(),

                  // Loading indicator at the bottom when loading more data
                  if (_isLoading && _services.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.meaRed,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Loyalty banner at the bottom - full width, scrolls with content
            Padding(
              padding: const EdgeInsets.only(top: 16.0, bottom: 90.0),
              child: BlueInfoBanner(
                type: BannerType.loyalty,
                loyaltyPoints: 1500,
                onStartCollectingPressed: () {
                  // Handle collecting points action
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Start collecting points feature will be available soon!',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: AppTheme.meaGreen,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesGrid() {
    // If there are no services, return an empty container
    if (_services.isEmpty) {
      return Container();
    }

    // Calculate how many rows we need
    final int itemCount = _services.length;
    final int rowCount =
        (itemCount + 2) ~/ 3; // Ceiling division for partial rows

    // Create a list of rows, each containing up to 3 items
    List<Widget> rows = [];

    for (int i = 0; i < rowCount; i++) {
      // Calculate start and end indices for this row
      final int startIdx = i * 3;
      final int endIdx = (startIdx + 3 <= itemCount) ? startIdx + 3 : itemCount;

      // Create a row with the items for this row
      List<Widget> rowItems = [];
      for (int j = startIdx; j < endIdx; j++) {
        rowItems.add(Expanded(child: _buildServiceItem(_services[j])));
      }

      // Add empty placeholders if needed to maintain layout
      if (endIdx - startIdx < 3) {
        for (int k = 0; k < 3 - (endIdx - startIdx); k++) {
          rowItems.add(Expanded(child: Container()));
        }
      }

      // Add the row with proper spacing
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rowItems,
          ),
        ),
      );
    }

    // Return a column of rows
    return Column(children: rows);
  }

  Widget _buildServiceItem(ServiceModel service) {
    return Column(
      children: [
        // Circular image with moderate size
        Container(
          height: 90,
          width: 90,
          margin: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () {
              // Navigate to service detail screen using pushReplacement
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiceDetailScreen(service: service),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      red: 0,
                      green: 0,
                      blue: 0,
                      alpha: 0.1,
                    ),
                    blurRadius: 4,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipOval(
                child:
                    (service.imageUrl.isNotEmpty)
                        ? Image.network(
                          service.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 24,
                              ),
                            );
                          },
                        )
                        : Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 24,
                          ),
                        ),
              ),
            ),
          ),
        ),
        // Company name
        Text(
          service.companyName,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // Small bottom margin
        const SizedBox(height: 5),
      ],
    );
  }

  Widget _buildLoadingState() {
    return _buildServicesSkeleton();
  }

  // Skeleton loading for services
  Widget _buildServicesSkeleton() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner image skeleton
          Container(
            width: double.infinity,
            height: 200,
            color: Colors.grey[300],
            child: _buildShimmerEffect(),
          ),

          // Title skeleton
          // Padding(
          //   padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          //   child: Container(
          //     height: 20,
          //     width: 200,
          //     decoration: BoxDecoration(
          //       color: Colors.grey[300],
          //       borderRadius: BorderRadius.circular(4),
          //     ),
          //     child: _buildShimmerEffect(),
          //   ),
          // ),

          // Grid skeleton
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                childAspectRatio: 0.75,
              ),
              itemCount: 9, // Show 9 skeleton items (3 rows)
              itemBuilder: (context, index) {
                return _buildServiceSkeletonItem();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSkeletonItem() {
    return Column(
      children: [
        // Circular image skeleton
        Container(
          height: 90,
          width: 90,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[300],
          ),
          child: _buildShimmerEffect(),
        ),

        // Company name skeleton (slightly wider for company names)
        Container(
          height: 12,
          width: 70,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
          child: _buildShimmerEffect(),
        ),
        const SizedBox(height: 5),
      ],
    );
  }

  // Create a simple shimmer effect using animated opacity
  Widget _buildShimmerEffect() {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(
            color: Colors.white.withValues(
              red: 255,
              green: 255,
              blue: 255,
              alpha: 0.3,
            ),
          ),
        );
      },
      onEnd: () {
        // Restart the animation by forcing a rebuild
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Failed to load services',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your internet connection and try again',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _loadServices(refresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, color: Colors.grey, size: 60),
            const SizedBox(height: 16),
            const Text(
              'No services found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'There are no services available in ${widget.category.name} category',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _loadServices(refresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}
