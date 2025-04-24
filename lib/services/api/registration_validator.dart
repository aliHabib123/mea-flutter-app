import 'dart:typed_data';
import 'api_service.dart';

class RegistrationValidator {
  /// Validates registration fields by calling the validation API with multipart/form-data.
  /// Throws ApiException on error (including validation errors).
  static Future<dynamic> validateRegistration({
    required Map<String, dynamic> fields,
    Uint8List? profilePicture,
    Uint8List? signature,
  }) async {
    final apiService = ApiService();
    final files = <String, Uint8List>{};
    if (profilePicture != null) files['profile_picture'] = profilePicture;
    if (signature != null) files['signature'] = signature;

    return await apiService.postMultipart(
      '/api/auth/validate-registration',
      fields: fields,
      files: files.isNotEmpty ? files : null,
    );
  }
}
