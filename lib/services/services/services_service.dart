
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mea_mobile/models/service_category_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';

class ServicesService {
  final Dio _dio = Dio();
  final AuthService _authService = AuthService();

  // Fetch service categories
  Future<List<ServiceCategoryModel>> getServiceCategories() async {
    try {
      // Get auth token
      final token = await _authService.getToken();
      
      // Set headers
      final headers = token != null 
          ? ApiConstants.headersWithToken(token)
          : ApiConstants.headers;
      
      // Make API request
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/api/services/categories',
        options: Options(headers: headers),
      );
      
      // Debug the response
      debugPrint('Service categories response: ${response.data}');
      
      // Parse response
      if (response.statusCode == 200) {
        try {
          final responseData = ServiceCategoryResponse.fromJson(response.data);
          return responseData.data;
        } catch (parseError) {
          debugPrint('Error parsing service categories: $parseError');
          // Return empty list as fallback
          return [];
        }
      } else {
        debugPrint('Service categories API error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching service categories: $e');
      // Return empty list instead of throwing to avoid crashes
      return [];
    }
  }
  
  // Fetch featured service categories
  Future<List<ServiceCategoryModel>> getFeaturedServiceCategories({int perPage = 4}) async {
    try {
      // Get auth token
      final token = await _authService.getToken();
      
      // Set headers
      final headers = token != null 
          ? ApiConstants.headersWithToken(token)
          : ApiConstants.headers;
      
      // Make API request with query parameters
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/api/services/categories',
        queryParameters: {
          'featured': 1,
          'per_page': perPage,
        },
        options: Options(headers: headers),
      );
      
      // Debug the response structure
      debugPrint('Featured service categories response status: ${response.statusCode}');
      debugPrint('Response data type: ${response.data.runtimeType}');
      if (response.data is Map) {
        debugPrint('Response keys: ${(response.data as Map).keys.toList()}');
        if (response.data['data'] != null) {
          debugPrint('Data type: ${response.data['data'].runtimeType}');
          if (response.data['data'] is Map) {
            debugPrint('Data keys: ${(response.data['data'] as Map).keys.toList()}');
          }
        }
      }
      
      // Parse response
      if (response.statusCode == 200) {
        try {
          final responseData = ServiceCategoryResponse.fromJson(response.data);
          debugPrint('Parsed ${responseData.data.length} service categories');
          
          // Log each category for debugging
          for (var category in responseData.data) {
            debugPrint('Category: ${category.name}, ID: ${category.id}, Image: ${category.imageUrl}');
          }
          
          return responseData.data;
        } catch (parseError, stackTrace) {
          debugPrint('Error parsing featured service categories: $parseError');
          debugPrint('Stack trace: $stackTrace');
          // Return empty list as fallback
          return [];
        }
      } else {
        debugPrint('Featured service categories API error: ${response.statusCode}');
        return [];
      }
    } catch (e, stackTrace) {
      debugPrint('Error fetching featured service categories: $e');
      debugPrint('Stack trace: $stackTrace');
      // Return empty list instead of throwing to avoid crashes
      return [];
    }
  }
}
