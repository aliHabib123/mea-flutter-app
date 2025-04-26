import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/screens/offer_details_screen.dart';
import 'package:mea_mobile/services/offers/offers_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:mea_mobile/widgets/full_width_banner.dart';
import 'package:transparent_image/transparent_image.dart';
import 'package:shimmer/shimmer.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  final OffersService _offersService = OffersService();

  // Offers data
  List<OfferModel> _offers = [];
  List<OfferCategory> _categories = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String? _errorMessage;
  int? _activeCategoryId;
  int _currentPage = 1;
  int _lastPage = 1;
  String? _nextPageUrl;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreOffers();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      // Load categories
      final categories = await _offersService.getCategories();

      // Load offers
      final offersPagination = await _offersService.getOffers(
        page: 1,
        categoryId: _activeCategoryId,
      );

      setState(() {
        _categories = categories;
        _offers = offersPagination.offers;
        _currentPage = offersPagination.currentPage;
        _lastPage = offersPagination.lastPage;
        _nextPageUrl = offersPagination.nextPageUrl;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreOffers() async {
    if (_isLoadingMore || _currentPage >= _lastPage || _nextPageUrl == null) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final offersPagination = await _offersService.getOffers(
        page: _currentPage + 1,
        categoryId: _activeCategoryId,
      );

      setState(() {
        _offers.addAll(offersPagination.offers);
        _currentPage = offersPagination.currentPage;
        _lastPage = offersPagination.lastPage;
        _nextPageUrl = offersPagination.nextPageUrl;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _filterByCategory(int? categoryId) {
    if (_activeCategoryId == categoryId) return;

    setState(() {
      _activeCategoryId = categoryId;
      _offers = [];
      _currentPage = 1;
      _isLoading = true; // Show loading state when changing category
    });

    _loadData();
  }

  // Shimmer effect for skeleton loading
  Widget _buildShimmerEffect() {
    // Create a simple shimmer effect using animated opacity
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(color: Colors.white.withOpacity(0.3)),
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Full-width banner
          FullWidthBanner(locationSlug: 'offers', height: 200),
          const SizedBox(height: 20),

          // Category filter tabs
          _buildCategoryFilters(),
          const SizedBox(height: 12),

          // Offers list
          if (_isLoading)
            _buildLoadingState()
          else if (_hasError)
            _buildErrorState()
          else if (_offers.isEmpty)
            _buildEmptyState()
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _offers.length,
                itemBuilder: (context, index) {
                  final offer = _offers[index];
                  return _buildOfferCard(offer);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    // Show skeleton loading when categories are loading
    if (_isLoading && _categories.isEmpty) {
      return _buildCategorySkeleton();
    }

    return Container(
      height: 36, // Increased container height for more vertical space
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // All category option
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
            child: _buildCategoryChip('ALL', _activeCategoryId == null, () {
              _filterByCategory(null);
            }),
          ),
          // Other categories
          ..._categories.map((category) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 4.0,
              ),
              child: _buildCategoryChip(
                category.name.toUpperCase(),
                _activeCategoryId == category.id,
                () {
                  _filterByCategory(category.id);
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  // Skeleton loading for category tabs
  Widget _buildCategorySkeleton() {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: List.generate(5, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Container(
              height: 28,
              width: 80, // Fixed width for skeleton tabs
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              // Shimmer effect using animated opacity
              child: _buildShimmerEffect(),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCategoryChip(
    String label,
    bool isSelected,
    VoidCallback onPressed,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 28, // Taller height for better touch target
        margin: const EdgeInsets.symmetric(vertical: 0),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.meaGreen : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          // No shadow at all
        ),
        // Center the text vertically
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
              fontSize: 13, // Larger font size
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOffersList() {
    // Calculate the total number of items: offers + loading indicator (if any) + loyalty banner
    int totalItems =
        _offers.length + (_isLoadingMore ? 1 : 0) + 1; // +1 for loyalty banner

    return ListView.builder(
      controller: _scrollController,
      // Remove horizontal padding to allow edge-to-edge content
      padding: const EdgeInsets.only(
        top: 16.0,
        bottom: 16.0,
      ), // Keep vertical padding only
      itemCount: totalItems,
      itemBuilder: (context, index) {
        // Show loading indicator if we're at the end of the offers and loading more
        if (_isLoadingMore && index == _offers.length) {
          return _buildLoadingIndicator();
        }

        // Show loyalty banner at the end of the list
        if (index == totalItems - 1) {
          return Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 74.0),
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
          );
        }

        // Show offer card for all other indices
        final offer = _offers[index];
        // Add horizontal padding only to the offer cards
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: _buildOfferCard(offer),
        );
      },
    );
  }

  Widget _buildOfferCard(OfferModel offer) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 16.0,
        top: 24.0,
      ), // Significantly increased top margin for more spacing
      decoration: BoxDecoration(
        // Removed white background color
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.none, // Changed to allow overflow
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Offer image with badge and logo
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  24,
                ), // Increased border radius for more circular appearance
                child: SizedBox(
                  width: double.infinity,
                  height: 210,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(color: Colors.grey.shade300),
                      ),
                      FadeInImage.memoryNetwork(
                        placeholder: kTransparentImage,
                        image: offer.imageUrl,
                        fit: BoxFit.cover,
                        fadeInDuration: const Duration(milliseconds: 300),
                        imageErrorBuilder:
                            (context, error, stackTrace) => Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 50,
                                ),
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
              ),

              // Badge on top left
              if (offer.badgeText.isNotEmpty)
                Positioned(
                  top: 20, // Moved lower
                  left: 20, // Moved more to the right
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal:
                          20, // Further increased horizontal padding for pill shape
                      vertical:
                          10, // Further increased vertical padding for pill shape
                    ),
                    decoration: BoxDecoration(
                      color: _hexToColor(offer.badgeBgColor),
                      borderRadius: BorderRadius.circular(
                        30,
                      ), // Much more rounded corners for pill shape
                    ),
                    child: Text(
                      offer.badgeText,
                      style: TextStyle(
                        color: _hexToColor(offer.badgeTextColor),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

              // Company logo on top right, half outside
              Positioned(
                top: -15, // Lowered the position of the company logo
                right: 12,
                child: Container(
                  width: 80, // Increased width
                  height: 80, // Increased height
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(color: Colors.grey.shade300),
                      ),
                      FadeInImage.memoryNetwork(
                        placeholder: kTransparentImage,
                        image: offer.companyLogoUrl,
                        fit: BoxFit.contain,
                        fadeInDuration: const Duration(milliseconds: 500),
                        imageErrorBuilder:
                            (context, error, stackTrace) => const Center(
                              child: Icon(Icons.business, size: 36),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Offer details
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  offer.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),

                // Description
                Text(
                  offer.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 12),

                // Book Now button
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: () => _navigateToOfferDetails(context, offer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaRedSecondary,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 0,
                      ),
                      minimumSize: const Size(100, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: const Text('BOOK NOW'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No offers available',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          if (_activeCategoryId != null)
            TextButton(
              onPressed: () => _filterByCategory(null),
              child: const Text('View all offers'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return _buildOffersSkeleton();
  }

  // Skeleton loading for offers
  Widget _buildOffersSkeleton() {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 5, // Show 5 skeleton items
      padding: const EdgeInsets.fromLTRB(
        16.0,
        16.0,
        16.0,
        16.0,
      ), // More top padding for the list
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
            bottom: 16,
            top: 36,
          ), // Significantly increased top padding for more spacing
          child: Container(
            // Removed fixed height to prevent overflow
            decoration: BoxDecoration(
              // Removed white background color
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.none, // Allow overflow
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image skeleton with badge and logo
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Image skeleton
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        24,
                      ), // Increased to match the actual image
                      child: Container(
                        height: 210, // Updated to match the actual image height
                        width: double.infinity,
                        color: Colors.grey[300],
                        child: _buildShimmerEffect(),
                      ),
                    ),

                    // Badge skeleton
                    Positioned(
                      top: 20, // Moved lower
                      left: 20, // Moved more to the right
                      child: Container(
                        width: 100, // Increased width for pill shape
                        height: 40, // Increased height for pill shape
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(
                            30,
                          ), // Match the actual badge's pill shape
                        ),
                        child: _buildShimmerEffect(),
                      ),
                    ),

                    // Logo skeleton
                    Positioned(
                      top:
                          -15, // Lowered the position of the company logo to match
                      right: 12,
                      child: Container(
                        width: 80, // Increased width
                        height: 80, // Increased height
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                Colors
                                    .grey[400], // Darker than the offer image (grey[300])
                            borderRadius: BorderRadius.zero, // Straight edges
                          ),
                          child: _buildShimmerEffect(),
                        ),
                      ),
                    ),
                  ],
                ),

                // Content skeleton
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title skeleton
                      Container(
                        width: 150,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: _buildShimmerEffect(),
                      ),
                      const SizedBox(height: 4),

                      // Description skeleton
                      Container(
                        width: double.infinity,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: _buildShimmerEffect(),
                      ),
                      const SizedBox(height: 12),

                      // Button skeleton
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 120,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: _buildShimmerEffect(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Failed to load offers',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.red[400]),
              ),
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.meaRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Try Again'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: _loadData, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16.0),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  void _navigateToOfferDetails(BuildContext context, OfferModel offer) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OfferDetailsScreen(offer: offer)),
    );
  }
}
