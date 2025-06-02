import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/insurance_category_model.dart';
import 'package:mea_mobile/services/insurance/insurance_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:url_launcher/url_launcher.dart';

class InsuranceScreen extends StatelessWidget {
  const InsuranceScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const InsuranceContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'INSURANCE',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class Insurance {
  final int id;
  final String name;
  final String phoneNumber;
  final String? location;

  Insurance({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.location,
  });

  factory Insurance.fromJson(Map<String, dynamic> json) {
    return Insurance(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phone_number'],
      location: json['location'],
    );
  }
}

class InsuranceContent extends StatefulWidget {
  const InsuranceContent({super.key});

  @override
  State<InsuranceContent> createState() => _InsuranceContentState();
}

class _InsuranceContentState extends State<InsuranceContent> {
  final InsuranceService _insuranceService = InsuranceService();
  List<Insurance> _insurances = [];
  List<InsuranceCategoryModel> _categories = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String? _errorMessage;
  int? _activeCategoryId;
  int _currentPage = 1;
  int _lastPage = 1;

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
      _loadMoreInsurances();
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
      final categories = await _insuranceService.getInsuranceCategories();

      // Set active category to first one if not already set
      if (_activeCategoryId == null && categories.isNotEmpty) {
        _activeCategoryId = categories.first.id;
      }

      // Load insurances
      final data = await _insuranceService.getInsurances(
        categoryId: _activeCategoryId,
        page: 1,
      );

      if (!mounted) return;

      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> insurancesJson = data['data'];
        final pagination = data['pagination'] as Map<String, dynamic>?;

        setState(() {
          _categories = categories;
          _insurances =
              insurancesJson.map((json) => Insurance.fromJson(json)).toList();
          _currentPage = pagination?['current_page'] ?? 1;
          _lastPage = pagination?['last_page'] ?? 1;
          _isLoading = false;
        });
      } else {
        setState(() {
          _categories = categories; // Still set categories even if empty
          _errorMessage = data['message'] ?? 'Nothing found';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreInsurances() async {
    if (_isLoadingMore || _currentPage >= _lastPage) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final data = await _insuranceService.getInsurances(
        categoryId: _activeCategoryId,
        page: _currentPage + 1,
      );

      if (!mounted) return;

      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> insurancesJson = data['data'];
        final pagination = data['pagination'] as Map<String, dynamic>?;

        setState(() {
          _insurances.addAll(
            insurancesJson.map((json) => Insurance.fromJson(json)).toList(),
          );
          _currentPage = pagination?['current_page'] ?? (_currentPage + 1);
          _lastPage = pagination?['last_page'] ?? _lastPage;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _filterByCategory(int? categoryId) {
    if (_activeCategoryId == categoryId) return;

    setState(() {
      _activeCategoryId = categoryId;
      _insurances = [];
      _currentPage = 1;
      _isLoading = true; // Show loading state when changing category
    });

    _loadData();
  }

  void _callInsurance(String phoneNumber) async {
    final Uri phoneUri = Uri.parse('tel:$phoneNumber');
    if (!await launchUrl(phoneUri)) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not call $phoneNumber')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: Column(
          children: [
            // Add spacing above tabs
            const SizedBox(height: 16),

            // Category filter tabs
            _buildCategoryFilters(),

            // Add spacing below tabs
            const SizedBox(height: 16),

            // Insurances list
            Expanded(
              child:
                  _isLoading
                      ? _buildLoadingState()
                      : _hasError
                      ? _buildErrorState()
                      : _insurances.isEmpty
                      ? _buildEmptyState()
                      : _buildInsurancesList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    // Show skeleton loading when categories are loading
    if (_isLoading && _categories.isEmpty) {
      return _buildCategorySkeleton();
    }

    return Container(
      height: 36, // Container height for vertical space
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Categories
          ..._categories.map((category) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 4.0,
              ),
              child: _buildCategoryChip(
                category.name.toUpperCase(),
                _activeCategoryId == category.id,
                () => _filterByCategory(category.id),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        margin: const EdgeInsets.symmetric(vertical: 0),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySkeleton() {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: List.generate(
          5,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
            child: Container(
              width: 80,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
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
          child: Container(
            color: Colors.white.withValues(
              red: 255,
              green: 255,
              blue: 255,
              alpha: 0.3,
            ),
          ),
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

  Widget _buildLoadingState() {
    return Column(
      children: [
        // Fixed table header
        Container(
          width: double.infinity,
          color: AppTheme.meaBlue,
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'NAME',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'LOCATION',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'PHONE',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),

        // Scrollable skeleton content
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              children: [
                // Skeleton rows
                for (int i = 0; i < 8; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1.0),
                    child: Container(
                      decoration: BoxDecoration(color: Colors.grey[300]),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12.0,
                        horizontal: 16.0,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Container(
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _buildShimmerEffect(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: Container(
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _buildShimmerEffect(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _buildShimmerEffect(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 48),
            SizedBox(height: 16),
            Text(
              'Error loading insurances',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaRed,
                foregroundColor: Colors.white,
              ),
              child: Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, color: Colors.blue, size: 48),
            SizedBox(height: 16),
            Text(
              'Nothing found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsurancesList() {
    return Column(
      children: [
        // Fixed table header
        Container(
          width: double.infinity,
          color: AppTheme.meaBlue,
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'NAME',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'LOCATION',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'PHONE',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),

        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Table rows
                for (var insurance in _insurances)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1.0),
                    child: _buildInsuranceRow(insurance),
                  ),

                // Loading more indicator
                if (_isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),

                // Bottom padding
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsuranceRow(Insurance insurance) {
    return InkWell(
      onTap: () => _callInsurance(insurance.phoneNumber),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFFEDEDED)),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                insurance.name.toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                insurance.location ?? '-',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                insurance.phoneNumber,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
