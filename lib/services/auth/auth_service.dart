import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/api/api_service.dart';

/// Service for handling authentication
class AuthService {
  final ApiService _apiService = ApiService();
  
  // Keys for SharedPreferences
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  
  AuthService._internal();
  
  /// Get the current authentication token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
  
  /// Save authentication token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    _apiService.setAuthToken(token);
  }
  
  /// Clear authentication token
  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    _apiService.clearAuthToken();
  }
  
  /// Save user data
  Future<void> _saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }
  
  /// Get current user data
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return UserModel.fromJson(jsonDecode(userData));
    }
    return null;
  }
  
  /// Clear user data
  Future<void> _clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
  
  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }
  
  /// Register a new cabin crew user
  Future<UserModel> registerCabinCrew({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String staffNumber,
    required String username,
    required String mobile,
    required String address,
    required Uint8List? profilePicture,
    required Uint8List? signature,
  }) async {
    // Prepare fields for multipart form data
    final fields = {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'user_type': 'cabin-crew',
      'staff_number': staffNumber,
      'username': username,
      'mobile': mobile,
      'address': address,
    };
    
    // Prepare files for multipart form data if they exist
    final files = <String, Uint8List>{};
    
    if (profilePicture != null) {
      files['profile_picture'] = profilePicture;
    }
    
    if (signature != null) {
      files['signature'] = signature;
    }
    
    try {
      // Use multipart form data for registration
      final response = await _apiService.postMultipart(
        ApiConstants.register, 
        fields: fields,
        files: files.isNotEmpty ? files : null,
      );
      
      // Save token and user data
      final token = response['access_token'];
      final user = UserModel.fromJson(response['user']);
      
      await _saveToken(token);
      await _saveUser(user);
      
      return user;
    } catch (e) {
      rethrow;
    }
  }
  
  /// Login a user with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // Prepare login data
      final data = {
        'email': email,
        'password': password,
      };
      
      // Make login request
      final response = await _apiService.post(
        ApiConstants.login,
        data: data,
      );
      
      // Extract token and user data
      final token = response['access_token'];
      final user = UserModel.fromJson(response['user']);
      
      // Save token and user data
      await _saveToken(token);
      await _saveUser(user);
      
      return user;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  /// Logout the current user
  Future<void> logout() async {
    try {
      // Call logout API if token exists
      final token = await getToken();
      if (token != null) {
        // Make sure the API service has the token set for the request
        _apiService.setAuthToken(token);
        
        // Call the logout endpoint to invalidate the token on the server
        final response = await _apiService.post(ApiConstants.logout);
        debugPrint('Logout successful: ${response['message']}');
      }
    } catch (e) {
      debugPrint('Logout error: $e');
      // Continue with local logout even if API call fails
    } finally {
      // Always clear local data, even if the API call fails
      await _clearToken();
      await _clearUser();
      debugPrint('Local auth data cleared');
    }
  }
}
