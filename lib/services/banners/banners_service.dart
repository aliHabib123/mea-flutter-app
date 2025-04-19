import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mea_mobile/models/banner_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';

class BannersService {
  final ApiService _apiService = ApiService();
  
  /// Fetches banners for a specific location
  Future<List<BannerModel>> getBannersByLocation(String locationSlug) async {
    try {
      final response = await _apiService.get('/api/banners/location/$locationSlug');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> bannerData = responseData['data'];
          return bannerData.map((banner) => BannerModel.fromJson(banner)).toList();
        } else {
          throw Exception('Failed to load banners: ${responseData['message'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('Failed to load banners: ${response.statusCode}');
      }
    } catch (e) {
      // For development, you might want to return mock data if the API is not available
      if (locationSlug == 'home-page-top') {
        return _getMockBanners();
      }
      throw Exception('Failed to load banners: $e');
    }
  }
  
  /// Returns mock banner data for development/testing
  List<BannerModel> _getMockBanners() {
    return [
      BannerModel(
        id: 1,
        image: 'banners/banner1.jpg',
        imageUrl: 'https://picsum.photos/800/400?random=1',
        title: 'Special Offers',
        subtitle: 'Exclusive deals for our loyal customers',
        button: 'VIEW OFFERS',
        buttonLink: 'offers:restaurants',
        bannerLocationId: 1,
        isActive: true,
        priority: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      BannerModel(
        id: 2,
        image: 'banners/banner2.jpg',
        imageUrl: 'https://picsum.photos/800/400?random=2',
        title: 'Experience Luxury',
        subtitle: 'Upgrade to Business Class',
        button: 'EXPLORE',
        buttonLink: 'screen:services',
        bannerLocationId: 1,
        isActive: true,
        priority: 4,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      BannerModel(
        id: 3,
        image: 'banners/banner3.jpg',
        imageUrl: 'https://picsum.photos/800/400?random=3',
        title: 'Discover New Destinations',
        subtitle: 'Explore our latest routes and travel options',
        button: 'LEARN MORE',
        buttonLink: 'screen:about-us',
        bannerLocationId: 1,
        isActive: true,
        priority: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
