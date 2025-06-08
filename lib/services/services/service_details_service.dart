import 'package:flutter/foundation.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';

class ServiceDetailsService {
  final ApiService _apiService = ApiService();

  /// Submits a rating for a service
  /// 
  /// Takes a service ID and rating value (1-5)
  /// Returns the API response with updated rating information
  /// The ApiService will automatically handle authentication
  Future<Map<String, dynamic>> submitServiceRating(int serviceId, int rating, String? authToken) async {
    try {
      // Prepare request body
      final requestBody = {
        'rating': rating,
      };
      
      // The ApiService automatically handles authentication headers
      // and error handling through its interceptors
      final response = await _apiService.post(
        '/api/services/$serviceId/rate',
        data: requestBody,
      );
      
      if (kDebugMode) {
        print('Service Rating API Response: $response');
      }
      
      // Return the response data
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Error submitting service rating: $e');
      }
      
      // Rethrow as ApiException if it's not already one
      if (e is ApiException) {
        rethrow;
      } else {
        throw ApiException(
          statusCode: 0,
          message: 'Failed to submit rating: ${e.toString()}',
        );
      }
    }
  }

  /// Fetches services from the API, optionally filtered by category ID
  Future<List<ServiceModel>> getServices({
    int? categoryId,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      // Prepare query parameters
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      // Add category_id if provided
      if (categoryId != null) {
        queryParams['category_id'] = categoryId.toString();
      }

      // Make the API request using ApiService
      final response = await _apiService.get(
        '/api/services',
        queryParams: queryParams,
      );

      // Debug response
      if (kDebugMode) {
        print('Services API Response: $response');
      }

      // Parse response
      final serviceResponse = ServiceResponse.fromJson(response);
      if (serviceResponse.success) {
        return serviceResponse.data.data;
      } else {
        throw ApiException(
          statusCode: 200,
          message: 'Failed to load services: API returned success=false',
        );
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
