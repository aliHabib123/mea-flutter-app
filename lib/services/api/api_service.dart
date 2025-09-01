import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mea_mobile/services/logging/shipbook_service.dart';

/// Centralized API service for handling all HTTP requests
class ApiService {
  late final Dio _dio;

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        headers: ApiConstants.headers,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    // Add logging interceptor for debugging
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
    
    // Add auth token interceptor to ensure token is always included
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Get token from SharedPreferences for each request
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          
          // If token exists, add it to the request headers
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            debugPrint('Added auth token to request: ${options.uri}');
          } else {
            debugPrint('No auth token available for request: ${options.uri}');
          }
          
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          // Handle 401 errors (unauthorized)
          if (error.response?.statusCode == 401) {
            debugPrint('Received 401 unauthorized error: ${error.requestOptions.uri}');
            // You could implement token refresh logic here if needed
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Set auth token for authenticated requests
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Set X-API-Key for authenticated requests
  void setApiKey(String apiKey) {
    _dio.options.headers['X-API-Key'] = apiKey;
  }

  /// Clear auth token (for logout)
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// Helper method to handle API responses
  dynamic _handleResponse(Response response) {
    if (response.statusCode! >= 200 && response.statusCode! < 300) {
      return response.data;
    } else {
      String errorMessage = 'Unknown error occurred';

      // Try to extract a meaningful error message
      if (response.data is Map) {
        // Check for a direct message field
        if (response.data['message'] != null) {
          errorMessage = response.data['message'].toString();
        }
        // Check for error field (common in 401 responses)
        else if (response.data['error'] != null) {
          errorMessage = response.data['error'].toString();
        }
        // Check for the first validation error message
        else if (response.statusCode == 422 ||
            response.statusCode == 400 ||
            response.statusCode == 401) {
          // Look for validation errors directly in the response
          for (var entry in response.data.entries) {
            if (entry.value is List && entry.value.isNotEmpty) {
              errorMessage = entry.value.first.toString();
              break;
            } else if (entry.value is String) {
              errorMessage = entry.value.toString();
              break;
            }
          }

          // If no message found, check if errors are nested under 'errors' key
          if (errorMessage == 'Unknown error occurred' &&
              response.data['errors'] is Map) {
            for (var entry in response.data['errors'].entries) {
              if (entry.value is List && entry.value.isNotEmpty) {
                errorMessage = entry.value.first.toString();
                break;
              } else if (entry.value is String) {
                errorMessage = entry.value.toString();
                break;
              }
            }
          }
        }
      }

      throw ApiException(
        statusCode: response.statusCode ?? 0,
        message: errorMessage,
        data: response.data,
      );
    }
  }

  /// GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
  }) async {
    // Log the request
    ShipBookService.logRequest(endpoint, queryParams, method: 'GET');
    
    try {
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      // Log the success response
      ShipBookService.logResponse(endpoint, response.data, statusCode: response.statusCode);
      return _handleResponse(response);
    } on DioException catch (e) {
      // Log the error response
      if (e.response != null) {
        ShipBookService.logResponse(endpoint, e.response?.data, statusCode: e.response?.statusCode);
      } else {
        ShipBookService.logError(endpoint, e.message ?? 'Unknown error', stackTrace: e.stackTrace);
      }
      throw _handleDioError(e);
    }
  }

  /// POST request
  Future<dynamic> post(String endpoint, {dynamic data}) async {
    // Log the request
    ShipBookService.logRequest(endpoint, data is Map<String, dynamic> ? data : {'data': 'non-map data'}, method: 'POST');
    
    try {
      final response = await _dio.post(endpoint, data: data);
      // Log the success response
      ShipBookService.logResponse(endpoint, response.data, statusCode: response.statusCode);
      return _handleResponse(response);
    } on DioException catch (e) {
      // Log the error response
      if (e.response != null) {
        ShipBookService.logResponse(endpoint, e.response?.data, statusCode: e.response?.statusCode);
      } else {
        ShipBookService.logError(endpoint, e.message ?? 'Unknown error', stackTrace: e.stackTrace);
      }
      throw _handleDioError(e);
    }
  }

  /// POST multipart request with file uploads
  Future<dynamic> postMultipart(
    String endpoint, {
    required Map<String, dynamic> fields,
    Map<String, Uint8List>? files,
  }) async {
    // Log the request (only log fields, not binary file data)
    Map<String, dynamic> logFields = {...fields};
    if (files != null) {
      logFields['files'] = files.keys.map((key) => '$key (${files[key]?.length} bytes)').toList();
    }
    ShipBookService.logRequest(endpoint, logFields, method: 'POST_MULTIPART');
    
    try {
      // Create form data
      final formData = FormData();

      // Add text fields
      fields.forEach((key, value) {
        if (value != null) {
          formData.fields.add(MapEntry(key, value.toString()));
        }
      });

      // Add files if provided
      if (files != null) {
        files.forEach((key, bytes) {
          final fileName =
              '${key}_${DateTime.now().millisecondsSinceEpoch}.png';
          formData.files.add(
            MapEntry(
              key,
              MultipartFile.fromBytes(
                bytes,
                filename: fileName,
                contentType: MediaType('image', 'png'),
              ),
            ),
          );
        });
      }

      // Send request
      final response = await _dio.post(
        endpoint,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );
      
      // Log the success response
      ShipBookService.logResponse(endpoint, response.data, statusCode: response.statusCode);
      return _handleResponse(response);
    } on DioException catch (e) {
      // Log the error response
      if (e.response != null) {
        ShipBookService.logResponse(endpoint, e.response?.data, statusCode: e.response?.statusCode);
      } else {
        ShipBookService.logError(endpoint, e.message ?? 'Unknown error', stackTrace: e.stackTrace);
      }
      throw _handleDioError(e);
    }
  }

  /// PUT request
  Future<dynamic> put(String endpoint, {dynamic data}) async {
    // Log the request
    ShipBookService.logRequest(endpoint, data is Map<String, dynamic> ? data : {'data': 'non-map data'}, method: 'PUT');
    
    try {
      final response = await _dio.put(endpoint, data: data);
      // Log the success response
      ShipBookService.logResponse(endpoint, response.data, statusCode: response.statusCode);
      return _handleResponse(response);
    } on DioException catch (e) {
      // Log the error response
      if (e.response != null) {
        ShipBookService.logResponse(endpoint, e.response?.data, statusCode: e.response?.statusCode);
      } else {
        ShipBookService.logError(endpoint, e.message ?? 'Unknown error', stackTrace: e.stackTrace);
      }
      throw _handleDioError(e);
    }
  }

  /// DELETE request
  Future<dynamic> delete(String endpoint, {dynamic data}) async {
    // Log the request
    ShipBookService.logRequest(endpoint, data is Map<String, dynamic> ? data : {'data': 'non-map data'}, method: 'DELETE');
    
    try {
      final response = await _dio.delete(endpoint, data: data);
      // Log the success response
      ShipBookService.logResponse(endpoint, response.data, statusCode: response.statusCode);
      return _handleResponse(response);
    } on DioException catch (e) {
      // Log the error response
      if (e.response != null) {
        ShipBookService.logResponse(endpoint, e.response?.data, statusCode: e.response?.statusCode);
      } else {
        ShipBookService.logError(endpoint, e.message ?? 'Unknown error', stackTrace: e.stackTrace);
      }
      throw _handleDioError(e);
    }
  }

  /// Handle Dio errors
  ApiException _handleDioError(DioException e) {
    if (e.response != null) {
      // The server responded with a status code outside the 2xx range
      String errorMessage = 'Server error occurred';

      // Try to extract a meaningful error message
      if (e.response!.data is Map) {
        // Check for a direct message field
        if (e.response!.data['message'] != null) {
          errorMessage = e.response!.data['message'].toString();
        }
        // Check for error field (common in 401 responses)
        else if (e.response!.data['error'] != null) {
          errorMessage = e.response!.data['error'].toString();
        }
        // Check for the first validation error message
        else if (e.response!.statusCode == 422 ||
            e.response!.statusCode == 400 ||
            e.response!.statusCode == 401) {
          // Look for validation errors directly in the response
          for (var entry in e.response!.data.entries) {
            if (entry.value is List && entry.value.isNotEmpty) {
              errorMessage = entry.value.first.toString();
              break;
            } else if (entry.value is String) {
              errorMessage = entry.value.toString();
              break;
            }
          }

          // If no message found, check if errors are nested under 'errors' key
          if (errorMessage == 'Server error occurred' &&
              e.response!.data['errors'] is Map) {
            for (var entry in e.response!.data['errors'].entries) {
              if (entry.value is List && entry.value.isNotEmpty) {
                errorMessage = entry.value.first.toString();
                break;
              } else if (entry.value is String) {
                errorMessage = entry.value.toString();
                break;
              }
            }
          }
        }
      }

      // For debugging purposes
      // if (kDebugMode) {
      //   print(' content-type: ${e.response!.headers.map['content-type']}');
      //   print('Response Text:');
      //   print('${e.response!.data}');
      // }

      return ApiException(
        statusCode: e.response!.statusCode ?? 500,
        message: errorMessage,
        data: e.response!.data,
      );
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      // Timeout errors
      return ApiException(
        statusCode: 408,
        message: 'Connection timed out. Please check your internet connection.',
      );
    } else {
      // Other network errors
      return ApiException(
        statusCode: 0,
        message: e.message ?? 'Unknown error occurred',
      );
    }
  }
}
