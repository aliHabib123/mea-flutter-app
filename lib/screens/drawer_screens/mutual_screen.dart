import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:shimmer/shimmer.dart';

class MutualScreen extends StatelessWidget {
  const MutualScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const MutualContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'MUTUAL',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class MutualItem {
  final String name;
  final String staffNo;
  final String title;
  final String date;
  final String time;
  final String flightNo;
  final String description;
  final String? imageUrl;

  MutualItem({
    required this.name,
    required this.staffNo,
    required this.title,
    required this.date,
    required this.time,
    required this.flightNo,
    required this.description,
    this.imageUrl,
  });
}

class MutualContent extends StatefulWidget {
  const MutualContent({super.key});

  @override
  State<MutualContent> createState() => _MutualContentState();
}

class _MutualContentState extends State<MutualContent> {
  Future<List<MutualItem>> _fetchMutuals() async {
    final authService = AuthService();
    final user = await authService.getCurrentUser();
    final userType = user?.userTypeString ?? 'cabin-crew';

    final apiService = ApiService();
    final response = await apiService.get(
      '/api/mutuals',
      queryParams: {'user_type': userType},
    );

    final List<dynamic> data = response['data']['data'];
    return data
        .map(
          (item) => MutualItem(
            name: item['user_name'] ?? '',
            staffNo: item['staff_no'] ?? '',
            title: item['user_type'] ?? '',
            date:
                item['flight_date'] != null
                    ? item['flight_date'].toString().split('T').first
                    : '',
            time: item['flight_time'] ?? '',
            flightNo: item['flight_number'] ?? '',
            description: item['description'] ?? '',
            imageUrl: item['image'],
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: FutureBuilder<List<MutualItem>>(
        future: _fetchMutuals(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show shimmer placeholders while loading
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(3, (i) => _buildShimmerMutualCard(i + 1))
                  ..add(const SizedBox(height: 100)),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Failed to load mutuals'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No mutuals found'));
          }
          final mutualItems = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < mutualItems.length; i++)
                  _buildMutualCard(i + 1, mutualItems[i]),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMutualCard(int index, MutualItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: const Color(0xFFEDEDED),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 10.0,
            ),
            color: AppTheme.meaBlue,
            child: Text(
              'MUTUAL $index',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name row
                _buildInfoRow('NAME', item.name),
                const SizedBox(height: 8),

                // Staff No row
                _buildInfoRow('STAFF NO', item.staffNo),
                const SizedBox(height: 8),

                // Title row
                _buildInfoRow('TITLE', item.title),
                const SizedBox(height: 8),

                // Date row
                _buildInfoRow('DATE', item.date),
                const SizedBox(height: 8),

                // Time row
                _buildInfoRow('TIME', item.time),
                const SizedBox(height: 8),

                // Flight No row
                _buildInfoRow('FLIGHT NO.', item.flightNo),
                const SizedBox(height: 8),

                // Description row
                _buildInfoRow('DESCRIPTION', item.description),
                const SizedBox(height: 16),

                // Contact button and View Schedule link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        _launchWhatsApp('971527237615');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'CONTACT',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          showGeneralDialog(
                            context: context,
                            barrierDismissible: true,
                            barrierLabel: "Close",
                            pageBuilder: (context, _, __) {
                              return GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  color: Colors.black.withOpacity(0.95),
                                  width: double.infinity,
                                  height: double.infinity,
                                  child: Stack(
                                    children: [
                                      Center(
                                        child: InteractiveViewer(
                                          minScale: 0.5,
                                          maxScale: 4.0,
                                          child: Image.network(
                                            item.imageUrl!,
                                            fit: BoxFit.contain,
                                            width: double.infinity,
                                            height: double.infinity,
                                            loadingBuilder: (ctx, child, progress) {
                                              if (progress == null) return child;
                                              return Center(
                                                child: CircularProgressIndicator(value: progress.expectedTotalBytes != null ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes! : null),
                                              );
                                            },
                                            errorBuilder: (ctx, error, stack) => Container(
                                              color: Colors.grey[900],
                                              child: const Center(child: Icon(Icons.broken_image, color: Colors.white)),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 40,
                                        right: 30,
                                        child: IconButton(
                                          icon: const Icon(Icons.close, color: Colors.white, size: 32),
                                          onPressed: () => Navigator.of(context).pop(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        child: Text(
                          'View Schedule',
                          style: GoogleFonts.poppins(
                            color: AppTheme.meaBlue,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  // Shimmer card for loading state
  Widget _buildShimmerMutualCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: const Color(0xFFEDEDED),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            color: AppTheme.meaBlue,
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 18,
                width: 100,
                color: Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(7, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    height: 16,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                ),
              ))
              ..add(
                Align(
                  alignment: Alignment.centerLeft,
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 36,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Function to launch WhatsApp with the given phone number
  void _launchWhatsApp(String phoneNumber) async {
    final Uri whatsappUrl = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $whatsappUrl';
    }
  }
}
