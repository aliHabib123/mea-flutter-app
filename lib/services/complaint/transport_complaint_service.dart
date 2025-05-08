import 'package:flutter/foundation.dart';
import 'package:mea_mobile/services/api/api_service.dart';

/// Service for handling transport complaint-related API calls
class TransportComplaintService {
  final ApiService _apiService = ApiService();

  /// Submit a new transport complaint
  /// 
  /// Returns a Map with success status and message
  Future<Map<String, dynamic>> submitTransportComplaint({
    required String type,
    required String driverName,
    required String date,
    required String time,
    required String flightNumber,
    required String description,
  }) async {
    try {
      final data = {
        'type': type,
        'driver_name': driverName,
        'date': date,
        'time': time,
        'flight_number': flightNumber,
        'description': description,
      };

      final response = await _apiService.post('/api/transport-complaints', data: data);
      
      return {
        'success': response['success'] ?? true,
        'message': response['message'] ?? 'Transport complaint submitted successfully',
        'data': response['data'],
      };
    } catch (e) {
      debugPrint('Error submitting transport complaint: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
