import 'package:flutter/material.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';

// This is an example file showing how to use the BlueInfoBanner component
class BlueInfoBannerExample extends StatelessWidget {
  const BlueInfoBannerExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Example of loyalty points banner
        BlueInfoBanner(
          type: BannerType.loyalty,
          loyaltyPoints: 1500,
          onStartCollectingPressed: () {
            // Handle collecting points action
            print('Start collecting points pressed');
          },
        ),
        
        const SizedBox(height: 20),
        
        // Example of social media banner
        const BlueInfoBanner(
          type: BannerType.social,
        ),
      ],
    );
  }
}
