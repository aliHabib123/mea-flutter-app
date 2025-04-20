import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mea_mobile/models/media_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';

class MediaService {
  final Dio _dio = Dio();
  final AuthService _authService = AuthService();

  // Get media items with optional filters
  Future<MediaPaginationModel> getMedia({
    int page = 1,
    int perPage = 10,
    String? categorySlug,
    int? categoryId,
    bool? featured,
  }) async {
    try {
      // Get auth token
      final token = await _authService.getToken();
      
      // Set headers
      final headers = token != null 
          ? ApiConstants.headersWithToken(token)
          : ApiConstants.headers;
      
      // Build query parameters as Map<String, dynamic> to accept different types
      final Map<String, dynamic> queryParameters = {
        'page': page,
        'per_page': perPage,
      };
      
      // Add optional filters if provided
      if (categorySlug != null) {
        queryParameters['category_slug'] = categorySlug;
      }
      
      if (categoryId != null) {
        queryParameters['category_id'] = categoryId;
      }
      
      if (featured != null) {
        queryParameters['featured'] = featured ? 1 : 0; // Convert boolean to int
      }
      
      // Make API request
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/api/media',
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      
      // Debug the response
      debugPrint('Media response status: ${response.statusCode}');
      
      // Parse response
      if (response.statusCode == 200) {
        try {
          final mediaPagination = MediaPaginationModel.fromJson(response.data);
          return mediaPagination;
        } catch (parseError) {
          debugPrint('Error parsing media response: $parseError');
          throw Exception('Failed to parse media data');
        }
      } else {
        debugPrint('Media API error: ${response.statusCode}');
        throw Exception('Failed to load media');
      }
    } catch (e) {
      debugPrint('Error fetching media: $e');
      throw Exception('Failed to load media: $e');
    }
  }
  
  // Get media item by ID
  Future<MediaModel> getMediaById(int id) async {
    try {
      // Get auth token
      final token = await _authService.getToken();
      
      // Set headers
      final headers = token != null 
          ? ApiConstants.headersWithToken(token)
          : ApiConstants.headers;
      
      // Make API request
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/api/media/$id',
        options: Options(headers: headers),
      );
      
      // Parse response
      if (response.statusCode == 200) {
        try {
          final mediaData = response.data['data'];
          return MediaModel.fromJson(mediaData);
        } catch (parseError) {
          debugPrint('Error parsing media details: $parseError');
          throw Exception('Failed to parse media details');
        }
      } else {
        debugPrint('Media details API error: ${response.statusCode}');
        throw Exception('Failed to load media details');
      }
    } catch (e) {
      debugPrint('Error fetching media details: $e');
      throw Exception('Failed to load media details: $e');
    }
  }
}
