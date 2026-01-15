import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/models/search_result_model.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/models/media_model.dart';
import 'package:mea_mobile/models/reservation_model.dart';
import 'package:mea_mobile/models/sale_item_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/screens/offer_details_screen.dart';
import 'package:mea_mobile/screens/media_details_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/events_reservation_screen.dart';
import 'package:mea_mobile/screens/sale_item_detail_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/search/search_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class SearchResultsScreen extends StatefulWidget {
  final String searchQuery;

  const SearchResultsScreen({super.key, required this.searchQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final SearchService _searchService = SearchService();
  final AuthService _authService = AuthService();
  late Future<SearchResultModel> _searchResultsFuture;
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _performSearch();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _authService.getCurrentUser();
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _performSearch() {
    setState(() {
      _searchResultsFuture = _searchService.search(widget.searchQuery).then((
        response,
      ) {
        return SearchResultModel.fromJson(response);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'SEARCH RESULTS',
      selectedIndex: 0,
      user: _user, // Pass the user data to ensure drawer filter works
      onBottomNavItemTapped: (index) {
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child:
          _isLoading
              ? Center(child: CircularProgressIndicator(color: AppTheme.meaRed))
              : FutureBuilder<SearchResultModel>(
                future: _searchResultsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppTheme.meaRed),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              color: AppTheme.meaRed,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Search Error',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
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
                              onPressed: _performSearch,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.meaRed,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                              child: const Text(
                                'Try Again',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasData) {
                    final results = snapshot.data!;

                    // Check if no results found
                    if (results.counts.total == 0) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.search_off,
                                color: Colors.grey,
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No Results Found',
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'We couldn\'t find any matches for "${widget.searchQuery}"',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Try using different keywords or check for typos',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Show results with tabs
                    return Column(
                      children: [
                        // Search info
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Found ${results.counts.total} results for "${widget.searchQuery}"',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // Results count
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Text(
                            'Found ${results.counts.total} results',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),

                        // Combined results list
                        Expanded(child: _buildCombinedResultsList(results)),
                      ],
                    );
                  }

                  // Default fallback
                  return const Center(child: Text('Something went wrong'));
                },
              ),
    );
  }

  Widget _buildCombinedResultsList(SearchResultModel results) {
    final offers = results.results.offers;
    final mediaItems = results.results.media;
    final reservations = results.results.reservations;
    final saleItems = results.results.saleItems;

    // Check if all lists are empty
    if (offers.isEmpty &&
        mediaItems.isEmpty &&
        reservations.isEmpty &&
        saleItems.isEmpty) {
      return _buildEmptyTabContent('No results found matching your search');
    }

    // Create a list of all items with their type
    List<Map<String, dynamic>> combinedItems = [];

    // Add offers with type
    for (var offer in offers) {
      combinedItems.add({'type': 'offer', 'data': offer});
    }

    // Add media with type
    for (var media in mediaItems) {
      combinedItems.add({'type': 'media', 'data': media});
    }

    // Add reservations with type
    for (var reservation in reservations) {
      combinedItems.add({'type': 'reservation', 'data': reservation});
    }

    // Add sale items with type
    for (var saleItem in saleItems) {
      combinedItems.add({'type': 'sale_item', 'data': saleItem});
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: combinedItems.length,
      itemBuilder: (context, index) {
        final item = combinedItems[index];
        final type = item['type'];
        final data = item['data'];

        if (type == 'offer') {
          return _buildOfferCard(data);
        } else if (type == 'media') {
          return _buildMediaCard(data);
        } else if (type == 'reservation') {
          return _buildReservationCard(data);
        } else if (type == 'sale_item') {
          return _buildSaleItemCard(data);
        }

        return const SizedBox.shrink(); // Fallback
      },
    );
  }

  Widget _buildEmptyTabContent(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, color: Colors.grey, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for formatting dates
  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return '';
    }

    try {
      final date = DateTime.parse(dateString);
      final formatter = DateFormat('MMMM d, yyyy');
      return formatter.format(date);
    } catch (e) {
      return dateString;
    }
  }

  // Helper methods for navigation using direct MaterialPageRoute
  void _navigateToOfferDetails(
    BuildContext context,
    OfferSearchResultModel offer,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => OfferDetailsScreen(
              offer: OfferModel(
                id: offer.id,
                title: offer.title,
                subtitle: offer.subtitle,
                text: offer.text,
                imageUrl: offer.imageUrl,
                image: offer.image,
                badgeText: offer.badgeText,
                badgeTextColor: offer.badgeTextColor,
                badgeBgColor: offer.badgeBgColor,
                companyName: offer.companyName,
                companyLogo: offer.companyLogo,
                companyLogoUrl: offer.companyLogoUrl,
                companyPhone: offer.companyPhone,
                companyLocation: offer.companyLocation,
                companyMapUrl: offer.companyMapUrl,
                instagram: offer.instagram,
                isActive: offer.isActive,
                priority: offer.priority,
                createdAt: offer.createdAt,
                updatedAt: offer.updatedAt,
                categories:
                    offer.categories
                        .map(
                          (cat) => OfferCategory(
                            id: cat.id,
                            name: cat.name,
                            isActive: cat.isActive,
                            priority: cat.priority,
                            createdAt: cat.createdAt,
                            updatedAt: cat.updatedAt,
                          ),
                        )
                        .toList(),
              ),
            ),
      ),
    );
  }

  void _navigateToMediaDetails(
    BuildContext context,
    MediaSearchResultModel media,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => MediaDetailsScreen(
              media: MediaModel(
                id: media.id,
                title: media.title,
                description: media.description,
                imageUrl: media.image,
                image: media.image,
                date: media.date,
                category: MediaCategoryModel(
                  id: media.category?.id ?? 0,
                  name: media.category?.name ?? '',
                  slug: media.category?.slug ?? '',
                  isActive: true,
                  featured: false,
                  priority: 0,
                ),
                mediaCategoryId: media.categoryId,
                isActive: true,
                featured: false,
                priority: 0,
              ),
            ),
      ),
    );
  }

  void _navigateToEventDetails(
    BuildContext context,
    ReservationSearchResultModel event,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EventReservationDetailScreen(
              event: ReservationModel(
                id: event.id,
                title: event.title,
                description: event.description,
                imageUrl: event.image,
                seatmapImageUrl: event.seatmapImage,
                date: event.date ?? '',
                tables:
                    event.tables
                        .map(
                          (table) => ReservationTableModel(
                            id: table.id,
                            name: table.name,
                            capacity: table.capacity,
                            positionX: table.positionX,
                            positionY: table.positionY,
                          ),
                        )
                        .toList(),
              ),
            ),
      ),
    );
  }

  Widget _buildOfferCard(OfferSearchResultModel offer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to offer details
          _navigateToOfferDetails(context, offer);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  offer.imageUrl,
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
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge and company
                  Row(
                    children: [
                      // Badge
                      if (offer.badgeText.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.meaRed.withAlpha(25),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: AppTheme.meaRed.withAlpha(128),
                            ),
                          ),
                          child: Text(
                            offer.badgeText,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.meaRed,
                            ),
                          ),
                        ),

                      const Spacer(),

                      // Company
                      Text(
                        offer.companyName,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    offer.title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    offer.text,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaCard(MediaSearchResultModel media) {
    final formattedDate = _formatDate(media.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to media details
          _navigateToMediaDetails(context, media);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  media.image,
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
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date
                  if (formattedDate.isNotEmpty)
                    Text(
                      formattedDate,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    media.title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    media.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationCard(ReservationSearchResultModel reservation) {
    final formattedDate = _formatDate(reservation.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to event reservation details
          _navigateToEventDetails(context, reservation);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  reservation.image,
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
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date
                  if (formattedDate.isNotEmpty)
                    Text(
                      formattedDate,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    reservation.title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    reservation.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // View seatmap button
                  if (reservation.seatmapImage.isNotEmpty)
                    InkWell(
                      onTap: () {
                        _showSeatmapDialog(context, reservation.seatmapImage);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.map,
                              size: 16,
                              color: AppTheme.meaBlue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'View Seatmap',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.meaBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleItemCard(SaleItemSearchResultModel saleItem) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to sale item details
          _navigateToSaleItemDetails(context, saleItem);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child:
                    saleItem.imageUrls.isNotEmpty
                        ? Image.network(
                          saleItem.imageUrls[0],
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
                        )
                        : Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                        ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price and status
                  Row(
                    children: [
                      // Price
                      Text(
                        '\$${saleItem.price}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.meaRed,
                        ),
                      ),

                      const Spacer(),

                      // Status (Sold/Available)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              saleItem.isSold
                                  ? Colors.red.withAlpha(25)
                                  : Colors.green.withAlpha(25),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color:
                                saleItem.isSold
                                    ? Colors.red.withAlpha(128)
                                    : Colors.green.withAlpha(128),
                          ),
                        ),
                        child: Text(
                          saleItem.isSold ? 'Sold' : 'Available',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: saleItem.isSold ? Colors.red : Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    saleItem.title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    saleItem.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Location
                  if (saleItem.location.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            saleItem.location,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                  // Category
                  if (saleItem.category != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.category,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            saleItem.category!.name,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSaleItemDetails(
    BuildContext context,
    SaleItemSearchResultModel saleItem,
  ) {
    // Convert SaleItemSearchResultModel to SaleItemModel for the detail screen
    final item = SaleItemModel(
      id: saleItem.id,
      title: saleItem.title,
      description: saleItem.description,
      price: saleItem.price,
      contactPhone: saleItem.contactPhone,
      contactEmail: saleItem.contactEmail,
      location: saleItem.location,
      userId: saleItem.user?.id ?? 0,
      saleCategoryId: saleItem.category?.id ?? 0,
      images: [], // API doesn't provide original images array
      imageUrls: saleItem.imageUrls,
      isActive: true,
      isSold: saleItem.isSold,
      isFeatured: false,
      priority: 0,
      status: 'approved',
      createdAt: '',
      updatedAt: '',
      category:
          saleItem.category != null
              ? CategoryModel(
                id: saleItem.category!.id,
                name: saleItem.category!.name,
                slug: saleItem.category!.slug,
                description: saleItem.category!.description ?? '',
                imageUrl: saleItem.category!.imageUrl,
                isActive: true,
                featured: false,
                priority: 0,
                createdAt: '',
                updatedAt: '',
              )
              : null,
    );

    // Navigate to the detail screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaleItemDetailScreen(item: item),
        fullscreenDialog: false,
      ),
    );
  }

  void _showSeatmapDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            insetPadding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Seatmap',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7,
                    ),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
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
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
