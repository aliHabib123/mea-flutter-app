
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
}
