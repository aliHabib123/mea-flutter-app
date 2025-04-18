import 'package:flutter/material.dart';
import 'package:mea_mobile/models/service_category_model.dart';
import 'package:mea_mobile/services/services/services_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';


class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final ServicesService _servicesService = ServicesService();
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  List<ServiceCategoryModel> _serviceCategories = [];

  @override
  void initState() {
    super.initState();
    _loadServiceCategories();
  }

  Future<void> _loadServiceCategories() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final categories = await _servicesService.getServiceCategories();
      setState(() {
        _serviceCategories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Failed to load services. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Content area with banner included in the scrollable area
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadServiceCategories,
            child: _isLoading
                ? _buildLoadingState()
                : _hasError
                    ? _buildErrorState()
                    : _serviceCategories.isEmpty
                        ? _buildEmptyState()
                        : _buildServiceCategoriesGridView(),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCategoriesGridView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner image at the top of scrollable area
          Image.asset(
            'assets/images/service.jpg',
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),
          // Service categories grid
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildServiceCategoriesGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return SizedBox(
      height: 400,
      child: Center(
        child: CircularProgressIndicator(
          color: AppTheme.meaGreen,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return SizedBox(
      height: 400,
      child: Center(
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
              onPressed: _loadServiceCategories,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.category_outlined,
              size: 60,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'No services available at the moment',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadServiceCategories,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCategoriesGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 20,
          childAspectRatio: 0.75,
        ),
        itemCount: _serviceCategories.length,
        itemBuilder: (context, index) {
          final category = _serviceCategories[index];
          return _buildServiceCategoryItem(category);
        },
      ),
    );
  }

  Widget _buildServiceCategoryItem(ServiceCategoryModel category) {
    return Column(
      children: [
        // Circular image with moderate size
        Container(
          height: 90, // Moderate fixed height for the circle
          width: 90, // Moderate fixed width for the circle
          margin: const EdgeInsets.only(bottom: 8), // Moderate margin below the circle
          child: GestureDetector(
            onTap: () {
              // TODO: Navigate to service details
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Selected: ${category.name}'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipOval(
                child: (category.imageUrl.isNotEmpty)
                  ? Image.network(
                      category.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 24, // Smaller icon size
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                        size: 24, // Smaller icon size
                      ),
                    ),
              ),
            ),
          ),
        ),
        // Category name
        Text(
          category.name,
          style: const TextStyle(
            fontSize: 13, // Moderate font size
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // Small bottom margin for the entire item
        const SizedBox(height: 5),
      ],
    );
  }


}
