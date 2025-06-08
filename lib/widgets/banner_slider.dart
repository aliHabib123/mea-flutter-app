import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/banner_model.dart';
import 'package:mea_mobile/services/banners/banners_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transparent_image/transparent_image.dart';
import 'banner_slider_dots.dart';

class BannerSlider extends StatefulWidget {
  final String locationSlug;
  final double height;
  final Function(String)? onButtonPressed;
  final bool showDots;

  const BannerSlider({
    super.key,
    required this.locationSlug,
    this.height = 240.0,
    this.onButtonPressed,
    this.showDots = false,
  });

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  final BannersService _bannersService = BannersService();
  List<BannerModel> _banners = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final banners = await _bannersService.getBannersByLocation(
        widget.locationSlug,
      );

      if (mounted) {
        setState(() {
          _banners = banners;
          _isLoading = false;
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

  void _handleButtonPress(String? buttonLink) {
    if (buttonLink == null || buttonLink.isEmpty) return;

    if (widget.onButtonPressed != null) {
      widget.onButtonPressed!(buttonLink);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildSkeletonLoader();
    }

    if (_hasError) {
      return _buildErrorState();
    }

    if (_banners.isEmpty) {
      return const SizedBox.shrink(); // No banners to display
    }

    // If there's only one banner, just show it without carousel
    if (_banners.length == 1) {
      return _buildBannerItem(_banners[0]);
    }

    Widget carousel = CarouselSlider.builder(
      itemCount: _banners.length,
      options: CarouselOptions(
        height: widget.height,
        viewportFraction: 1.0,
        enlargeCenterPage: false,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 8), // Slower auto-slide
        autoPlayAnimationDuration: const Duration(
          milliseconds: 1200,
        ), // Longer animation
        autoPlayCurve: Curves.easeInOut, // Smoother curve
        pauseAutoPlayOnTouch: true,
        aspectRatio: 2.0,
        onPageChanged: widget.showDots
            ? (index, reason) {
                setState(() {
                  _currentIndex = index;
                });
              }
            : null,
        scrollPhysics: const BouncingScrollPhysics(),
        pageSnapping: true,
      ),
      itemBuilder: (BuildContext context, int index, int realIndex) {
        return _buildBannerItem(_banners[index]);
      },
    );

    if (widget.showDots) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          carousel,
          const SizedBox(height: 12),
          BannerSliderDots(
            count: _banners.length,
            currentIndex: _currentIndex,
          ),
        ],
      );
    } else {
      return carousel;
    }
  }

  Widget _buildBannerItem(BannerModel banner) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: widget.height,
      margin: const EdgeInsets.symmetric(horizontal: 5.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              red: 0,
              green: 0,
              blue: 0,
              alpha: 0.1,
            ),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand, // Ensure the stack fills its container
          children: [
            // Image with shimmer effect during loading
            Stack(
              fit: StackFit.expand,
              children: [
                // Shimmer background that shows while image is loading
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(color: Colors.white),
                ),
                // Actual image that fades in when loaded
                FadeInImage.memoryNetwork(
                  placeholder: kTransparentImage,
                  image: banner.imageUrl,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 500),
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(Icons.image_not_supported, size: 50),
                      ),
                    );
                  },
                ),
              ],
            ),

            // No gradient overlay

            // Content - top aligned
            Positioned(
              left: 20,
              right: 20,
              top: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (banner.title != null)
                    Text(
                      banner.title!,
                      style: GoogleFonts.poppins(
                        color: const Color(
                          0xFF313E60,
                        ), // Dark blue color as requested
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (banner.subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        banner.subtitle!,
                        style: Theme.of(context).textTheme.amalfiCoast(
                          color: const Color(
                            0xFF33A93E,
                          ), // Green color as requested
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (banner.button != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: ElevatedButton(
                        onPressed: () => _handleButtonPress(banner.buttonLink),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.meaRed, // MEA Red background
                          foregroundColor: Colors.white, // White text
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          banner.button!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: widget.height,
        margin: const EdgeInsets.symmetric(horizontal: 5.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      height: widget.height,
      margin: const EdgeInsets.symmetric(horizontal: 5.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppTheme.meaRed,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'Failed to load banners',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                if (_errorMessage.isNotEmpty)
                  Container(
                    constraints: BoxConstraints(maxHeight: 60),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _errorMessage,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                TextButton(onPressed: _loadBanners, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
