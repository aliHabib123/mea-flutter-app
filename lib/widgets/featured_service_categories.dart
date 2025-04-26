import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/service_category_model.dart';
import 'package:mea_mobile/screens/service_details_screen.dart';
import 'package:mea_mobile/services/services/services_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:shimmer/shimmer.dart';

class FeaturedServiceCategories extends StatefulWidget {
  // Optional callback for when a category is tapped
  final Function(ServiceCategoryModel)? onCategoryTap;

  const FeaturedServiceCategories({super.key, this.onCategoryTap});

  @override
  State<FeaturedServiceCategories> createState() =>
      _FeaturedServiceCategoriesState();
}

class _FeaturedServiceCategoriesState extends State<FeaturedServiceCategories>
    with SingleTickerProviderStateMixin {
  final ServicesService _servicesService = ServicesService();

  // Service categories data
  List<ServiceCategoryModel> _categories = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  // Shimmer animation controller
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();

    // Initialize shimmer animation controller
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Load featured service categories
    _loadFeaturedCategories();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _loadFeaturedCategories() async {
    try {
      final categories = await _servicesService.getFeaturedServiceCategories();

      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoading = false;
          _hasError = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _handleCategoryTap(ServiceCategoryModel category) {
    if (widget.onCategoryTap != null) {
      widget.onCategoryTap!(category);
    } else {
      // Fallback navigation if no handler is provided
      debugPrint('Category tapped: ${category.id} - ${category.name}');

      // Navigate to service details screen using pushReplacement to maintain navigation pattern
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ServiceDetailsScreen(category: category),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with title and see all button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            24,
            16,
            16,
          ), // Increased bottom padding
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Show skeleton or actual title based on loading state
              _isLoading
                  ? Container(
                      width: 180,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )
                  : Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            '/home',
                            (route) => false,
                            arguments: {'initialTabIndex': 3},
                          );
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 2,
                          ),
                          child: Text(
                            'Services',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.normal,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
              // Show skeleton or actual "SEE ALL" button based on loading state
              _isLoading
                  ? Container(
                      width: 60,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )
                  : Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            '/home',
                            (route) => false, // Remove all previous routes
                            arguments: {
                              'initialTabIndex': 3,
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 4.0,
                          ),
                          child: Text(
                            'SEE ALL',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),

        if (_isLoading)
          _buildLoadingIndicator()
        else if (_hasError)
          _buildErrorWidget()
        else if (_categories.isEmpty)
          _buildEmptyState()
        else
          _buildServiceCategoriesGrid(),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    // Use a fixed height for the loading indicator (one row of items)
    final double rowHeight = 120.0; // Same height as in _buildServiceCategoriesGrid
    
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 0),
      child: SizedBox(
        height: rowHeight, // Fixed height for one row
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, // 4 items per row
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.7, // Adjusted for better proportions
          ),
          itemCount: 4, // Show only 4 skeleton items (one row)
          itemBuilder: (context, index) {
            return _buildSkeletonCategory();
          },
        ),
      ),
    );
  }

  Widget _buildSkeletonCategory() {
    return Stack(
      children: [
        // Skeleton shape
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circular image placeholder
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 4), // Reduced spacing
            // Text placeholder
            Container(
              width: 55,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),

        // Add shimmer effect
        Positioned.fill(child: _buildShimmerEffect()),
      ],
    );
  }

  Widget _buildShimmerEffect() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.grey[200]!, Colors.grey[300]!, Colors.grey[200]!],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(
                _shimmerController.value *
                    2 *
                    3.14159, // Rotate based on animation value
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget() {
    return SizedBox(
      height: 120,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.meaRed, size: 32),
            const SizedBox(height: 8),
            Text(
              'Failed to load service categories',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            if (_errorMessage.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 60),
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: SingleChildScrollView(
                  child: Text(
                    _errorMessage,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            TextButton(
              onPressed: _loadFeaturedCategories,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 120,
      child: Center(
        child: Text(
          'No service categories available',
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildServiceCategoriesGrid() {
    // Calculate the number of rows needed based on the number of categories
    final int numRows = (_categories.length / 4).ceil();
    // Calculate the height of each row (based on the childAspectRatio and item width)
    final double rowHeight = 120.0; // Approximate height of each row
    // Calculate the total height needed for the grid
    final double gridHeight = numRows * rowHeight;
    
    return Padding(
      padding: const EdgeInsets.only(
        left: 16.0,
        right: 16.0,
        top: 8.0,
        bottom: 0,
      ),
      child: SizedBox(
        height: gridHeight, // Fixed height based on content
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, // 4 items per row
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.7, // Adjusted for better proportions
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            return _buildCategoryItem(category);
          },
        ),
      ),
    );
  }

  Widget _buildCategoryItem(ServiceCategoryModel category) {
    return GestureDetector(
      onTap: () => _handleCategoryTap(category),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Circular image with shimmer effect during loading
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Shimmer background that shows while image is loading
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(color: Colors.white),
                  ),
                  // Actual image that fades in when loaded
                  Image.network(
                    category.imageUrl,
                    fit: BoxFit.cover,
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                      if (wasSynchronouslyLoaded || frame != null) {
                        return AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                          child: child,
                        );
                      } else {
                        return Container();
                      }
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.category, color: Colors.grey),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4), // Reduced spacing
          // Category name
          Flexible(
            child: Container(
              constraints: const BoxConstraints(
                maxHeight: 32,
              ), // Constrain text height
              child: Text(
                category.name,
                style: GoogleFonts.poppins(
                  fontSize: 11, // Slightly smaller text
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
