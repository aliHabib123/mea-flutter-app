import 'package:dio/dio.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';

class OffersService {
  // Use the API base URL from ApiConstants for consistency
  final String _baseUrl = ApiConstants.baseUrl;
  final Dio _dio = Dio();

  OffersService() {
    _dio.options.baseUrl = _baseUrl;

    // Add default headers
    _dio.options.headers = ApiConstants.headers;

    // Add logging interceptor if needed in debug mode
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
  }

  // Get all offers with pagination
  Future<OfferPagination> getOffers({
    int? page,
    int? categoryId,
    bool? featured,
    int? perPage,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) {
        queryParams['page'] = page;
      }
      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }
      if (featured != null) {
        queryParams['featured'] = featured ? 1 : 0;
      }
      if (perPage != null) {
        queryParams['per_page'] = perPage;
      }

      // Fetch offers with the given parameters
      final response = await _dio.get(
        '/api/offers',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return OfferPagination.fromJson(data['data']);
        } else {
          throw Exception('Failed to load offers: ${data['message']}');
        }
      } else {
        throw Exception('Failed to load offers: ${response.statusCode}');
      }
    } catch (e) {
      // Error handling for offers
      throw Exception('Failed to load offers: $e');
    }
  }

  // Get featured offers
  Future<OfferPagination> getFeaturedOffers({int perPage = 20}) async {
    return getOffers(featured: true, perPage: perPage);
  }

  // Get all offer categories
  Future<List<OfferCategory>> getCategories() async {
    try {
      // Fetch all active categories

      final response = await _dio.get('/api/offers/categories');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return (data['data'] as List)
              .map((category) => OfferCategory.fromJson(category))
              .toList();
        } else {
          throw Exception('Failed to load categories: ${data['message']}');
        }
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      // Error handling for categories
      throw Exception('Failed to load categories: $e');
    }
  }
}
