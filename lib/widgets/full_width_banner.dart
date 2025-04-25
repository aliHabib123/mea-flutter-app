import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:mea_mobile/models/banner_model.dart';
import 'package:mea_mobile/services/banners/banners_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transparent_image/transparent_image.dart';

/// A full-width banner component with no rounded corners
/// Used for displaying banners at the top of screens
class FullWidthBanner extends StatefulWidget {
  final String locationSlug;
  final double height;
  final Function(String)? onButtonPressed;

  const FullWidthBanner({
    super.key,
    required this.locationSlug,
    this.height = 200.0,
    this.onButtonPressed,
  });

  @override
  State<FullWidthBanner> createState() => _FullWidthBannerState();
}

class _FullWidthBannerState extends State<FullWidthBanner> {
  final BannersService _bannersService = BannersService();
  List<BannerModel> _banners = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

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
          _errorMessage = 'Failed to load banners: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_hasError) {
      return _buildErrorState();
    }

    if (_banners.isEmpty) {
      return SizedBox(height: widget.height);
    }

    return _buildBannerSlider();
  }

  Widget _buildLoadingState() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: double.infinity,
        height: widget.height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shimmer for the main image area
            Expanded(
              flex: 3,
              child: Container(width: double.infinity, color: Colors.white),
            ),

            // Shimmer for content at the bottom
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Title placeholder
                    // Container(
                    //   width: MediaQuery.of(context).size.width * 0.7,
                    //   height: 24,
                    //   decoration: BoxDecoration(
                    //     color: Colors.white,
                    //     borderRadius: BorderRadius.circular(4),
                    //   ),
                    // ),
                    //const SizedBox(height: 8),

                    // Subtitle placeholder
                    // Container(
                    //   width: MediaQuery.of(context).size.width * 0.5,
                    //   height: 16,
                    //   decoration: BoxDecoration(
                    //     color: Colors.white,
                    //     borderRadius: BorderRadius.circular(4),
                    //   ),
                    // ),
                    // const SizedBox(height: 16),

                    // Button placeholder
                    // Container(
                    //   width: 120,
                    //   height: 40,
                    //   decoration: BoxDecoration(
                    //     color: Colors.white,
                    //     borderRadius: BorderRadius.circular(4),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      height: widget.height,
      color: Colors.grey[200],
      child: Center(
        child: Text(
          _errorMessage,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildBannerSlider() {
    return CarouselSlider.builder(
      itemCount: _banners.length,
      options: CarouselOptions(
        height: widget.height,
        viewportFraction: 1.0, // Full width
        enlargeCenterPage: false,
        autoPlay: false, // Disabled auto-slide
        scrollPhysics: const BouncingScrollPhysics(),
        pageSnapping: true,
      ),
      itemBuilder: (BuildContext context, int index, int realIndex) {
        return _buildBannerItem(_banners[index]);
      },
    );
  }

  Widget _buildBannerItem(BannerModel banner) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: widget.height,
      margin: EdgeInsets.zero, // No margin
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image with no rounded corners
          FadeInImage.memoryNetwork(
            placeholder: kTransparentImage,
            image: banner.imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: widget.height,
          ),

          // Banner content (title, subtitle, button)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                if (banner.title != null && banner.title!.isNotEmpty)
                  Text(
                    banner.title!,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 3,
                          color: Colors.black.withValues(
                            red: 0,
                            green: 0,
                            blue: 0,
                            alpha: 0.5,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                // Subtitle
                if (banner.subtitle != null && banner.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    banner.subtitle!,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 2,
                          color: Colors.black.withValues(
                            red: 0,
                            green: 0,
                            blue: 0,
                            alpha: 0.5,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                // Button
                if (banner.button != null &&
                    banner.button!.isNotEmpty &&
                    banner.buttonLink != null &&
                    banner.buttonLink!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (widget.onButtonPressed != null) {
                        widget.onButtonPressed!(banner.buttonLink!);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(banner.button!.toUpperCase()),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
