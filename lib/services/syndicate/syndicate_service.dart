import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';

/// Service for handling syndicate-related API requests
class SyndicateService {
  final ApiService _apiService = ApiService();
  
  // Singleton pattern
  static final SyndicateService _instance = SyndicateService._internal();
  factory SyndicateService() => _instance;
  
  SyndicateService._internal();
  
  /// Register a new syndicate member
  Future<Map<String, dynamic>> registerSyndicate(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/api/syndicate-registrations', data: data);
      return response;
    } on ApiException catch (e) {
      // Rethrow with additional context if needed
      throw ApiException(
        statusCode: e.statusCode,
        message: e.message,
        data: e.data,
      );
    }
  }
  
  /// Get syndicate registration status
  Future<Map<String, dynamic>> getSyndicateStatus(String employmentNumber) async {
    try {
      final response = await _apiService.get(
        '/api/syndicate-registrations/status',
        queryParams: {'employment_number': employmentNumber},
      );
      return response;
    } on ApiException catch (e) {
      throw ApiException(
        statusCode: e.statusCode,
        message: e.message,
        data: e.data,
      );
    }
  }
}
