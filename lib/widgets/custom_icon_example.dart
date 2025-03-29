import 'package:flutter/material.dart';
import 'package:mea_mobile/utils/app_icons.dart';

/// An example widget demonstrating how to use custom icons in the MEA Mobile app.
class CustomIconExample extends StatelessWidget {
  const CustomIconExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Example of using an SVG icon
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // SVG icon with default size and color
            AppIcons.svg('home'),
            const SizedBox(width: 16),
            // SVG icon with custom size and color
            AppIcons.svg(
              'notifications',
              size: 32,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Example of using a PNG/JPEG image
        AppIcons.image(
          'logo.png',
          width: 120,
          height: 80,
        ),
      ],
    );
  }
}
