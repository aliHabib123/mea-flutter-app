import 'package:flutter/material.dart';
import 'package:mea_mobile/widgets/banner_slider.dart';
import 'package:mea_mobile/widgets/featured_offers.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _handleBannerButtonPress(String buttonLink) {
    print('Banner button pressed: $buttonLink');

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
          print('Unknown screen: $screenName');
      }
    }
    // Handle screen navigation with 'page:' prefix (alternative format)
    else if (buttonLink.startsWith('page:')) {
      final pageName = buttonLink.substring(5); // Remove 'page:' prefix

      // Convert page name to route path
      final routePath = '/$pageName';
      print('Navigating to route: $routePath');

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

  void _handleOfferTap(int offerId) {
    print('Offer tapped: $offerId');
    // Navigate to offers tab in the shell screen with the selected offer ID
    // Use the bottom navigation tab index 2 for offers
    setState(() {
      // Find the nearest Navigator and navigate to the shell screen with offers tab selected
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/home', // Navigate to home which contains the shell
        (route) => false, // Remove all previous routes
        arguments: {
          'initialTabIndex': 2, // Offers tab index
          'selectedOfferId': offerId, // Pass the selected offer ID
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        child: SingleChildScrollView(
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
              // Additional content can be added below the featured offers
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
