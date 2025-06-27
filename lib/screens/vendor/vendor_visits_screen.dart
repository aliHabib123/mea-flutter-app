import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/models/visit_model.dart';
import 'package:mea_mobile/services/api/vendor_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class VendorVisitsScreen extends StatefulWidget {
  const VendorVisitsScreen({super.key});

  @override
  State<VendorVisitsScreen> createState() => _VendorVisitsScreenState();
}

class _VendorVisitsScreenState extends State<VendorVisitsScreen> {
  final VendorService _vendorService = VendorService();
  bool _isLoading = true;
  List<VisitModel> _visits = [];
  String? _error;
  
  // Pagination variables
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMorePages = false;

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits({int page = 1, bool resetList = true}) async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
        if (resetList) {
          _visits = [];
        }
      });

      final response = await _vendorService.getVendorVisits(page: page);
      
      if (mounted) {
        // Extract visits from response
        final List<VisitModel> newVisits = response['visits'] ?? [];
        
        // Extract pagination info
        final pagination = response['pagination'] ?? {};
        final currentPage = pagination['current_page'] ?? 1;
        final lastPage = pagination['last_page'] ?? 1;
        
        setState(() {
          // If loading more data, append to existing list
          if (resetList) {
            _visits = newVisits;
          } else {
            _visits.addAll(newVisits);
          }
          
          // Update pagination state
          _currentPage = currentPage;
          _totalPages = lastPage;
          _hasMorePages = currentPage < lastPage;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load visits: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Visits'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.meaBlue,
        elevation: 1,
        automaticallyImplyLeading: false, // Remove back button
      ),
      body: RefreshIndicator(
        onRefresh: _loadVisits,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading && _visits.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null && _visits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: AppTheme.meaRed,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.meaRed,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadVisits,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.meaBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_visits.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 60,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No visits recorded yet',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      );
    }
    
    // Show visits with pagination controls
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _visits.length + (_hasMorePages ? 1 : 0),
            itemBuilder: (context, index) {
              // If we're at the last item and there are more pages, show loading indicator
              if (index == _visits.length && _hasMorePages) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(
                    child: _isLoading 
                      ? const CircularProgressIndicator() 
                      : ElevatedButton(
                          onPressed: _loadMoreVisits,
                          child: const Text('Load More'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.meaBlue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                  ),
                );
              }
              
              // Otherwise show visit item
              return _buildVisitCard(_visits[index]);
            },
          ),
        ),
        
        // Show pagination info at the bottom with extra padding to avoid FAB overlap
        if (_visits.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 70.0), // Added extra bottom padding
            child: Text(
              'Page $_currentPage of $_totalPages',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
      ],
    );
  }

  // Add missing method for loading more visits
  Future<void> _loadMoreVisits() async {
    if (_hasMorePages && !_isLoading) {
      await _loadVisits(page: _currentPage + 1, resetList: false);
    }
  }

  Widget _buildVisitCard(VisitModel visit) {
    // Format the date for display
    final formattedDate = DateFormat('MMM d, yyyy - h:mm a').format(visit.visitDate.toLocal());
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              visit.fullName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.email_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    visit.email,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  visit.phoneNumber,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  formattedDate,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
