import 'package:dio/dio.dart';
import 'package:mea_mobile/models/sale_item_model.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'dart:developer' as developer;

/// Service for handling sale box related API calls
class SaleBoxService {
  final ApiService _apiService = ApiService();
  
  /// Get all sale items with pagination
  Future<Map<String, dynamic>> getSaleItems({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    bool? featured,
    int? userId,
  }) async {
    try {
      // Build query parameters
      final Map<String, dynamic> queryParams = {
        'page': page,
        'per_page': perPage,
      };
      
      // Add optional parameters if provided
      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }
      
      if (featured != null) {
        queryParams['featured'] = featured ? 1 : 0;
      }
      
      if (userId != null) {
        queryParams['user_id'] = userId;
      }
      
      // Make API request
      final response = await _apiService.get(
        '/api/sale-box/items',
        queryParams: queryParams,
      );
      
      // Log the response for debugging
      developer.log('Response from API: $response');
      
      // Check if the response has the expected structure
      if (response is Map && response['success'] == true) {
        // Parse the pagination data
        final paginationData = response['data'];
        
        // Extract items and convert to models
        final List<dynamic> itemsData = paginationData['data'] ?? [];
        final List<SaleItemModel> items = itemsData
            .map((item) => SaleItemModel.fromJson(item))
            .toList();
        
        // Return pagination info and items
        return {
          'items': items,
          'current_page': paginationData['current_page'] ?? 1,
          'last_page': paginationData['last_page'] ?? 1,
          'total': paginationData['total'] ?? 0,
        };
      } else {
        throw ApiException(
          message: response is Map ? (response['message'] ?? 'Failed to get sale items') : 'Invalid response format',
          statusCode: 0,
        );
      }
    } on DioException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        statusCode: e.response?.statusCode ?? 0,
      );
    } catch (e) {
      throw ApiException(
        message: 'Unexpected error: $e',
        statusCode: 0,
      );
    }
  }
  
  /// Get sale item details by ID
  Future<SaleItemModel> getSaleItemById(int id) async {
    try {
      // Make API request
      final response = await _apiService.get(
        '/api/sale-box/items/$id',
      );
      
      // Log the response for debugging
      developer.log('Response from API for item $id: $response');
      
      // Check if the response has the expected structure
      if (response is Map && response['success'] == true) {
        return SaleItemModel.fromJson(response['data']);
      } else {
        throw ApiException(
          message: response is Map ? (response['message'] ?? 'Failed to get sale item details') : 'Invalid response format',
          statusCode: 0,
        );
      }
    } on DioException catch (e) {
      developer.log('DioException when getting item $id: ${e.message}');
      throw ApiException(
        message: 'Network error: ${e.message}',
        statusCode: e.response?.statusCode ?? 0,
      );
    } catch (e) {
      developer.log('Unexpected error when getting item $id: $e');
      throw ApiException(
        message: 'Error getting sale item details: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
}
