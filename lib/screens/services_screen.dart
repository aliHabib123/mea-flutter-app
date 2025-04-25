import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/service_category_model.dart';
import 'package:mea_mobile/screens/service_details_screen.dart';
import 'package:mea_mobile/services/services/services_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final ServicesService _servicesService = ServicesService();
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  List<ServiceCategoryModel> _serviceCategories = [];

  @override
  void initState() {
    super.initState();
    _loadServiceCategories();
  }

  Future<void> _loadServiceCategories() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final categories = await _servicesService.getServiceCategories();
      setState(() {
        _serviceCategories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Failed to load services. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Content area with banner included in the scrollable area
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadServiceCategories,
            child:
                _isLoading
                    ? _buildLoadingState()
                    : _hasError
                    ? _buildErrorState()
                    : _serviceCategories.isEmpty
                    ? _buildEmptyState()
                    : _buildServiceCategoriesGridView(),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCategoriesGridView() {
    return SingleChildScrollView(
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
          // Service categories grid
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildServiceCategoriesGrid(),
          ),
          // Loyalty banner at the bottom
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
    );
  }

  Widget _buildLoadingState() {
    return _buildServiceCategoriesSkeleton();
  }

  // Skeleton loading for service categories
  Widget _buildServiceCategoriesSkeleton() {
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
                return _buildServiceCategorySkeletonItem();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCategorySkeletonItem() {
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

        // Text skeleton
        Container(
          height: 12,
          width: 60,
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
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadServiceCategories,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.category_outlined, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No services available at the moment',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadServiceCategories,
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

  Widget _buildServiceCategoriesGrid() {
    // If there are no categories, return an empty container
    if (_serviceCategories.isEmpty) {
      return Container();
    }

    // Calculate how many rows we need
    final int itemCount = _serviceCategories.length;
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
        rowItems.add(
          Expanded(child: _buildServiceCategoryItem(_serviceCategories[j])),
        );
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

  Widget _buildServiceCategoryItem(ServiceCategoryModel category) {
    return Column(
      children: [
        // Circular image with moderate size
        Container(
          height: 90, // Moderate fixed height for the circle
          width: 90, // Moderate fixed width for the circle
          margin: const EdgeInsets.only(
            bottom: 8,
          ), // Moderate margin below the circle
          child: GestureDetector(
            onTap: () {
              // Navigate to service details screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => ServiceDetailsScreen(category: category),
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
                    (category.imageUrl.isNotEmpty)
                        ? Image.network(
                          category.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 24, // Smaller icon size
                              ),
                            );
                          },
                        )
                        : Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 24, // Smaller icon size
                          ),
                        ),
              ),
            ),
          ),
        ),
        // Category name
        Text(
          category.name,
          style: const TextStyle(
            fontSize: 13, // Moderate font size
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // Small bottom margin for the entire item
        const SizedBox(height: 5),
      ],
    );
  }
}
