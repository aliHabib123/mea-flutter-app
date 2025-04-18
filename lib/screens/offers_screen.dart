import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  // Sample offer data
  final List<OfferModel> _offers = [
    OfferModel(
      id: '1',
      title: 'Exclusive Crew Discount',
      description: '25% off on all MEA duty-free purchases during April',
      imageUrl: 'assets/images/offers/duty_free.jpg',
      validUntil: DateTime(2025, 4, 30),
      discount: '25%',
      category: 'Shopping',
    ),
    OfferModel(
      id: '2',
      title: 'Wellness Package',
      description: 'Special rates at premium spas and wellness centers',
      imageUrl: 'assets/images/offers/wellness.jpg',
      validUntil: DateTime(2025, 5, 15),
      discount: '30%',
      category: 'Wellness',
    ),
    OfferModel(
      id: '3',
      title: 'Hotel Partner Discount',
      description: 'Exclusive rates at partner hotels worldwide',
      imageUrl: 'assets/images/offers/hotel.jpg',
      validUntil: DateTime(2025, 6, 30),
      discount: '20%',
      category: 'Accommodation',
    ),
    OfferModel(
      id: '4',
      title: 'Crew Restaurant Deal',
      description: 'Special menu prices at select restaurants',
      imageUrl: 'assets/images/offers/restaurant.jpg',
      validUntil: DateTime(2025, 5, 31),
      discount: '15%',
      category: 'Dining',
    ),
    OfferModel(
      id: '5',
      title: 'Car Rental Offer',
      description: 'Discounted rates with our car rental partners',
      imageUrl: 'assets/images/offers/car_rental.jpg',
      validUntil: DateTime(2025, 7, 15),
      discount: '10%',
      category: 'Transportation',
    ),
  ];

  // Active filter category (null means show all)
  String? _activeCategory;

  // Get unique categories from offers
  List<String> get _categories {
    final categories = _offers.map((offer) => offer.category).toSet().toList();
    categories.sort();
    return categories;
  }

  // Filtered offers based on active category
  List<OfferModel> get _filteredOffers {
    if (_activeCategory == null) {
      return _offers;
    }
    return _offers.where((offer) => offer.category == _activeCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Add spacing above tabs
        const SizedBox(height: 20),

        // Category filter chips
        _buildCategoryFilters(),

        // Offers list
        Expanded(
          child:
              _filteredOffers.isEmpty ? _buildEmptyState() : _buildOffersList(),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // "ALL" tab
          _buildCategoryTab('ALL', null),

          // Category tabs
          ..._categories.map(
            (category) => _buildCategoryTab(category.toUpperCase(), category),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTab(String label, String? category) {
    final isSelected =
        category == _activeCategory ||
        (category == null && _activeCategory == null);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _activeCategory = category;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.meaGreen : Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOffersList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredOffers.length,
      itemBuilder: (context, index) {
        final offer = _filteredOffers[index];
        return _buildOfferCard(offer);
      },
    );
  }

  Widget _buildOfferCard(OfferModel offer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Offer image with discount badge
          Stack(
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    'assets/images/placeholder.png', // Fallback to placeholder
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Discount badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.meaRed,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    offer.discount,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              // Category label
              Positioned(
                bottom: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    offer.category,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),

          // Offer details
          Padding(
            padding: const EdgeInsets.all(16),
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
                  offer.description,
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),

                const SizedBox(height: 12),

                // Valid until
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Valid until ${_formatDate(offer.validUntil)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // View details button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showOfferDetails(offer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('View Details'),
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
          Icon(Icons.local_offer_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No offers available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _activeCategory != null
                ? 'No offers in the $_activeCategory category'
                : 'Check back soon for new offers',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showOfferDetails(OfferModel offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.9,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            expand: false,
            builder: (context, scrollController) {
              return SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Close handle
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 8),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    // Image
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        'assets/images/placeholder.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category and discount
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  offer.category,
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.meaRed,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  offer.discount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Title
                          Text(
                            offer.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Valid until
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Valid until ${_formatDate(offer.validUntil)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Description
                          const Text(
                            'Description',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            offer.description,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[800],
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Terms and conditions
                          const Text(
                            'Terms & Conditions',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            '• Offer valid for MEA staff only\n'
                            '• Must present staff ID to redeem\n'
                            '• Cannot be combined with other offers\n'
                            '• Valid until ${_formatDate(offer.validUntil)}\n'
                            '• Subject to availability',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 30),

                          // Redeem button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _showRedeemDialog(offer);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.meaRed,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Redeem Offer',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
            },
          ),
    );
  }

  void _showRedeemDialog(OfferModel offer) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Redeem Offer'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.meaGreen,
                  size: 60,
                ),
                const SizedBox(height: 16),
                Text(
                  'You\'ve successfully redeemed the "${offer.title}" offer!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Show this screen to the merchant to receive your ${offer.discount} discount.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class OfferModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime validUntil;
  final String discount;
  final String category;

  OfferModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.validUntil,
    required this.discount,
    required this.category,
  });
}
