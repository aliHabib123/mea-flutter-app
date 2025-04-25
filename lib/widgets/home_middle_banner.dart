import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class HomeMiddleBanner extends StatelessWidget {
  const HomeMiddleBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        color: AppTheme.meaGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.meaGreen.withOpacity(0.3), width: 1),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.white.withValues(
                        red: 255,
                        green: 255,
                        blue: 255,
                        alpha: 0.1,
                      ),
                      Colors.white.withValues(
                        red: 255,
                        green: 255,
                        blue: 255,
                        alpha: 0.05,
                      ),
                    ],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcOver,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: CustomPaint(
                    painter: DotPatternPainter(
                      dotColor: AppTheme.meaGreen.withOpacity(0.1),
                      dotSize: 3,
                      spacing: 20,
                    ),
                    child: Container(),
                  ),
                ),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Left side content
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Find Services Near You',
                        style: TextStyle(
                          color: AppTheme.meaGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Discover local services based on your location',
                        style: TextStyle(color: Colors.grey[700], fontSize: 12),
                      ),
                    ],
                  ),
                ),

                // Right side with button
                Expanded(
                  flex: 2,
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to location-based services
                        Navigator.pushReplacementNamed(
                          context,
                          '/home',
                          arguments: {'initialTabIndex': 3}, // Services tab
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'EXPLORE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter for dot pattern
class DotPatternPainter extends CustomPainter {
  final Color dotColor;
  final double dotSize;
  final double spacing;

  DotPatternPainter({
    required this.dotColor,
    required this.dotSize,
    required this.spacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = dotColor
          ..style = PaintingStyle.fill;

    final rows = (size.height / spacing).ceil();
    final cols = (size.width / spacing).ceil();

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        canvas.drawCircle(Offset(j * spacing, i * spacing), dotSize / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
