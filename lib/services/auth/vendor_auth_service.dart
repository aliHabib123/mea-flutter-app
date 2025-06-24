import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mea_mobile/models/vendor_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';

/// Service for handling vendor authentication
class VendorAuthService {
  final ApiService _apiService = ApiService();

  // Keys for SharedPreferences
  static const String _vendorTokenKey = 'vendor_auth_token';
  static const String _vendorKey = 'vendor_data';

  // Singleton pattern
  static final VendorAuthService _instance = VendorAuthService._internal();
  factory VendorAuthService() => _instance;

  VendorAuthService._internal();

  /// Get the current vendor authentication token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_vendorTokenKey);
  }

  /// Save vendor authentication token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_vendorTokenKey, token);
    _apiService.setAuthToken(token); // Set token for API requests
  }

  /// Clear vendor authentication token
  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_vendorTokenKey);
    _apiService.clearAuthToken();
  }

  /// Save vendor data
  Future<void> _saveVendor(VendorModel vendor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_vendorKey, jsonEncode(vendor.toJson()));
  }

  /// Get the current vendor
  Future<VendorModel?> getCurrentVendor() async {
    final prefs = await SharedPreferences.getInstance();
    final vendorJson = prefs.getString(_vendorKey);
    
    if (vendorJson == null || vendorJson.isEmpty) {
      return null;
    }
    
    try {
      return VendorModel.fromJson(jsonDecode(vendorJson));
    } catch (e) {
      debugPrint('Error parsing vendor data: $e');
      return null;
    }
  }

  /// Login a vendor with email and password
  Future<VendorModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // Prepare login data
      final data = {'email': email, 'password': password};

      // Make login request
      final response = await _apiService.post('/api/vendors/login', data: data);

      // Check if login was successful
      if (response['status'] == true) {
        // Extract token and vendor data
        final token = response['token'];
        final vendorData = response['vendor'];

        // Parse the vendor data
        final vendor = VendorModel.fromJson(vendorData);

        // Save token and vendor data
        await _saveToken(token);
        await _saveVendor(vendor);

        return vendor;
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      debugPrint('Vendor login error: $e');
      rethrow;
    }
  }

  /// Logout the current vendor
  Future<void> logout() async {
    try {
      // Get token
      final token = await getToken();
      
      // If token exists, make logout request
      if (token != null) {
        try {
          // Make call to the vendor logout API
          // The Authorization header is automatically added by the API service
          // via the interceptor or the setAuthToken method we called earlier
          await _apiService.post('/api/vendors/logout');
          debugPrint('Vendor logged out successfully from API');
        } catch (e) {
          debugPrint('Error during vendor logout API call: $e');
          // Continue with local logout even if API call fails
        }
      }
      
      // Clear local data
      await _clearToken();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_vendorKey);
      
    } catch (e) {
      debugPrint('Error during vendor logout: $e');
      rethrow;
    }
  }

  /// Check if a vendor is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
