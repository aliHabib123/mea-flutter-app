import 'package:flutter/foundation.dart';
import 'package:mea_mobile/services/api/api_service.dart';

/// Service for handling complaint-related API calls
class ComplaintService {
  final ApiService _apiService = ApiService();

  /// Submit a new complaint
  /// 
  /// Returns a Map with success status and message
  Future<Map<String, dynamic>> submitComplaint({
    required String name,
    required String title,
    required String email,
    required String mobile,
    required String complaint,
  }) async {
    try {
      final data = {
        'name': name,
        'title': title,
        'email': email,
        'mobile': mobile,
        'complaint': complaint,
      };

      final response = await _apiService.post('/api/complaints', data: data);
      
      return {
        'success': response['success'] ?? true,
        'message': response['message'] ?? 'Complaint submitted successfully',
        'data': response['data'],
      };
    } catch (e) {
      debugPrint('Error submitting complaint: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
