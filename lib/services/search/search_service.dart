import 'dart:developer' as developer;
import 'package:mea_mobile/services/api/api_service.dart';

class SearchService {
  final ApiService _apiService = ApiService();

  /// Searches across offers, media, and reservations
  /// 
  /// Parameters:
  /// - query: The search term to look for (minimum 2 characters)
  /// 
  /// Returns the search results grouped by content type
  Future<Map<String, dynamic>> search(String query) async {
    try {
      if (query.length < 2) {
        throw Exception('Search query must be at least 2 characters');
      }

      final response = await _apiService.get(
        '/api/search',
        queryParams: {'query': query},
      );
      
      if (response['success'] == true) {
        return response;
      } else {
        throw Exception('Search failed: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      developer.log('Error performing search: $e');
      rethrow;
    }
  }
}
