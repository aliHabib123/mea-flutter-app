import 'package:mea_mobile/services/api/api_service.dart';

class AnnualLeavesService {
  final ApiService _apiService = ApiService();

  AnnualLeavesService({required String apiKey, required String jwtToken}) {
    _apiService.setApiKey(apiKey);
    _apiService.setAuthToken(jwtToken);
  }

  Future<Map<String, dynamic>> getAnnualLeaves() async {
    final response = await _apiService.get('/api/annual-leaves');
    return response as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> submitAnnualLeave({
    required String startDate,
    required String endDate,
    String? notes,
  }) async {
    final body = {
      'start_date': startDate,
      'end_date': endDate,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    final response = await _apiService.post(
      '/api/annual-leaves',
      data: body,
    );
    return response as Map<String, dynamic>;
  }
  
  Future<Map<String, dynamic>> deleteAnnualLeave(int id) async {
    final response = await _apiService.delete('/api/annual-leaves/$id');
    return response as Map<String, dynamic>;
  }
}
