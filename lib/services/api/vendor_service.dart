import 'package:flutter/foundation.dart';
import 'package:mea_mobile/models/visit_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/auth/vendor_auth_service.dart';

/// Service for vendor-related API calls
class VendorService {
  final ApiService _apiService = ApiService();
  final VendorAuthService _authService = VendorAuthService();
  
  // Singleton pattern
  static final VendorService _instance = VendorService._internal();
  factory VendorService() => _instance;
  
  VendorService._internal();
  
  /// Log a vendor QR code scan event
  /// 
  /// [userId] is the ID of the user whose QR code was scanned
  Future<Map<String, dynamic>> logVendorScan(int userId) async {
    try {
      // Get current vendor from auth service
      final vendor = await _authService.getCurrentVendor();
      
      if (vendor == null) {
        throw Exception('Vendor not found or not authenticated');
      }
      
      // Make sure vendor ID is valid
      final vendorId = vendor.id;
      if (vendorId <= 0) {
        throw Exception('Invalid vendor ID');
      }
      
      // Prepare request data
      final data = {
        'user_id': userId,
        'vendor_id': vendor.id,
      };
      
      // Make API call
      final response = await _apiService.post('/api/vendor-scan', data: data);
      
      debugPrint('Vendor scan logged successfully: $response');
      return response;
    } catch (e) {
      debugPrint('Error logging vendor scan: $e');
      rethrow;
    }
  }

  /// Get the list of visits for the current vendor
  ///
  /// Returns a list of [VisitModel] objects and pagination info
  Future<Map<String, dynamic>> getVendorVisits({int page = 1}) async {
    try {
      // Get vendor token for authorization
      final token = await _authService.getToken();
      
      if (token == null || token.isEmpty) {
        throw Exception('Vendor not authenticated');
      }
      
      // Temporarily set the auth token for this request
      _apiService.setAuthToken(token);
      
      // Make API call to get visits
      final response = await _apiService.get(
        '/api/vendors/visits',
        queryParams: {'page': page.toString()},
      );
      
      // Reset token if we're in a mixed auth environment
      // This prevents vendor token from affecting user API calls
      _apiService.clearAuthToken();
      
      // Parse response data
      if (response['status'] == true && response.containsKey('data')) {
        // Parse visits data
        final List<dynamic> visitsJson = response['data'];
        final List<VisitModel> visits = visitsJson
            .map((visitJson) => VisitModel.fromJson(visitJson))
            .toList();
            
        // Get pagination info
        final pagination = response['pagination'] ?? {};
        
        return {
          'visits': visits,
          'pagination': pagination,
        };
      } else {
        throw Exception('Failed to fetch visits: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      debugPrint('Error fetching vendor visits: $e');
      
      // Return dummy data for development/testing if API fails
      if (kDebugMode) {
        debugPrint('Returning dummy visit data for development');
        
        final List<VisitModel> dummyVisits = [
          VisitModel(
            id: 123,
            fullName: 'Test User',
            phoneNumber: '1234567890',
            email: 'user@example.com',
            visitDate: DateTime.now().subtract(const Duration(days: 1)),
          ),
          VisitModel(
            id: 124,
            fullName: 'John Doe',
            phoneNumber: '9876543210',
            email: 'john@example.com',
            visitDate: DateTime.now(),
          ),
        ];
        
        return {
          'visits': dummyVisits,
          'pagination': {
            'total': 2,
            'per_page': 15,
            'current_page': 1,
            'last_page': 1,
          }
        };
      }
      
      rethrow;
    }
  }
}
