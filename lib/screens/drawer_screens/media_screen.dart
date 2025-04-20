import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/models/media_model.dart';
import 'package:mea_mobile/screens/media_details_screen.dart';
import 'package:mea_mobile/services/media/media_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class MediaScreen extends StatelessWidget {
  const MediaScreen({super.key});
  
  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const MediaScreenContent();
  }

  @override
  Widget build(BuildContext context) {
    // This build method won't be used directly by the ShellScreen
    // It's here for consistency with other screens and for direct navigation if needed
    return const Scaffold(
      body: MediaScreenContent(),
    );
  }
}

class MediaScreenContent extends StatefulWidget {
  const MediaScreenContent({super.key});

  @override
  State<MediaScreenContent> createState() => _MediaScreenContentState();
}

class _MediaScreenContentState extends State<MediaScreenContent> {
  final MediaService _mediaService = MediaService();
  
  // Media data
  List<MediaModel> _mediaItems = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  
  // Pagination
  int _currentPage = 1;
  final int _perPage = 10;
  bool _hasMoreData = false;
  bool _isLoadingMore = false;
  
  // Category tabs
  final List<String> _categories = ['News', 'Events', 'Activities'];
  final List<String> _categorySlugs = ['news', 'events', 'activities'];
  String _selectedCategory = 'news'; // Default to News
  
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMediaItems();
    
    // Add scroll listener for pagination
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  // Scroll listener for pagination
  void _scrollListener() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      if (_hasMoreData && !_isLoadingMore) {
        _loadMoreMediaItems();
      }
    }
  }

  // Load initial media items
  Future<void> _loadMediaItems() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _hasError = false;
      _currentPage = 1;
    });

    try {
      final mediaPagination = await _mediaService.getMedia(
        page: _currentPage,
        perPage: _perPage,
        categorySlug: _selectedCategory,
      );
      
      if (!mounted) return;
      
      setState(() {
        _mediaItems = mediaPagination.media;
        _isLoading = false;
        _hasMoreData = mediaPagination.currentPage < mediaPagination.lastPage;
      });
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Failed to load media. Please try again.';
      });
    }
  }

  // Load more media items for pagination
  Future<void> _loadMoreMediaItems() async {
    if (_isLoadingMore || !mounted) return;
    
    setState(() {
      _isLoadingMore = true;
    });

    try {
      final nextPage = _currentPage + 1;
      final mediaPagination = await _mediaService.getMedia(
        page: nextPage,
        perPage: _perPage,
        categorySlug: _selectedCategory,
      );
      
      if (!mounted) return;
      
      setState(() {
        _mediaItems.addAll(mediaPagination.media);
        _currentPage = nextPage;
        _hasMoreData = mediaPagination.currentPage < mediaPagination.lastPage;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _isLoadingMore = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load more media: $e')),
        );
      }
    }
  }

  // Change category and reload media
  void _changeCategory(String categorySlug) {
    if (_selectedCategory != categorySlug) {
      setState(() {
        _selectedCategory = categorySlug;
      });
      _loadMediaItems();
    }
  }

  // Format date from API
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final formatter = DateFormat('MMM d, yyyy');
      return formatter.format(date);
    } catch (e) {
      return dateString;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Add spacing above tabs
        const SizedBox(height: 20),
        
        // Category filter tabs
        _buildCategoryFilters(),
        
        // Content area
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadMediaItems,
            child: _isLoading
                ? _buildLoadingState()
                : _hasError
                    ? _buildErrorState()
                    : _mediaItems.isEmpty
                        ? _buildEmptyState()
                        : _buildMediaList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters() {
    // Show skeleton loading when categories are loading
    if (_isLoading && _mediaItems.isEmpty) {
      return _buildCategorySkeleton();
    }

    return Container(
      height: 36, // Increased container height for more vertical space
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Category tabs
          ..._categories.asMap().entries.map((entry) {
            final index = entry.key;
            final category = entry.value;
            final categorySlug = _categorySlugs[index];
            
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 4.0,
              ),
              child: _buildCategoryTab(category, categorySlug),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  // Skeleton loading for category tabs
  Widget _buildCategorySkeleton() {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Container(
              height: 28,
              width: 80, // Fixed width for skeleton tabs
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              // Shimmer effect using animated opacity
              child: _buildShimmerEffect(),
            ),
          );
        }),
      ),
    );
  }
  
  // Shimmer effect for skeleton loading
  Widget _buildShimmerEffect() {
    // Create a simple shimmer effect using animated opacity
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(color: Colors.white.withOpacity(0.3)),
        );
      },
      onEnd: () {
        // Restart the animation by forcing a rebuild
        if (mounted) {
          setState(() {});
        }
      },
    );
  }
  
  Widget _buildCategoryTab(String categoryName, String categorySlug) {
    final isSelected = _selectedCategory == categorySlug;
    
    return GestureDetector(
      onTap: () => _changeCategory(categorySlug),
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
            categoryName.toUpperCase(),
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

  Widget _buildMediaList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
      itemCount: _mediaItems.length + (_hasMoreData ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _mediaItems.length) {
          return _buildLoadingMoreIndicator();
        }
        
        return _buildMediaCard(_mediaItems[index]);
      },
    );
  }

  Widget _buildMediaCard(MediaModel media) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16, top: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _navigateToMediaDetails(media),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Media image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Stack(
                children: [
                  // Image
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      media.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.image_not_supported, size: 40),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Gradient overlay for better text readability
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                          stops: const [0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                  
                  // Category badge
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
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
                  ),
                  
                  // Date at the bottom left
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Text(
                      _formatDate(media.date),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // Description
                  Text(
                    media.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  
                  // Read more button
                  Align(
                    alignment: Alignment.bottomRight,
                    child: TextButton(
                      onPressed: () => _navigateToMediaDetails(media),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.meaGreen,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(60, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'READ MORE',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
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

  void _navigateToMediaDetails(MediaModel media) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MediaDetailsScreen(media: media),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3, // Show 3 skeleton items
      itemBuilder: (context, index) => _buildSkeletonCard(),
    );
  }

  Widget _buildSkeletonCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Skeleton image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              height: 200,
              width: double.infinity,
              color: Colors.grey[300],
            ),
          ),
          
          // Skeleton content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Skeleton title
                Container(
                  height: 20,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Skeleton description lines
                Container(
                  height: 16,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 16,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 16,
                  width: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Skeleton button
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    height: 20,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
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

  Widget _buildLoadingMoreIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 60,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadMediaItems,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.meaGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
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
          const Icon(
            Icons.article_outlined,
            size: 60,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            'No ${_selectedCategory} available',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadMediaItems,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.meaGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}
