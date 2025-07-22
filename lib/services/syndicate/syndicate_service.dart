import 'dart:io';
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
  
  /// Register a new syndicate member with signature file
  Future<Map<String, dynamic>> registerSyndicateWithSignature(
    Map<String, dynamic> data,
    File signatureFile,
  ) async {
    try {
      // Read the signature file as bytes
      final signatureBytes = await signatureFile.readAsBytes();
      
      // Handle the nested children array manually since the postMultipart
      // method doesn't handle nested structures
      Map<String, dynamic> flattenedData = {};
      
      // Copy all fields except 'children' directly
      for (var entry in data.entries) {
        if (entry.key != 'children') {
          flattenedData[entry.key] = entry.value;
        }
      }
      
      // Handle the children array if it exists
      if (data.containsKey('children')) {
        final List<Map<String, String>> children = data['children'];
        for (int i = 0; i < children.length; i++) {
          flattenedData['children[$i][name]'] = children[i]['name'];
          flattenedData['children[$i][date_of_birth]'] = children[i]['date_of_birth'];
        }
      }
      
      // Use the ApiService's postMultipart method
      final response = await _apiService.postMultipart(
        '/api/syndicate-registrations',
        fields: flattenedData,
        files: {
          'signature': signatureBytes,
        },
      );
      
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
}
