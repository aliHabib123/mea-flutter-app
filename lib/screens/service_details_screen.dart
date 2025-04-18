import 'package:flutter/material.dart';
import 'package:mea_mobile/models/service_category_model.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/services/service_details_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_bottom_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_drawer.dart';
import 'package:mea_mobile/widgets/mea_secondary_navigation_bar.dart';
import 'package:mea_mobile/widgets/mea_top_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final ServiceCategoryModel category;

  const ServiceDetailsScreen({
    super.key,
    required this.category,
  });

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> with SingleTickerProviderStateMixin {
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

  Future<void> _callServiceProvider(String phoneNumber) async {
    final Uri uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not launch phone call'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MEATopNavigationBar(
        user: _user,
        showLogo: true,
        showNotification: true,
        showProfilePicture: true,
      ),
      bottomNavigationBar: MEABottomNavigationBar(
        selectedIndex: 3, // Services tab
        onItemTapped: (index) {
          // Handle navigation if needed
          if (index != 3) {
            Navigator.pop(context);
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
                        ? Expanded(
                            child: _buildLoadingState(),
                          )
                        : Expanded(
                            child: Column(
                              children: [
                                // Banner image - only show when not loading
                                Image.asset(
                                  'assets/images/service.jpg',
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.cover,
                                ),
                                
                                // Services list with refresh indicator
                                Expanded(
                                  child: RefreshIndicator(
                                    onRefresh: () => _loadServices(refresh: true),
                                    child: _hasError && _services.isEmpty
                                        ? _buildErrorState()
                                        : _services.isEmpty
                                            ? _buildEmptyState()
                                            : _buildServicesGridView(),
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
                  onMenuItemTap: (title) {
                    // Handle menu item tap
                    setState(() {
                      _isMenuOpen = false;
                      _animationController.reverse();
                    });
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServicesGridView() {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          _loadMoreServices();
        }
        return true;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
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
      ),
    );
  }

  Widget _buildServicesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
        childAspectRatio: 0.75,
      ),
      itemCount: _services.length,
      itemBuilder: (context, index) {
        final service = _services[index];
        return _buildServiceItem(service);
      },
    );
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
              _showServiceDetails(service);
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipOval(
                child: (service.imageUrl.isNotEmpty)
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
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // Small bottom margin
        const SizedBox(height: 5),
      ],
    );
  }

  void _showServiceDetails(ServiceModel service) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service image
                    Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              spreadRadius: 0.5,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: service.imageUrl.isNotEmpty
                              ? Image.network(
                                  service.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[300],
                                      child: const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.grey,
                                        size: 40,
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                    size: 40,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Service title
                    Center(
                      child: Text(
                        service.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.meaGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Rating
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            service.rating.toString(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Service description
                    Text(
                      service.text,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Company information
                    const Text(
                      'Service Provider',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.meaGreen,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Company name
                    Row(
                      children: [
                        const Icon(
                          Icons.business,
                          size: 20,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            service.companyName,
                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Company location
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 20,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            service.companyLocation,
                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Company phone
                    Row(
                      children: [
                        const Icon(
                          Icons.phone,
                          size: 20,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            service.companyPhone,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    
                    // Call button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _callServiceProvider(service.companyPhone);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Call Service Provider',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Container(
              height: 20,
              width: 200,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
              child: _buildShimmerEffect(),
            ),
          ),
          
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
            color: Colors.white.withOpacity(0.3),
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
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load services',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your internet connection and try again',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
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
            const Icon(
              Icons.info_outline,
              color: Colors.grey,
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              'No services found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'There are no services available in ${widget.category.name} category',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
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
