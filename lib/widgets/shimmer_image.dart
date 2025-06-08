import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerImage extends StatefulWidget {
  final String imageUrl;
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const ShimmerImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  @override
  State<ShimmerImage> createState() => _ShimmerImageState();
}

class _ShimmerImageState extends State<ShimmerImage> {
  bool _loading = true;
  bool _error = false;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.network(
      widget.imageUrl,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) {
          _loading = false;
          return _wrap(child);
        }
        if (frame == null && _loading && !_error) {
          return _wrap(_buildShimmer());
        }
        _loading = false;
        return _wrap(child);
      },
      errorBuilder: (context, error, stackTrace) {
        _loading = false;
        _error = true;
        return _wrap(
          Center(
            child: Icon(
              Icons.broken_image,
              color: Colors.grey.shade400,
              size: 40,
            ),
          ),
        );
      },
    );
    return image;
  }

  Widget _wrap(Widget child) {
    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: widget.width,
        height: widget.height,
        color: Colors.white,
      ),
    );
  }
}
