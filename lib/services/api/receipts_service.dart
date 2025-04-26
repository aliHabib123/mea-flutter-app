import 'dart:io';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/api/api_constants.dart';

class ReceiptsService {
  /// Uploads a receipt image to /api/receipts
  /// [imageFile] is the File of the image to upload
  /// [bearerToken] and [apiKey] are required for authentication
  static Future<dynamic> uploadReceipt({required File imageFile}) async {
    final apiService = ApiService();
    // Retrieve bearer token from AuthService
    final String? bearerToken = await AuthService().getToken();
    if (bearerToken == null) {
      throw Exception('User not authenticated.');
    }
    apiService.setAuthToken(bearerToken);
    apiService.setApiKey(ApiConstants.apiKey);

    final bytes = await imageFile.readAsBytes();
    final files = {'image': bytes};
    return await apiService.postMultipart(
      '/api/receipts',
      fields: {},
      files: files,
    );
  }
}
