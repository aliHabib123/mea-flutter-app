/// Custom exception for API errors
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic data;
  
  ApiException({
    required this.statusCode,
    required this.message,
    this.data,
  });
  
  @override
  String toString() => 'ApiException: [$statusCode] $message';
  
  /// Check if the error is due to validation errors
  /// Laravel can return validation errors with either 422 or 400 status codes
  bool get isValidationError => statusCode == 422 || statusCode == 400;
  
  /// Get validation errors as a map
  Map<String, List<String>> get validationErrors {
    if (isValidationError && data != null && data is Map) {
      final Map<String, List<String>> errors = {};
      // Always check for 'errors' key first
      if (data['errors'] is Map) {
        (data['errors'] as Map).forEach((key, value) {
          if (value is List) {
            errors[key] = List<String>.from(value);
          } else if (value is String) {
            errors[key] = [value];
          }
        });
        return errors;
      }
      // Fallback: check for top-level keys that are lists/strings (legacy)
      data.forEach((key, value) {
        if (value is List) {
          errors[key] = List<String>.from(value);
        } else if (value is String) {
          errors[key] = [value];
        }
      });
      return errors;
    }
    return {};
  }
}
