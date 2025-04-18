import 'package:flutter/material.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/services/offers/offers_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  final OffersService _offersService = OffersService();

  // Offers data
  List<OfferModel> _offers = [];
  List<OfferCategory> _categories = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String? _errorMessage;
  int? _activeCategoryId;
  int _currentPage = 1;
  int _lastPage = 1;
  String? _nextPageUrl;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreOffers();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      // Load categories
      final categories = await _offersService.getCategories();
      
      // Load offers
      final offersPagination = await _offersService.getOffers(
        page: 1,
        categoryId: _activeCategoryId,
      );

      setState(() {
        _categories = categories;
        _offers = offersPagination.offers;
        _currentPage = offersPagination.currentPage;
        _lastPage = offersPagination.lastPage;
        _nextPageUrl = offersPagination.nextPageUrl;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreOffers() async {
    if (_isLoadingMore || _currentPage >= _lastPage || _nextPageUrl == null) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final offersPagination = await _offersService.getOffers(
        page: _currentPage + 1,
        categoryId: _activeCategoryId,
      );

      setState(() {
        _offers.addAll(offersPagination.offers);
        _currentPage = offersPagination.currentPage;
        _lastPage = offersPagination.lastPage;
        _nextPageUrl = offersPagination.nextPageUrl;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _filterByCategory(int? categoryId) {
    if (_activeCategoryId == categoryId) return;

    setState(() {
      _activeCategoryId = categoryId;
      _offers = [];
      _currentPage = 1;
    });

    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Add spacing above tabs
        const SizedBox(height: 20),

        // Category filter tabs
        _buildCategoryFilters(),

        // Offers list
        Expanded(
          child:
              _isLoading
                  ? _buildLoadingState()
                  : _hasError
                  ? _buildErrorState()
                  : _offers.isEmpty
                  ? _buildEmptyState()
                  : _buildOffersList(),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters() {
    return Container(
      height: 36, // Increased container height for more vertical space
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // All category option
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: _buildCategoryChip('ALL', _activeCategoryId == null, () {
              _filterByCategory(null);
            }),
          ),
          // Other categories
          ..._categories.map((category) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: _buildCategoryChip(
                category.name.toUpperCase(),
                _activeCategoryId == category.id,
                () {
                  _filterByCategory(category.id);
                },
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    String label,
    bool isSelected,
    VoidCallback onPressed,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 28, // Taller height for better touch target
        margin: const EdgeInsets.symmetric(vertical: 0),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.meaGreen : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          // No shadow at all
        ),
        // Center the text vertically
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
              fontSize: 13, // Larger font size
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOffersList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16.0),
      itemCount: _offers.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _offers.length) {
          return _buildLoadingIndicator();
        }
        final offer = _offers[index];
        return _buildOfferCard(offer);
      },
    );
  }

  Widget _buildOfferCard(OfferModel offer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Offer image with badge
          Stack(
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.network(
                  offer.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.image_not_supported, size: 50),
                      ),
                    );
                  },
                ),
              ),

              // Badge
              if (offer.badgeText.isNotEmpty)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _hexToColor(offer.badgeBgColor),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      offer.badgeText,
                      style: TextStyle(
                        color: _hexToColor(offer.badgeTextColor),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

              // Company logo
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      offer.companyLogoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.business, size: 24),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Offer details
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  offer.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Description
                Text(
                  offer.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 16),

                // Redeem button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showRedeemDialog(offer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaRed,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('BOOK NOW'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No offers available',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          if (_activeCategoryId != null)
            TextButton(
              onPressed: () => _filterByCategory(null),
              child: const Text('View all offers'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Failed to load offers',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.red[400]),
              ),
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.meaRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Try Again'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loadData,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16.0),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  void _showRedeemDialog(OfferModel offer) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Book Offer'),
            content: Text('Would you like to book ${offer.title}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: () {
                  // TODO: Implement booking functionality
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${offer.title} booked successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: TextButton.styleFrom(foregroundColor: AppTheme.meaRed),
                child: const Text('BOOK'),
              ),
            ],
          ),
    );
  }
}
