import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';

class ServiceDetailsService {
  final Dio _dio = Dio();

  /// Fetches services from the API, optionally filtered by category ID
  Future<List<ServiceModel>> getServices({
    int? categoryId,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      // Prepare headers
      final headers = {
        'X-API-Key': ApiConstants.apiKey,
      };

      // Prepare query parameters
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      // Add category_id if provided
      if (categoryId != null) {
        queryParams['category_id'] = categoryId.toString();
      }

      // Make the API request
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/api/services',
        options: Options(headers: headers),
        queryParameters: queryParams,
      );

      // Debug response
      if (kDebugMode) {
        print('Services API Response: ${response.data}');
      }

      // Parse response
      if (response.statusCode == 200) {
        final serviceResponse = ServiceResponse.fromJson(response.data);
        if (serviceResponse.success) {
          return serviceResponse.data.data;
        } else {
          throw Exception('Failed to load services: API returned success=false');
        }
      } else {
        throw Exception('Failed to load services: ${response.statusCode}');
      }
    } catch (e) {
      // Log the error
      if (kDebugMode) {
        print('Error fetching services: $e');
      }
      
      // Return empty list instead of throwing to prevent app crashes
      return [];
    }
  }
}
