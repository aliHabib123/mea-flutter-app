import 'package:flutter/foundation.dart';
import 'package:mea_mobile/services/api/api_service.dart';

/// Service for handling contact form API calls
class ContactService {
  final ApiService _apiService = ApiService();

  /// Submit a new contact message
  /// 
  /// Returns a Map with success status and message
  Future<Map<String, dynamic>> submitContactMessage({
    required String name,
    required String email,
    required String mobile,
    required String message,
  }) async {
    try {
      final data = {
        'name': name,
        'email': email,
        'mobile': mobile,
        'message': message,
      };

      final response = await _apiService.post('/api/contact', data: data);
      
      return {
        'success': response['success'] ?? true,
        'message': response['message'] ?? 'Contact message submitted successfully',
        'data': response['data'],
      };
    } catch (e) {
      debugPrint('Error submitting contact message: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
