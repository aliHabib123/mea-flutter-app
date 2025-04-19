import 'package:flutter/material.dart';
import 'package:mea_mobile/widgets/banner_slider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _handleBannerButtonPress(String buttonLink) {
    print('Banner button pressed: $buttonLink');
    
    // Handle screen navigation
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
    // Handle offers with category
    else if (buttonLink.startsWith('offers:')) {
      final category = buttonLink.substring(7); // Remove 'offers:' prefix
      
      // Navigate to offers screen with category
      Navigator.of(context).pushReplacementNamed(
        '/offers',
        arguments: {'category': category},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, left: 8, right: 8),
              child: BannerSlider(
                locationSlug: 'home-page-top',
                height: 200,
                onButtonPressed: _handleBannerButtonPress,
              ),
            ),
            // Additional content can be added below the banner
            Expanded(child: Container()),
          ],
        ),
      ),
    );
  }
}
