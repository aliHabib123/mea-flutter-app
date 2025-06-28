import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/screens/offer_details_screen.dart';
import 'package:mea_mobile/services/offers/offers_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:shimmer/shimmer.dart';

class FeaturedOffers extends StatefulWidget {
  final Function(OfferModel offer)? onOfferTap;

  const FeaturedOffers({super.key, this.onOfferTap});

  @override
  State<FeaturedOffers> createState() => _FeaturedOffersState();
}

class _FeaturedOffersState extends State<FeaturedOffers>
    with SingleTickerProviderStateMixin {
  // Animation controller for shimmer effect
  late AnimationController _shimmerController;
  final OffersService _offersService = OffersService();
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  List<OfferModel> _offers = [];
  int _currentPage = 0;
  PageController? _pageController;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.85,
    ); // Set to 85% for consistent sizing

    // Initialize shimmer animation controller
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _loadFeaturedOffers();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    _autoScrollTimer?.cancel();
    _shimmerController.dispose(); // Dispose shimmer controller
    super.dispose();
  }

  // Auto-scroll functionality removed as requested
  void _startAutoScroll() {
    // No-op - auto-scroll disabled
  }

  // Handle offer tap and forward to parent widget
  void _handleOfferTap(OfferModel offer) {
    if (widget.onOfferTap != null) {
      widget.onOfferTap!(offer);
    } else {
      // Navigate directly to the offer details screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OfferDetailsScreen(offer: offer),
        ),
      );
    }
  }

  // Extract percentage number from offer title
  String _extractPercentage(String title) {
    // Try to extract just the number from the title
    RegExp regExp = RegExp(r'\d+');
    final match = regExp.firstMatch(title);
    if (match != null) {
      return match.group(0) ?? '15'; // Default to 15 if extraction fails
    }
    return '15'; // Default value
  }

  Future<void> _loadFeaturedOffers() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final offerPagination = await _offersService.getFeaturedOffers();

      if (mounted) {
        setState(() {
          _offers = offerPagination.offers;
          _isLoading = false;
        });

        // Start auto-scrolling after offers are loaded
        if (_offers.length > 1) {
          _startAutoScroll();
        }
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
            10,
          ), // Reduced bottom padding even further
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
                      borderRadius: BorderRadius.circular(4),
                      onTap: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/home',
                          (route) => false,
                          arguments: {'initialTabIndex': 2},
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 2,
                        ),
                        child: Text(
                          'Explore Special Offers',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
              _isLoading
                  ? Container(
                    width: 60,
                    height: 20,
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
                          arguments: {'initialTabIndex': 2},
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
        else if (_offers.isEmpty)
          _buildEmptyState()
        else
          _buildOffersCarousel(),

        // Indicator dots
        if (!_isLoading && !_hasError && _offers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _offers.length,
                (index) => _buildIndicator(index == _currentPage),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3, // Show 3 skeleton items
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(right: 15.0),
              child: _buildSkeletonCard(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(top: 20.0),
      width:
          MediaQuery.of(context).size.width * 0.85 -
          15, // Match the actual card width
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey[200],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Skeleton for badge
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              width: 80,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Skeleton for text content
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title skeleton
                Container(
                  width: double.infinity,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),

                // Percentage skeleton
                // Row(
                //   children: [
                //     Container(
                //       width: 50,
                //       height: 16,
                //       decoration: BoxDecoration(
                //         color: Colors.grey[300],
                //         borderRadius: BorderRadius.circular(4),
                //       ),
                //     ),
                //     const SizedBox(width: 8),
                //     Container(
                //       width: 50,
                //       height: 32,
                //       decoration: BoxDecoration(
                //         color: Colors.grey[300],
                //         borderRadius: BorderRadius.circular(4),
                //       ),
                //     ),
                //   ],
                // ),
                // const SizedBox(height: 12),

                // Button skeleton
                Container(
                  width: 100,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),

          // Add shimmer effect
          Positioned.fill(child: _buildShimmerEffect()),

          // Skeleton for company logo - positioned last to appear on top
          Positioned(
            top: -15,
            right: 12,
            child: Container(
              width: 60, // Smaller width
              height: 60, // Smaller height, keeping it square
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(
                  4,
                ), // Slight rounding of corners
              ),
              // This would be where BoxFit.cover would apply if this was an image
            ),
          ),
        ],
      ),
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
      height: 200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.meaRed, size: 32),
            const SizedBox(height: 8),
            Text(
              'Failed to load offers',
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
              onPressed: _loadFeaturedOffers,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 200,
      child: Center(
        child: Text(
          'No special offers available',
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildOffersCarousel() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16.0,
      ), // Add left padding to the entire carousel
      child: SizedBox(
        height: 200,
        child: PageView.builder(
          itemCount: _offers.length,
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          padEnds: false, // Disable padding to ensure items start from the left
          clipBehavior: Clip.none, // Allow items to overflow container
          itemBuilder: (context, index) {
            // All items have the same size, no scaling or transform effects
            return Padding(
              padding: const EdgeInsets.only(
                right: 15.0,
              ), // Add padding to the right to create spacing
              child: _buildOfferCard(_offers[index]),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOfferCard(OfferModel offer) {
    return GestureDetector(
      onTap: () {
        _handleOfferTap(offer);
      },
      child: Container(
        margin: const EdgeInsets.only(
          top: 20.0,
        ), // Add top margin for logo overflow
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          // Removed shadow
        ),
        child: Stack(
          clipBehavior: Clip.none, // Allow children to overflow
          children: [
            // Offer image with shimmer effect during loading
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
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
                      offer.imageUrl,
                      fit: BoxFit.cover,
                      frameBuilder: (
                        context,
                        child,
                        frame,
                        wasSynchronouslyLoaded,
                      ) {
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
                          child: const Center(
                            child: Icon(Icons.image_not_supported, size: 50),
                          ),
                        );
                      },
                    ),
                    // Black overlay with 30% opacity
                    Container(color: Colors.black.withAlpha(75)),
                  ],
                ),
              ),
            ),

            // Limited time badge
            if (offer.badgeText.isNotEmpty)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2.0),
                  ),
                  child: Text(
                    offer.badgeText,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            // Company logo on top right, half outside with shimmer effect
            if (offer.companyLogoUrl.isNotEmpty)
              Positioned(
                top: -20, // Adjusted to move logo lower
                right: 12,
                child: Container(
                  // Add shadow around the logo
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  width: 60, // Smaller width to match skeleton
                  height: 60, // Smaller height, keeping it square
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Shimmer background that shows while logo is loading
                        Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(color: Colors.white),
                        ),
                        // Actual logo that fades in when loaded
                        Image.network(
                          offer.companyLogoUrl,
                          fit: BoxFit.cover,
                          frameBuilder: (
                            context,
                            child,
                            frame,
                            wasSynchronouslyLoaded,
                          ) {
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
                            return const Center(
                              child: Icon(Icons.business, size: 36),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Text content in the middle-left
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              top: 100, // Make it fill the height for vertical centering
              child: Stack(
                children: [
                  // Text content vertically centered and left aligned
                  Positioned.fill(
                    child: Container(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(
                            width:
                                MediaQuery.of(context).size.width *
                                0.6, // Limit width
                            child: Text(
                              'Get Special Discount',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.normal, // Regular weight
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            alignment: WrapAlignment.start,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Only show "Up to" text when using percentage from title (not subtitle)
                              if (offer.subtitle == null ||
                                  offer.subtitle!.isEmpty)
                                Text(
                                  'Up to ',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 14,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withValues(
                                          red: 0,
                                          green: 0,
                                          blue: 0,
                                          alpha: 128,
                                        ),
                                        offset: const Offset(0, 1),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                              Text(
                                // Use subtitle if available, otherwise extract percentage from title
                                offer.subtitle != null &&
                                        offer.subtitle!.isNotEmpty
                                    ? offer.subtitle!
                                    : '${_extractPercentage(offer.title)}%',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize:
                                      offer.subtitle!.isNotEmpty ? 20 : 24,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                        red: 0,
                                        green: 0,
                                        blue: 0,
                                        alpha: 128,
                                      ),
                                      offset: const Offset(0, 1),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Button in the bottom right corner
                  // Positioned(
                  //   right: 0,
                  //   bottom: 0,
                  //   child: ElevatedButton(
                  //     onPressed: () {
                  //       if (widget.onOfferTap != null) {
                  //         widget.onOfferTap!(offer);
                  //       }
                  //     },
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: AppTheme.meaRed,
                  //       foregroundColor: Colors.white,
                  //       textStyle: const TextStyle(
                  //         fontWeight: FontWeight.bold,
                  //         fontSize: 12,
                  //       ),
                  //       padding: const EdgeInsets.symmetric(
                  //         horizontal: 16,
                  //         vertical: 0,
                  //       ),
                  //       minimumSize: const Size(80, 36),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(4),
                  //       ),
                  //     ),
                  //     child: const Text('BOOK'),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 8, // Fixed width for all indicators
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.meaRed : Colors.grey[300],
        // When using BoxShape.circle, we should not use borderRadius
        shape: BoxShape.circle,
      ),
    );
  }
}
