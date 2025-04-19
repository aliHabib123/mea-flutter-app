import 'package:http/http.dart' as http;
import 'package:mea_mobile/models/banner_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';

class BannersService {
  final ApiService _apiService = ApiService();
  
  /// Fetches banners for a specific location
  Future<List<BannerModel>> getBannersByLocation(String locationSlug) async {
    try {
      final response = await _apiService.get('/api/banners/location/$locationSlug');
      
      // The API service returns the parsed response data directly
      if (response is Map<String, dynamic> && 
          response['success'] == true && 
          response['data'] != null) {
        final List<dynamic> bannerData = response['data'];
        return bannerData.map((banner) => BannerModel.fromJson(banner)).toList();
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      throw Exception('Failed to load banners: $e');
    }
  }
  

}
