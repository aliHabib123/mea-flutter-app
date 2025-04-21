import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/sale_item_model.dart';
import 'package:mea_mobile/screens/sale_item_detail_screen.dart';
import 'package:mea_mobile/services/sale_box/sale_box_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:developer' as developer;

/// A screen that displays cabin crew sales information
class CabinCrewSalesScreen extends StatelessWidget {
  const CabinCrewSalesScreen({super.key});

  /// Static method to get content without wrapping in MEAScreenWrapper
  /// This is used by the ShellScreen to avoid duplicate navigation bars
  static Widget getContent() {
    return const CabinCrewSalesContent();
  }

  @override
  Widget build(BuildContext context) {
    // This is intentionally empty as the content is provided by getContent()
    // and will be wrapped by the ShellScreen's navigation elements
    return const CabinCrewSalesContent();
  }
}

/// The content of the cabin crew sales screen without navigation elements
class CabinCrewSalesContent extends StatefulWidget {
  const CabinCrewSalesContent({super.key});

  @override
  State<CabinCrewSalesContent> createState() => _CabinCrewSalesContentState();
}

class _CabinCrewSalesContentState extends State<CabinCrewSalesContent> {
  final SaleBoxService _saleBoxService = SaleBoxService();
  late Future<Map<String, dynamic>> _saleItemsFuture;
  int _currentPage = 1;
  final int _perPage = 4; // Show 4 items per page as requested
  bool _isLoadingMore = false;
  List<SaleItemModel> _allItems = [];
  int _totalPages = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Initialize with an empty future that will be replaced when data is loaded
    _saleItemsFuture = Future.value({
      'items': <SaleItemModel>[],
      'current_page': 1,
      'last_page': 1,
      'total': 0,
    });
    _loadSaleItems();
  }

  Future<void> _loadSaleItems({bool loadMore = false}) async {
    if (loadMore) {
      if (_currentPage > _totalPages) return;
      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      final result = await _saleBoxService.getSaleItems(
        page: _currentPage,
        perPage: _perPage,
      );

      developer.log('Received sale items: ${result['items'].length}');
      final List<SaleItemModel> items = result['items'];

      setState(() {
        if (loadMore) {
          _allItems.addAll(items);
          _isLoadingMore = false;
        } else {
          _allItems = items;
        }

        _totalPages = result['last_page'];
      });

      // Update the future for the FutureBuilder
      _saleItemsFuture = Future.value(result);
    } catch (e) {
      developer.log('Error loading sale items: $e');
      setState(() {
        _isLoadingMore = false;
        // Set a completed future with an error
        _saleItemsFuture = Future.error(e);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading items: ${e.toString()}')),
        );
      }
    }
  }

  // No need for featured items as they'll come in order from the API

  Future<void> _loadNextPage() async {
    if (!_isLoadingMore && _currentPage < _totalPages) {
      setState(() {
        _currentPage++;
      });
      await _loadSaleItems(loadMore: true);
    }
  }

  Future<void> _refreshItems() async {
    // Save current scroll position
    final double scrollPosition = _scrollController.position.pixels;

    setState(() {
      _currentPage = 1;
    });
    await _loadSaleItems();

    // Restore scroll position after a small delay to allow rebuild
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(scrollPosition > 0 ? scrollPosition : 0);
        }
      });
    }
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    final whatsappUrl = "https://wa.me/$phoneNumber";
    final uri = Uri.parse(whatsappUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not launch WhatsApp')));
    }
  }

  void _navigateToItemDetail(SaleItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaleItemDetailScreen(item: item),
        // Use fullscreenDialog: false to maintain the standard navigation
        fullscreenDialog: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshItems,
      color: AppTheme.meaRed,
      displacement: 0, // Minimize displacement when refreshing
      edgeOffset: 0, // Start refresh indicator at the very top
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // No featured item at the top as requested

            // Add top padding
            const SizedBox(height: 20),

            FutureBuilder<Map<String, dynamic>>(
              future: _saleItemsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    _allItems.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(color: AppTheme.meaRed),
                    ),
                  );
                }

                if (snapshot.hasError && _allItems.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'Error loading items: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                if (_allItems.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No sale items available'),
                    ),
                  );
                }

                return Column(
                  children: [
                    _buildSaleItemsGrid(),

                    // Load more indicator
                    if (_isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.meaRed,
                          ),
                        ),
                      ),

                    // Load more button
                    if (_currentPage < _totalPages && !_isLoadingMore)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Center(
                          child: ElevatedButton(
                            onPressed: _loadNextPage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.meaRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              'LOAD MORE',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            // Loyalty banner at the bottom
            const BlueInfoBanner(type: BannerType.loyalty, loyaltyPoints: 0),

            // Bottom padding to avoid overlap with navigation bar
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleItemsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9, // Adjusted for new layout without price
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _allItems.length,
      itemBuilder: (context, index) {
        final item = _allItems[index];
        return GestureDetector(
          onTap: () => _navigateToItemDetail(item),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              // boxShadow: [
              //   BoxShadow(
              //     color: Colors.black.withOpacity(0.1),
              //     blurRadius: 4,
              //     offset: const Offset(0, 2),
              //   ),
              // ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Item image
                Stack(
                  children: [
                    Container(
                      height: 150, // Increased fixed height
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                        //color: Colors.grey[200],
                      ),
                      child: Center(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                          child: Image.network(
                            item.imageUrls.first,
                            height: 150,
                            width: double.infinity,
                            fit:
                                BoxFit
                                    .contain, // Changed to contain for proper centering
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 150,
                                color: Colors.grey[300],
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

                    // Featured badge
                    // Commented out as requested
                    /*
                    if (item.isFeatured)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.meaRed,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'FEATURED',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 8,
                            ),
                          ),
                        ),
                      ),
                    */
                  ],
                ),

                // Item details
                Padding(
                  padding: const EdgeInsets.all(1.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          item.title,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Removed price and other elements as requested
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
