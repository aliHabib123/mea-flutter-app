import 'package:flutter/material.dart';
import 'package:transparent_image/transparent_image.dart';

/// A static banner component that displays a single image
/// Used for displaying banners at the top of screens when we have a direct image URL
class StaticBanner extends StatelessWidget {
  final String imageUrl;
  final double height;
  final BoxFit fit;
  final Widget? child;

  const StaticBanner({
    super.key,
    required this.imageUrl,
    this.height = 200.0,
    this.fit = BoxFit.cover,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image with no rounded corners
          FadeInImage.memoryNetwork(
            placeholder: kTransparentImage,
            image: imageUrl,
            fit: fit,
            width: double.infinity,
            height: height,
            imageErrorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: height,
                color: Colors.grey[200],
                child: Center(
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.grey[400],
                    size: 40,
                  ),
                ),
              );
            },
          ),
          
          // Optional overlay content
          if (child != null) child!,
        ],
      ),
    );
  }
}
