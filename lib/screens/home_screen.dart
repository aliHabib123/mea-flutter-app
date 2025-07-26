import 'package:flutter/material.dart';
import 'package:mea_mobile/util/ui_helper.dart';

import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/screens/offer_details_screen.dart';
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

  void _handleOfferTap(OfferModel offer) {
    debugPrint('Offer tapped: ${offer.id}');

    // Navigate directly to offer details without loading indicator or API call
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OfferDetailsScreen(offer: offer),
        ),
      );
    }
  }

  // Removed local _calculateBottomPadding method
  // Now using the shared UIHelper.calculateBottomPadding method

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

          const SizedBox(height: 20),
          // Featured Offers Section
          FeaturedOffers(onOfferTap: _handleOfferTap),
          const SizedBox(height: 16),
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
              showDots: true,
              onButtonPressed: _handleBannerButtonPress,
            ),
          ),

          // Crew Sales Box Section
          const SizedBox(height: 40),
          const CrewSalesBox(),
          // const SizedBox(height: 24),

          // Loyalty Points Banner
          BlueInfoBanner(type: BannerType.loyalty),

          // Bottom spacing for navigation bar - only add minimal padding if needed
          SizedBox(height: UIHelper.calculateBottomPadding(context)),
        ],
      ),
    );
  }
}
