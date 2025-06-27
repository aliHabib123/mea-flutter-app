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
  /// Returns a list of [VisitModel] objects
  Future<List<VisitModel>> getVendorVisits() async {
    try {
      // Get current vendor from auth service
      final vendor = await _authService.getCurrentVendor();
      
      if (vendor == null) {
        throw Exception('Vendor not found or not authenticated');
      }
      
      // For now, return dummy data
      // In a real implementation, this would call:
      // final response = await _apiService.get('/api/vendor/${vendor.id}/visits');
      
      // Dummy data for development
      final List<VisitModel> dummyVisits = [
        VisitModel(
          id: 1,
          fullName: 'John Doe',
          phoneNumber: '+961 71 123 456',
          email: 'johndoe@example.com',
          visitDate: DateTime.now().subtract(const Duration(days: 2)),
        ),
        VisitModel(
          id: 2,
          fullName: 'Jane Smith',
          phoneNumber: '+961 70 987 654',
          email: 'janesmith@example.com',
          visitDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
        VisitModel(
          id: 3,
          fullName: 'Ahmed Hassan',
          phoneNumber: '+961 76 555 444',
          email: 'ahmed.h@example.com',
          visitDate: DateTime.now(),
        ),
        VisitModel(
          id: 4,
          fullName: 'Sarah Johnson',
          phoneNumber: '+961 03 222 333',
          email: 'sarah.j@example.com',
          visitDate: DateTime.now().subtract(const Duration(days: 3)),
        ),
        VisitModel(
          id: 5,
          fullName: 'Michael Brown',
          phoneNumber: '+961 71 888 999',
          email: 'michael.b@example.com',
          visitDate: DateTime.now().subtract(const Duration(days: 4)),
        ),
      ];
      
      return dummyVisits;
    } catch (e) {
      debugPrint('Error getting vendor visits: $e');
      rethrow;
    }
  }
}
