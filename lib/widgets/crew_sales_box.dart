import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/sale_item_model.dart';
import 'package:mea_mobile/screens/sale_item_detail_screen.dart';
import 'package:mea_mobile/services/sale_box/sale_box_service.dart';
import 'package:shimmer/shimmer.dart';

/// A widget that displays a grid of featured crew sales items on the home screen
class CrewSalesBox extends StatefulWidget {
  const CrewSalesBox({super.key});

  @override
  State<CrewSalesBox> createState() => _CrewSalesBoxState();
}

class _CrewSalesBoxState extends State<CrewSalesBox> {
  final SaleBoxService _saleBoxService = SaleBoxService();
  late Future<List<SaleItemModel>> _featuredItemsFuture;

  @override
  void initState() {
    super.initState();
    _loadFeaturedItems();
  }

  void _loadFeaturedItems() {
    _featuredItemsFuture = _fetchFeaturedItems();
  }

  Future<List<SaleItemModel>> _fetchFeaturedItems() async {
    try {
      final response = await _saleBoxService.getSaleItems(
        perPage: 6, // Only get 6 items
        featured: true, // Only get featured items
      );

      return response['items'];
    } catch (e) {
      rethrow;
    }
  }

  void _navigateToItemDetail(SaleItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaleItemDetailScreen(item: item),
        fullscreenDialog: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFEFEFEF),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and "See All" button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FutureBuilder<List<SaleItemModel>>(
                  future: _featuredItemsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Container(
                        width: 180,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            '/home',
                            (route) => false,
                            arguments: {'initialTabIndex': 1},
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 2,
                          ),
                          child: Text(
                            'Crew Sales Box',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.normal,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // Navigate to home screen with Explore tab (index 1) selected
                      // This matches how the bottom navigation bar's Explore button works
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/home',
                        (route) => false, // Remove all previous routes
                        arguments: {
                          'initialTabIndex': 1,
                        }, // Pass the Explore tab index as an argument
                      );
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: Text(
                        'SEE ALL',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Featured items grid
          FutureBuilder<List<SaleItemModel>>(
            future: _featuredItemsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildShimmerLoading();
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Error loading items: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                );
              }

              final items = snapshot.data ?? [];

              if (items.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No featured items available'),
                  ),
                );
              }

              return _buildSaleItemsGrid(items);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.9,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: 6, // Show 6 skeleton items
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Skeleton image
                  Container(
                    height: 120,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      color: Colors.white,
                    ),
                  ),

                  // Skeleton title
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 12,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 8),
                        Container(width: 80, height: 12, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSaleItemsGrid(List<SaleItemModel> items) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8, // Slightly increased but still providing enough height
        crossAxisSpacing: 16,
        mainAxisSpacing: 24, // Reduced vertical spacing between rows
      ),
      itemCount: items.length > 6 ? 6 : items.length, // Limit to 6 items
      itemBuilder: (context, index) {
        final item = items[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Square image container with white background
            GestureDetector(
              onTap: () => _navigateToItemDetail(item),
              child: SizedBox(
                width: double.infinity,
                // Use aspect ratio to ensure a perfect square
                child: AspectRatio(
                  aspectRatio: 1.0, // Perfect square
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Image.network(
                        item.imageUrls.isNotEmpty
                            ? item.imageUrls.first
                            : 'https://via.placeholder.com/120',
                        height: 140,
                        width: 140,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 120,
                            width: 120,
                            color: Colors.grey[100],
                            child: const Center(
                              child: Icon(
                                Icons.error_outline,
                                color: Colors.grey,
                                size: 30,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Item title outside the white container
            Padding(
              padding: const EdgeInsets.only(top: 8.0), // More spacing between image and text
              child: SizedBox(
                height: 32, // Reduced height for more compact layout
                child: Text(
                  item.title,
                  style: GoogleFonts.poppins(
                    fontSize: 13, // Slightly smaller font size
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                    height: 1.1, // Even tighter line height
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
