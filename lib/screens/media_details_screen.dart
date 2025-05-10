import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/models/media_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:share_plus/share_plus.dart';

class MediaDetailsScreen extends StatelessWidget {
  final MediaModel media;

  const MediaDetailsScreen({super.key, required this.media});

  // Format date from API
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final formatter = DateFormat('MMMM d, yyyy');
      return formatter.format(date);
    } catch (e) {
      return dateString;
    }
  }

  // Share media content
  void _shareMedia(BuildContext context) {
    final String shareText =
        '${media.title}\n\n${media.description}\n\nRead more on MEA App';
    // Using SharePlus.instance.share with ShareParams as per documentation
    SharePlus.instance.share(
      ShareParams(text: shareText),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Custom navigation bar with back button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              child: Row(
                children: [
                  // Back button
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),

                  // Title
                  Expanded(
                    child: Text(
                      media.category.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Share button
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () => _shareMedia(context),
                  ),
                ],
              ),
            ),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Media image with padding
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Stack(
                        children: [
                          // Image with rounded corners
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: SizedBox(
                              width: double.infinity,
                              height: 250,
                              child: Image.network(
                                media.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: Icon(
                                        Icons.image_not_supported,
                                        size: 40,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // Date overlay
                          Positioned(
                            bottom: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(
                                  red: 0,
                                  green: 0,
                                  blue: 0,
                                  alpha: 0.7,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                _formatDate(media.date),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Media content
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            media.title,
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Category and date info
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.meaGreen,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  media.category.name,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(media.date),
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Description
                          Text(
                            media.description,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              height: 1.6,
                              color: Colors.black87,
                            ),
                          ),

                          // Additional content can be added here
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Share button in bottom right
      floatingActionButton: FloatingActionButton(
        onPressed: () => _shareMedia(context),
        backgroundColor: AppTheme.meaGreen,
        child: const Icon(Icons.share, color: Colors.white),
      ),
    );
  }
}
