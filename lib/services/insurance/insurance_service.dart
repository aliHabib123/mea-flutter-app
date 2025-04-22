import 'package:mea_mobile/models/insurance_category_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';

class InsuranceService {
  final ApiService _apiService = ApiService();

  Future<List<InsuranceCategoryModel>> getInsuranceCategories() async {
    try {
      final response = await _apiService.get('/api/insurances/categories');
      
      if (response != null && response['success'] == true && response['data'] != null) {
        final List<dynamic> categoriesJson = response['data'];
        return categoriesJson
            .map((json) => InsuranceCategoryModel.fromJson(json))
            .toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Failed to load insurance categories: $e');
    }
  }

  Future<Map<String, dynamic>> getInsurances({
    int? categoryId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      Map<String, dynamic>? queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      
      if (categoryId != null) {
        queryParams['category_id'] = categoryId.toString();
      }

      final response = await _apiService.get(
        '/api/insurances',
        queryParams: queryParams,
      );

      return response ?? {'success': false, 'message': 'Failed to load insurances'};
    } catch (e) {
      throw Exception('Failed to load insurances: $e');
    }
  }
}
