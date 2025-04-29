import 'dart:developer' as developer;
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mea_mobile/services/api/api_service.dart';

class SalesService {
  final ApiService _apiService = ApiService();

  /// Fetches all sales items for the current user
  /// 
  /// Parameters:
  /// - page: Page number for pagination (optional)
  /// - perPage: Number of items per page (optional)
  /// 
  /// Returns a List of sale items created by the authenticated user
  Future<List<dynamic>> getUserSalesItems({int page = 1, int perPage = 10}) async {
    try {
      final response = await _apiService.get(
        '/api/sale-box/items/my',
        queryParams: {
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );
      
      if (response['success'] == true && response['data'] != null) {
        // The API returns a paginated structure with items in data.data
        final paginationData = response['data'];
        
        if (paginationData['data'] != null && paginationData['data'] is List) {
          final List<dynamic> salesItemsJson = paginationData['data'];
          return salesItemsJson;
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to load sales items: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      developer.log('Error fetching sales items: $e');
      rethrow;
    }
  }

  /// Submits a new sales item
  /// 
  /// Parameters:
  /// - title: Title of the sales item
  /// - description: Description of the sales item
  /// - price: Price of the sales item
  /// - images: List of image files to upload
  /// - contactPhone: Optional contact phone number
  /// - contactEmail: Optional contact email
  /// - location: Optional location
  /// - saleCategoryId: Optional category ID
  /// 
  /// Returns a Map containing the response from the API
  Future<Map<String, dynamic>> submitSalesItem({
    required String title,
    required String description,
    required double price,
    required List<File> images,
    String? contactPhone,
    String? contactEmail,
    String? location,
    int? saleCategoryId,
  }) async {
    try {
      // Log the submission attempt
      developer.log('Submitting sales item: $title with ${images.length} images');
      
      // Create form data
      final formData = FormData();
      
      // Add text fields
      formData.fields.add(MapEntry('title', title));
      formData.fields.add(MapEntry('description', description));
      formData.fields.add(MapEntry('price', price.toString()));
      
      // Add optional fields if provided
      if (contactPhone != null && contactPhone.isNotEmpty) {
        formData.fields.add(MapEntry('contact_phone', contactPhone));
      }
      
      if (contactEmail != null && contactEmail.isNotEmpty) {
        formData.fields.add(MapEntry('contact_email', contactEmail));
      }
      
      if (location != null && location.isNotEmpty) {
        formData.fields.add(MapEntry('location', location));
      }
      
      if (saleCategoryId != null) {
        formData.fields.add(MapEntry('sale_category_id', saleCategoryId.toString()));
      }
      
      // Add image files with the correct field name 'images[]' to ensure it's treated as an array
      for (int i = 0; i < images.length; i++) {
        final file = images[i];
        final fileName = file.path.split('/').last;
        
        formData.files.add(
          MapEntry(
            'images[]',  // Using array notation for the field name
            await MultipartFile.fromFile(
              file.path,
              filename: fileName,
            ),
          ),
        );
      }
      
      // Make the API call using the existing ApiService
      final response = await _apiService.post(
        '/api/sale-box/items',
        data: formData,
      );
      
      // Return the response
      return response;
    } catch (e) {
      developer.log('Error submitting sales item: $e');
      rethrow;
    }
  }
  


}
