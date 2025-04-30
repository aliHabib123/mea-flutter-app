import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';

class PasswordResetService {
  final ApiService _apiClient = ApiService();

  /// Request a one-time password (OTP) for password reset
  ///
  /// Returns a success message if the request was successful
  Future<String> requestResetOtp(String identifier) async {
    try {
      final response = await _apiClient.post(
        '/api/auth/request-reset-otp',
        data: {'identifier': identifier},
      );
      
      return response['message'] ?? 'OTP sent successfully';
    } on ApiException catch (e) {
      throw e;
    } catch (e) {
      throw ApiException(
        statusCode: 500,
        message: 'Failed to request OTP: $e',
      );
    }
  }

  /// Verify the OTP received by the user
  ///
  /// Returns a reset token if the OTP is valid
  Future<String> verifyResetOtp(String identifier, String otp) async {
    try {
      final response = await _apiClient.post(
        '/api/auth/verify-reset-otp',
        data: {'identifier': identifier, 'otp': otp},
      );

      if (response['success'] == true) {
        return response['resetToken'] ?? '';
      } else {
        throw ApiException(
          statusCode: 400,
          message: response['message'] ?? 'Invalid or expired OTP',
        );
      }
    } on ApiException catch (e) {
      throw e;
    } catch (e) {
      throw ApiException(
        statusCode: 500,
        message: 'Failed to verify OTP: $e',
      );
    }
  }

  /// Reset the user's password using the reset token
  ///
  /// Returns a success message if the password was reset successfully
  Future<String> resetPassword(
    String resetToken,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      final response = await _apiClient.post(
        '/api/auth/reset-password',
        data: {
          'resetToken': resetToken,
          'newPassword': newPassword,
          'newPassword_confirmation': confirmPassword,
        },
      );

      if (response['success'] == true) {
        return response['message'] ?? 'Password updated successfully';
      } else {
        throw ApiException(
          statusCode: 400,
          message: response['message'] ?? 'Invalid or expired reset token',
        );
      }
    } on ApiException catch (e) {
      throw e;
    } catch (e) {
      throw ApiException(
        statusCode: 500,
        message: 'Failed to reset password: $e',
      );
    }
  }
}
