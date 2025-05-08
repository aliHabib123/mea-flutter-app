import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/models/sales_item_model.dart';
import 'package:mea_mobile/services/sales/sales_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/add_sale_item_dialog.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:shimmer/shimmer.dart';

class MySalesBoxScreen extends StatelessWidget {
  const MySalesBoxScreen({super.key});

  // Static method to get just the content without the wrapper
  static Widget getContent() {
    return const MySalesBoxContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'MY SALES BOX',
      selectedIndex: 0,
      // onBottomNavItemTapped: (index) {},
      onBottomNavItemTapped: (index) {
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child: getContent(),
    );
  }
}

class MySalesBoxContent extends StatefulWidget {
  const MySalesBoxContent({super.key});

  @override
  State<MySalesBoxContent> createState() => _MySalesBoxContentState();
}

class _MySalesBoxContentState extends State<MySalesBoxContent> {
  final SalesService _salesService = SalesService();
  late Future<List<SalesItemModel>> _salesItemsFuture;

  // Pagination variables
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  bool _hasMoreItems = true;
  List<SalesItemModel> _salesItems = [];

  @override
  void initState() {
    super.initState();
    _loadSalesItems();
  }

  Future<void> _loadSalesItems({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _currentPage = 1;
        _hasMoreItems = true;
        _salesItems = [];
      });
    }

    setState(() {
      // Use the sales service to fetch user sales items with pagination
      _salesItemsFuture = _salesService
          .getUserSalesItems(page: _currentPage, perPage: _itemsPerPage)
          .then((data) {
            // Convert the dynamic data to SalesItemModel objects
            final newItems =
                data.map<SalesItemModel>((json) {
                  return SalesItemModel.fromJson(json);
                }).toList();

            // Check if we've reached the end of the list
            if (newItems.length < _itemsPerPage) {
              _hasMoreItems = false;
            }

            // If refreshing, return just the new items, otherwise append them
            if (refresh) {
              return newItems;
            } else {
              _salesItems.addAll(newItems);
              return _salesItems;
            }
          });
    });
  }

  Future<void> _refreshSalesItems() async {
    await _loadSalesItems(refresh: true);
  }

  Future<void> _loadMoreItems() async {
    if (_hasMoreItems) {
      _currentPage++;
      await _loadSalesItems();
    }
  }

  void _showAddSalesItemDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddSaleItemDialog(),
      barrierDismissible: false,
      useSafeArea: false,
      barrierColor: Colors.transparent,
    ).then((_) {
      // Refresh the list after adding a new item
      _refreshSalesItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshSalesItems,
      color: AppTheme.meaRed,
      child: FutureBuilder<List<SalesItemModel>>(
        future: _salesItemsFuture,
        builder: (context, snapshot) {
          // Show loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Column(
              children: [
                // Add Sale Item button
                _buildAddSaleItemButton(),

                // Loading shimmer
                Expanded(child: _buildShimmerLoading()),
              ],
            );
          }

          // Show error state
          if (snapshot.hasError) {
            return Column(
              children: [
                // Add Sale Item button
                _buildAddSaleItemButton(),

                // Error message
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppTheme.meaRed,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading sales items',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _refreshSalesItems,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.meaRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              'Try Again',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          // Show empty state - without top button
          if (snapshot.hasData && snapshot.data!.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_bag,
                      color: Colors.grey,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Sales Items Found',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You haven\'t posted any items for sale yet.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _showAddSalesItemDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Add Your First Item',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Show items list with top button
          return Column(
            children: [
              // Add Sale Item button
              _buildAddSaleItemButton(),

              // Sales items list
              Expanded(child: _buildSalesItemsList(snapshot.data!)),

              const SizedBox(height: 140),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddSaleItemButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _showAddSalesItemDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.meaRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          minimumSize: const Size(double.infinity, 0),
        ),
        child: Text(
          'Add Sale Item',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSalesItemsList(List<SalesItemModel> salesItems) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          // User has scrolled to the end, load more items
          _loadMoreItems();
        }
        return true;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: salesItems.length + (_hasMoreItems ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < salesItems.length) {
            final item = salesItems[index];
            return _buildSalesItemCard(item);
          } else {
            // Show loading indicator at the bottom
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.meaRed),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildSalesItemCard(SalesItemModel item) {
    final currencyFormat = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Images
          if (item.imageUrls.isNotEmpty)
            SizedBox(
              height: 200,
              child: PageView.builder(
                itemCount: item.imageUrls.length,
                itemBuilder: (context, index) {
                  return Image.network(
                    item.imageUrls[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 40,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

          // Item details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Expanded(
                      child: Text(
                        item.title,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Price
                    Text(
                      currencyFormat.format(item.price),
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.meaGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Description
                Text(
                  item.description,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Status and date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Status
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(item.status).withAlpha(25),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getStatusColor(item.status).withAlpha(128),
                        ),
                      ),
                      child: Text(
                        _getStatusText(item.status),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getStatusColor(item.status),
                        ),
                      ),
                    ),
                    // Date
                    Text(
                      DateFormat('MMM d, yyyy').format(item.createdAt),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'sold':
        return AppTheme.meaBlue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'pending':
        return 'Pending Approval';
      case 'rejected':
        return 'Rejected';
      case 'sold':
        return 'Sold';
      default:
        return status.toUpperCase();
    }
  }
}

// The AddSalesItemDialog has been moved to a reusable widget in lib/widgets/add_sale_item_dialog.dart
