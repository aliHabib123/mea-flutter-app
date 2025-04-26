import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/screens/offer_details_screen.dart';
import 'package:mea_mobile/services/offers/offers_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/banner_slider.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:mea_mobile/widgets/crew_sales_box.dart';
import 'package:mea_mobile/widgets/featured_offers.dart';
import 'package:mea_mobile/widgets/featured_service_categories.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const HomeContent();
  }

  @override
  Widget build(BuildContext context) {
    return const MEAScreenWrapper(
      title: 'HOME',
      isHomeScreen: true,
      selectedIndex: 0,
      child: HomeContent(),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  void _handleBannerButtonPress(String buttonLink) {
    debugPrint('Banner button pressed: $buttonLink');

    // Handle screen navigation with 'screen:' prefix
    if (buttonLink.startsWith('screen:')) {
      final screenName = buttonLink.substring(7); // Remove 'screen:' prefix

      // Navigate to the specified screen
      switch (screenName) {
        case 'about-us':
          Navigator.of(context).pushReplacementNamed('/about-us');
          break;
        case 'offers':
          Navigator.of(context).pushReplacementNamed('/offers');
          break;
        case 'services':
          Navigator.of(context).pushReplacementNamed('/services');
          break;
        // Add more screen cases as needed
        default:
          debugPrint('Unknown screen: $screenName');
      }
    }
    // Handle screen navigation with 'page:' prefix (alternative format)
    else if (buttonLink.startsWith('page:')) {
      final pageName = buttonLink.substring(5); // Remove 'page:' prefix

      // Convert page name to route path
      final routePath = '/$pageName';
      debugPrint('Navigating to route: $routePath');

      // Navigate to the specified page
      Navigator.of(context).pushReplacementNamed(routePath);
    }
    // Handle offers with category
    else if (buttonLink.startsWith('offers:')) {
      final category = buttonLink.substring(7); // Remove 'offers:' prefix

      // Navigate to offers screen with category
      Navigator.of(
        context,
      ).pushReplacementNamed('/offers', arguments: {'category': category});
    }
  }

  void _handleOfferTap(int offerId) async {
    debugPrint('Offer tapped: $offerId');

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Fetch the offer details
      final offersService = OffersService();
      final offerPagination = await offersService.getOffers();
      final offers = offerPagination.offers;

      // Find the offer by ID
      final offer = offers.firstWhere(
        (offer) => offer.id == offerId,
        orElse: () => offers.first,
      );

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Navigate directly to offer details
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OfferDetailsScreen(offer: offer),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading offer details: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16, left: 8, right: 8),
            child: BannerSlider(
              locationSlug: 'home-page-top',
              height: 240,
              onButtonPressed: _handleBannerButtonPress,
            ),
          ),

          // Featured Offers Section
          FeaturedOffers(onOfferTap: _handleOfferTap),

          // Featured Service Categories Section
          const FeaturedServiceCategories(),

          // Add spacing between service categories and middle banner
          //const SizedBox(height: 6),

          // Middle Banner Section
          Padding(
            padding: const EdgeInsets.only(top: 16, left: 8, right: 8),
            child: BannerSlider(
              locationSlug: 'home-page-middle',
              height: 210,
              onButtonPressed: _handleBannerButtonPress,
            ),
          ),

          // Crew Sales Box Section
          const SizedBox(height: 40),
          const CrewSalesBox(),
          // const SizedBox(height: 24),

          // Loyalty Points Banner
          BlueInfoBanner(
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

          // Bottom spacing for navigation bar
          const SizedBox(height: 90),
        ],
      ),
    );
  }
}
