import 'package:flutter/material.dart';
import 'package:shipbook_flutter/shipbook_flutter.dart';

/// ShipBookService handles all logging operations for the application
/// using the ShipBook logging platform.
class ShipBookService {
  static final ShipBookService _instance = ShipBookService._internal();
  static bool _isInitialized = false;

  // API keys from ShipBook dashboard
  static const String _appId = '620d81a2af8e7908bec4207d';
  static const String _appKey = 'e6b4c261a1b83261461b638b71ea4923';

  /// Factory constructor to return the singleton instance
  factory ShipBookService() {
    return _instance;
  }

  /// Private constructor used by the factory constructor
  ShipBookService._internal();

  /// Initialize ShipBook with the provided app ID and app key
  Future<void> initialize() async {
    if (!_isInitialized) {
      try {
        await Shipbook.start(_appId, _appKey);
        _isInitialized = true;
        getLogger('ShipBookService').i('ShipBook initialized successfully');
      } catch (e) {
        debugPrint('Failed to initialize ShipBook: $e');
      }
    }
  }

  /// Get a logger instance for the specified module
  static dynamic getLogger(String moduleName) {
    return Shipbook.getLogger(moduleName);
  }

  /// Log API request details
  static void logRequest(
    String endpoint,
    Map<String, dynamic>? params, {
    String? method,
  }) {
    final logger = getLogger('API_Request');
    logger.i('REQUEST | ${method ?? 'GET'} | $endpoint | Params: $params');
  }

  /// Log API response details
  static void logResponse(
    String endpoint,
    dynamic response, {
    int? statusCode,
  }) {
    final logger = getLogger('API_Response');

    // Log different levels based on status code
    if (statusCode != null) {
      if (statusCode >= 200 && statusCode < 300) {
        // Success
        logger.i(
          'RESPONSE | $endpoint | Status: $statusCode | Data: $response',
        );
      } else if (statusCode >= 400 && statusCode < 500) {
        // Client error
        logger.w(
          'RESPONSE | $endpoint | Status: $statusCode | Error: $response',
        );
      } else if (statusCode >= 500) {
        // Server error
        logger.e(
          'RESPONSE | $endpoint | Status: $statusCode | Error: $response',
        );
      } else {
        // Other status codes
        logger.i(
          'RESPONSE | $endpoint | Status: $statusCode | Data: $response',
        );
      }
    } else {
      // No status code provided, just log the response
      logger.i('RESPONSE | $endpoint | Data: $response');
    }
  }

  /// Log API error details
  static void logError(
    String endpoint,
    dynamic error, {
    StackTrace? stackTrace,
  }) {
    final logger = getLogger('API_Error');
    logger.e('ERROR | $endpoint | ${error.toString()}', stackTrace);
  }
}
