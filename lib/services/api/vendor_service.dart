import 'package:flutter/foundation.dart';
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
}
