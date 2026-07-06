import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:uuid/uuid.dart';

/// Service for handling authentication
class AuthService {
  final ApiService _apiService = ApiService();

  // Keys for SharedPreferences
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _profilePictureKey = 'profile_picture_path';

  // Stream controller to notify widgets when the profile picture is refreshed
  static final StreamController<String> profilePictureRefreshedController =
      StreamController<String>.broadcast();

  // Stream that widgets can listen to for profile picture updates
  static Stream<String> get onProfilePictureRefreshed =>
      profilePictureRefreshedController.stream;

  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  AuthService._internal();

  /// Get the current authentication token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Save authentication token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    _apiService.setAuthToken(token);
  }

  /// Clear token from local storage and API service
  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    _apiService.clearAuthToken();
  }

  /// Update FCM token on the backend server
  /// Returns true if update was successful, false otherwise
  Future<bool> updateFcmToken(String fcmToken) async {
    try {
      // Check if user is logged in before updating token
      final isUserLoggedIn = await isLoggedIn();
      if (!isUserLoggedIn) {
        debugPrint('Cannot update FCM token: User not logged in');
        return false;
      }
      
      // Get device ID
      final deviceId = await getDeviceId();
      
      // Prepare request data
      final data = {
        'fcm_token': fcmToken,
        'device_type': Platform.isIOS ? 'ios' : 'android',
        'device_id': deviceId,
      };
      
      // Make API call to update token
      await _apiService.post(
        '/api/auth/update-fcm-token', 
        data: data,
      );
      
      debugPrint('FCM token updated successfully on backend');
      return true;
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
      return false;
    }
  }

  /// Save user data
  Future<void> _saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));

    // If user has a profile picture URL, download and save it locally in the background (non-blocking)
    if (user.profilePictureUrl != null && user.profilePictureUrl!.isNotEmpty) {
      debugPrint('Triggering background profile picture download...');
      // Fire-and-forget: do not await, so this does not block login/navigation
      _downloadAndSaveProfilePicture(user.profilePictureUrl!);
      debugPrint('Background profile picture download triggered.');
    }
  }

  /// Download and save profile picture locally
  Future<void> _downloadAndSaveProfilePicture(String url) async {
    try {
      // Download image from URL
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        // Get app directory for storing files
        final appDir = await getApplicationDocumentsDirectory();

        // Use timestamp to ensure filename is always unique
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'profile_picture_$timestamp.jpg';
        final filePath = '${appDir.path}/$fileName';

        debugPrint(
          'PROFILE PICTURE: Saving new profile picture with unique name: $fileName',
        );

        // Delete any existing profile pictures to save space
        await _cleanupOldProfilePictures(appDir.path, fileName);

        // Save image to file
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Save file path to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_profilePictureKey, filePath);

        debugPrint('Profile picture saved locally at: $filePath');
      }
    } catch (e) {
      debugPrint('Error downloading profile picture: $e');
    }
  }

  /// Refresh the authentication token using the /api/auth/refresh endpoint
  /// Returns a Map containing response data if successful
  /// Returns null if token refresh fails
  Future<Map<String, dynamic>?> refreshToken() async {
    try {
      debugPrint('Attempting to refresh token');
      final apiService = ApiService();
      final response = await apiService.post('/api/auth/refresh');
      
      // Check if response was successful (has access_token)
      if (response.containsKey('access_token')) {
        // Save the new token
        await _saveToken(response['access_token']);
        
        // If response contains user data, update it
        if (response.containsKey('user')) {
          final user = UserModel.fromJson(response['user']);
          await _saveUser(user);
          
          // If user has a profile picture, download and save it
          if (user.profilePictureUrl != null) {
            await _downloadAndSaveProfilePicture(user.profilePictureUrl!);
          }
        }
        
        debugPrint('Token refreshed successfully');
        return response;
      } else {
        debugPrint('Token refresh failed: Invalid response format');
        return null;
      }
    } catch (e) {
      debugPrint('Token refresh failed with error: $e');
      return null;
    }
  }

  /// Get locally saved profile picture path
  Future<String?> getProfilePicturePath() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_profilePictureKey);

    // Verify file exists
    if (path != null) {
      final file = File(path);
      if (await file.exists()) {
        return path;
      } else {
        // Clear invalid path
        await prefs.remove(_profilePictureKey);
        return null;
      }
    }
    return null;
  }

  /// Delete old profile pictures to save space
  Future<void> _cleanupOldProfilePictures(
    String dirPath,
    String newFileName,
  ) async {
    try {
      final directory = Directory(dirPath);
      if (await directory.exists()) {
        final files = await directory.list().toList();
        for (var entity in files) {
          if (entity is File) {
            final fileName = entity.path.split('/').last;
            // Only delete files that match the profile picture pattern but aren't the new file
            if (fileName.startsWith('profile_picture_') &&
                fileName.endsWith('.jpg') &&
                fileName != newFileName) {
              debugPrint(
                'PROFILE PICTURE: Deleting old profile picture: $fileName',
              );
              await entity.delete();
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up old profile pictures: $e');
      // Continue even if cleanup fails
    }
  }

  /// Get current user data
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return UserModel.fromJson(jsonDecode(userData));
    }
    return null;
  }

  /// Check if the token is valid by examining its structure and expiration
  /// Returns true if token is valid, false otherwise
  Future<bool> isTokenValid() async {
    try {
      final token = await getToken();

      // If no token exists, it's invalid
      if (token == null) {
        debugPrint('Token validation failed: No token found');
        return false;
      }

      // Split the token into its parts
      final parts = token.split('.');

      // A valid JWT should have 3 parts
      if (parts.length != 3) {
        debugPrint('Token validation failed: Invalid token format');
        return false;
      }

      // Decode the payload (middle part)
      String normalizedPayload = parts[1];
      // Add padding if needed
      while (normalizedPayload.length % 4 != 0) {
        normalizedPayload += '=';
      }

      // Convert from base64
      final payloadBytes = base64Url.decode(normalizedPayload);
      final payloadString = utf8.decode(payloadBytes);
      final payload = jsonDecode(payloadString);

      // Check if token has expiration claim
      if (payload.containsKey('exp')) {
        // exp is in seconds since epoch
        final expiration = DateTime.fromMillisecondsSinceEpoch(
          payload['exp'] * 1000, // Convert seconds to milliseconds
        );

        // Check if token is expired
        final now = DateTime.now();
        if (now.isAfter(expiration)) {
          debugPrint('Token validation failed: Token expired at $expiration');
          return false;
        }
      }

      // If we got here, the token format is valid and not expired
      debugPrint('Token validation successful');
      return true;
    } catch (e) {
      // If we get an exception during parsing, the token is likely invalid
      debugPrint('Token validation failed with error: $e');
      return false;
    }
  }

  /// Clear user data
  Future<void> _clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);

    // Delete profile picture file and clear path
    final profilePicturePath = await getProfilePicturePath();
    if (profilePicturePath != null) {
      final file = File(profilePicturePath);
      if (await file.exists()) {
        await file.delete();
      }
      await prefs.remove(_profilePictureKey);
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  /// Ensure the current session is usable, refreshing it if necessary.
  ///
  /// Returns true when the user should stay logged in, false only when the
  /// session cannot be recovered and the user must sign in again.
  ///
  /// Important: an *expired* access token is NOT the same as being logged out.
  /// The backend `/api/auth/refresh` endpoint accepts an expired token and
  /// issues a fresh one for as long as it is within the refresh window
  /// (JWT_REFRESH_TTL on the server). So when the local token has expired we
  /// must attempt a refresh before deciding the user is logged out. Treating
  /// an expired token as "logged out" is what caused users to be kicked back
  /// to the sign-in screen after leaving the app in the background for a while.
  Future<bool> ensureValidSession() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      // No token at all: genuinely logged out.
      return false;
    }

    // Token still valid locally: nothing to do, keep the user logged in.
    if (await isTokenValid()) {
      return true;
    }

    // Token expired locally: try to exchange it for a fresh one. Only if the
    // refresh fails (token outside the refresh window, revoked, etc.) do we
    // treat the user as logged out.
    debugPrint('Access token expired locally, attempting refresh...');
    final refreshed = await refreshToken();
    final recovered = refreshed != null;
    debugPrint(
      recovered
          ? 'Session recovered via token refresh'
          : 'Token refresh failed, session cannot be recovered',
    );
    return recovered;
  }

  /// Register a new cabin crew user
  Future<UserModel> registerCabinCrew({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String staffNumber,
    required String username,
    required String mobile,
    required String address,
    Uint8List? profilePicture,
    Uint8List? signature,
    String? gender,
    String? bloodType,
    String? title,
  }) async {
    // Prepare fields for multipart form data
    final fields = {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'user_type':
          title ??
          'cabin-crew', // Use title as user_type if provided, otherwise default to 'cabin-crew'
      'staff_number': staffNumber,
      'username': username,
      'mobile': mobile,
      'address': address,
    };

    // Add optional fields if provided
    if (gender != null) {
      fields['gender'] = gender;
    }

    if (bloodType != null) {
      fields['blood_type'] = bloodType;
    }

    // Note: title is now used as user_type instead of being sent separately

    // Prepare files for multipart form data if they exist
    debugPrint('About to call API for registration');
    final files = <String, Uint8List>{};

    if (profilePicture != null) {
      files['profile_picture'] = profilePicture;
    }

    if (signature != null) {
      files['signature'] = signature;
    }

    try {
      // Use multipart form data for registration
      final response = await _apiService.postMultipart(
        ApiConstants.register,
        fields: fields,
        files: files.isNotEmpty ? files : null,
      );

      // Extract token, user data, and can_access array
      final token = response['access_token'];
      final userData = response['user'];

      // Create a merged data object that includes both user data and can_access
      final Map<String, dynamic> mergedData = Map<String, dynamic>.from(
        userData,
      );

      // Add can_access array to the merged data if it exists in the response
      if (response.containsKey('can_access') &&
          response['can_access'] is List) {
        mergedData['can_access'] = response['can_access'];
      }

      // Parse the user data with the user_type object and can_access array
      final user = UserModel.fromJson(mergedData);

      // Log access information for debugging
      debugPrint('User can access: ${user.canAccess.join(', ')}');

      // Save token and user data
      await _saveToken(token);
      await _saveUser(user);

      return user;
    } catch (e) {
      debugPrint('Registration error: $e');
      rethrow;
    }
  }

  /// Get FCM token for push notifications
  Future<String?> getFcmToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  /// Get device unique ID
  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString('device_id');
    
    // If no device ID exists, generate a new one and store it
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await prefs.setString('device_id', deviceId);
      debugPrint('Generated new device ID: $deviceId');
    }
    
    return deviceId;
  }

  /// Login a user with login and password
  Future<UserModel> login({
    required String email,
    required String password,
    String? fcmToken,
    String? deviceId,
  }) async {
    try {
      // Get FCM token if not provided
      final fcmTokenToUse = fcmToken ?? await getFcmToken();
      
      // Get device ID if not provided
      final uniqueDeviceId = deviceId ?? await getDeviceId();
      
      // Prepare login data
      final data = {
        'login': email, 
        'password': password,
        // Include FCM token and device info if available
        if (fcmTokenToUse != null) 'fcm_token': fcmTokenToUse,
        'device_type': Platform.isIOS ? 'ios' : 'android',
        'device_id': uniqueDeviceId,
      };

      debugPrint('Sending login request with FCM token: ${fcmTokenToUse != null}');
      
      // Make login request
      final response = await _apiService.post(ApiConstants.login, data: data);

      // Extract token, user data, and can_access array
      final token = response['access_token'];
      final userData = response['user'];

      // Create a merged data object that includes both user data and can_access
      final Map<String, dynamic> mergedData = Map<String, dynamic>.from(
        userData,
      );

      // Add can_access array to the merged data if it exists in the response
      if (response.containsKey('can_access') &&
          response['can_access'] is List) {
        mergedData['can_access'] = response['can_access'];
      }
      
      // Add loyalty_points to the merged data if it exists in the response
      if (response.containsKey('loyalty_points')) {
        mergedData['loyalty_points'] = response['loyalty_points'];
        debugPrint('Loyalty points loaded: ${response['loyalty_points']}');
      }

      // Parse the user data with the user_type object and can_access array
      final user = UserModel.fromJson(mergedData);

      // Log user type and access information for debugging
      debugPrint('User type: ${user.userTypeString}');
      if (user.userType != null) {
        debugPrint(
          'User type details: ${user.userType!.name} - ${user.userType!.description}',
        );
      }
      debugPrint('User can access: ${user.canAccess.join(', ')}');

      // Save token and user data
      await _saveToken(token);
      await _saveUser(user);

      return user;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  /// Logout the current user
  Future<void> logout({bool sendDeviceInfo = true}) async {
    try {
      // Call logout API if token exists
      final token = await getToken();
      if (token != null) {
        try {
          Map<String, dynamic>? data;
          
          // Include device info if requested
          if (sendDeviceInfo) {
            // Try to get device ID first (more reliable for tracking specific devices)
            final deviceId = await getDeviceId();
            
            if (deviceId.isNotEmpty) {
              data = {'device_id': deviceId};
              debugPrint('Sending device_id with logout request: $deviceId');
            } else {
              // Fall back to FCM token if device ID is not available
              final fcmToken = await getFcmToken();
              if (fcmToken != null) {
                data = {'fcm_token': fcmToken};
                debugPrint('Sending fcm_token with logout request: $fcmToken');
              }
            }
          }
          
          // Call the logout endpoint to invalidate the token on the server
          final response = await _apiService.post(
            ApiConstants.logout, 
            data: data,
          );
          debugPrint('Logout successful: ${response['message']}');
        } catch (e) {
          debugPrint('Logout API error: $e');
          // Continue with local logout even if API call fails
        }
      }
    } catch (e) {
      debugPrint('Error during logout process: $e');
      // Continue with clearing local data even if there was an error
    } finally {
      // Always clear local data, regardless of any errors
      try {
        await _clearToken();
        await _clearUser();
        debugPrint('Local auth data cleared successfully');
      } catch (e) {
        debugPrint('Error clearing local auth data: $e');
        // If we can't clear local data, there's not much else we can do
        // but we should at least log the error
      }
    }
  }

  /// Delete the current user's account permanently
  /// This is irreversible and will delete all user data
  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      // Call the delete account endpoint
      final response = await _apiService.delete('/api/auth/delete-account');

      // Clear local storage after successful deletion
      await _clearToken();
      await _clearUser();

      return {
        'success': true,
        'message':
            response['message'] ?? 'Your account has been permanently deleted',
      };
    } catch (e) {
      debugPrint('Error deleting account: $e');
      return {
        'success': false,
        'message': 'Failed to delete account. Please try again.',
      };
    }
  }

  /// Get user profile data
  Future<UserModel> getUserProfile() async {
    try {
      // Make sure we have a token
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      // Make sure the API service has the token set for the request
      _apiService.setAuthToken(token);

      // Call the profile endpoint
      final response = await _apiService.get('/api/auth/me');

      // Extract user data
      final userData = response['data'];

      // Parse the user data
      final user = UserModel.fromJson(userData);

      // Update stored user data
      await _saveUser(user);

      return user;
    } catch (e) {
      debugPrint('Get profile error: $e');
      rethrow;
    }
  }

  /// Update the current user's profile picture URL
  /// This method updates the profile picture URL in the stored user data
  /// without making an API call
  Future<bool> updateCurrentUserProfilePicture(String profilePictureUrl) async {
    try {
      debugPrint('Updating current user profile picture URL: $profilePictureUrl');
      
      // Get current user
      final user = await getCurrentUser();
      if (user == null) {
        debugPrint('Failed to update profile picture URL - User is null');
        return false;
      }
      
      // Create a new user model with the updated profile picture URL
      final updatedUser = UserModel(
        id: user.id,
        name: user.name,
        email: user.email,
        username: user.username,
        staffNumber: user.staffNumber,
        mobile: user.mobile,
        address: user.address,
        bloodType: user.bloodType,
        gender: user.gender,
        profilePictureUrl: profilePictureUrl,
        signatureUrl: user.signatureUrl,
        userType: user.userType,
        userTypeId: user.userTypeId,
        userTypeString: user.userTypeString,
        canAccess: user.canAccess,
        roles: user.roles,
        permissions: user.permissions,
        loyaltyPoints: user.loyaltyPoints,
      );
      
      // Save the updated user
      await _saveUser(updatedUser);
      
      debugPrint('Successfully updated current user profile picture URL');
      return true;
    } catch (e) {
      debugPrint('Error updating current user profile picture URL: $e');
      return false;
    }
  }

  /// Force refresh the profile picture from the server
  Future<bool> refreshProfilePicture() async {
    try {
      debugPrint('PROFILE REFRESH: Starting profile picture refresh');

      // Get current user to access the profile picture URL
      final user = await getCurrentUser();
      if (user == null) {
        debugPrint('PROFILE REFRESH: Failed - User is null');
        return false;
      }

      if (user.profilePictureUrl == null || user.profilePictureUrl!.isEmpty) {
        debugPrint('PROFILE REFRESH: Failed - Profile picture URL is empty');
        return false;
      }

      debugPrint(
        'PROFILE REFRESH: Found profile picture URL: ${user.profilePictureUrl}',
      );

      // Clear existing profile picture
      final prefs = await SharedPreferences.getInstance();
      final existingPath = prefs.getString(_profilePictureKey);
      if (existingPath != null) {
        debugPrint(
          'PROFILE REFRESH: Found existing cached profile picture at: $existingPath',
        );
        final file = File(existingPath);
        if (await file.exists()) {
          await file.delete();
          debugPrint('PROFILE REFRESH: Deleted existing profile picture file');
        } else {
          debugPrint(
            'PROFILE REFRESH: Existing file not found on disk, just removing reference',
          );
        }
        await prefs.remove(_profilePictureKey);
        debugPrint(
          'PROFILE REFRESH: Removed profile picture path from preferences',
        );
      } else {
        debugPrint(
          'PROFILE REFRESH: No existing profile picture path found in preferences',
        );
      }

      // Download and save the new profile picture
      debugPrint(
        'PROFILE REFRESH: Downloading new profile picture from: ${user.profilePictureUrl}',
      );
      await _downloadAndSaveProfilePicture(user.profilePictureUrl!);

      // Verify the picture was saved
      final newPath = prefs.getString(_profilePictureKey);
      if (newPath != null) {
        final newFile = File(newPath);
        if (await newFile.exists()) {
          debugPrint(
            'PROFILE REFRESH: Successfully saved new profile picture at: $newPath',
          );

          // Notify listeners that the profile picture has been refreshed
          profilePictureRefreshedController.add(newPath);
          debugPrint(
            'PROFILE REFRESH: Notified listeners about profile picture update',
          );
        } else {
          debugPrint('PROFILE REFRESH: Failed - New file was not created');
        }
      } else {
        debugPrint(
          'PROFILE REFRESH: Failed - New profile picture path was not saved',
        );
      }

      return true;
    } catch (e) {
      debugPrint('PROFILE REFRESH: Error refreshing profile picture: $e');
      return false;
    }
  }

  /// Update user profile
  Future<UserModel> updateUserProfile({
    required String name,
    required String email,
    required String mobile,
    String? staffNumber,
    String? address,
    String? gender,
    String? bloodType,
    String? userType,
    String? userPosition,
    String? password,
    String? passwordConfirmation,
    File? profilePictureFile,
    Uint8List? signatureBytes,
    bool clearSignature = false,
  }) async {
    try {
      debugPrint('Starting profile update process...');

      // Make sure we have a token
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      // Create request data
      final Map<String, dynamic> data = {
        'name': name,
        'email': email,
        'mobile': mobile,
      };

      // Add staff number if provided
      if (staffNumber != null && staffNumber.isNotEmpty) {
        data['staff_number'] = staffNumber;
      } else {
        // Get current user to retrieve staff number
        final currentUser = await getCurrentUser();
        if (currentUser?.staffNumber != null &&
            currentUser!.staffNumber!.isNotEmpty) {
          data['staff_number'] = currentUser.staffNumber;
          debugPrint(
            'Adding staff_number from current user: ${currentUser.staffNumber}',
          );
        }
      }

      if (address != null && address.isNotEmpty) {
        data['address'] = address;
      }

      if (gender != null && gender.isNotEmpty) {
        data['gender'] = gender;
      }

      if (bloodType != null && bloodType.isNotEmpty) {
        data['blood_type'] = bloodType;
      }

      // Add user type if provided
      if (userType != null && userType.isNotEmpty) {
        data['user_type'] = userType;
      }
      
      // Add user position if provided
      if (userPosition != null && userPosition.isNotEmpty) {
        data['user_position'] = userPosition;
      }

      // Add password fields if provided
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
        data['password_confirmation'] = passwordConfirmation ?? password;
      }

      // Handle signature clearing explicitly
      if (clearSignature) {
        debugPrint('Adding clear_signature=true to request');
        data['clear_signature'] = 'true';
      }

      // Use Dio directly for better control
      final dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'X-API-Key': ApiConstants.apiKey, // Add API key
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      // Add logging for debugging
      if (kDebugMode) {
        dio.interceptors.add(
          LogInterceptor(requestBody: true, responseBody: true),
        );
      }

      Response response;

      // Always use multipart form data to ensure proper handling of files
      debugPrint('Creating multipart form data for request');

      // Create form data for multipart request
      final formData = FormData.fromMap(data);

      // Add profile picture if provided
      if (profilePictureFile != null) {
        debugPrint('Adding profile picture: ${profilePictureFile.path}');
        formData.files.add(
          MapEntry(
            'profile_picture',
            await MultipartFile.fromFile(
              profilePictureFile.path,
              filename: profilePictureFile.path.split('/').last,
              contentType: MediaType('image', 'jpeg'),
            ),
          ),
        );
      } else {
        // If no new profile picture is provided, but we need to keep the existing one
        // We don't need to do anything special here as the API will keep the existing picture
        // if no new one is provided
        debugPrint('No new profile picture provided');
      }

      // Add signature if provided
      if (signatureBytes != null) {
        debugPrint('Adding signature image');
        formData.files.add(
          MapEntry(
            'signature',
            MultipartFile.fromBytes(
              signatureBytes,
              filename: 'signature.png',
              contentType: MediaType('image', 'png'),
            ),
          ),
        );
      } else if (!clearSignature) {
        // If no new signature is provided and we're not clearing it,
        // we don't need to do anything special as the API will keep the existing signature
        debugPrint('No new signature provided, keeping existing one');
      }

      debugPrint('Sending multipart POST request to /api/user/profile');
      response = await dio.post('/api/user/profile', data: formData);

      debugPrint('Response status code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('Profile update successful');
        debugPrint('Response data: ${response.data}');

        // Check if response.data is a Map
        if (response.data is! Map) {
          debugPrint(
            'Error: response.data is not a Map, it is a ${response.data.runtimeType}',
          );
          throw Exception(
            'Invalid response format: expected Map, got ${response.data.runtimeType}',
          );
        }

        // Check if the response indicates success or contains errors
        if (response.data.containsKey('success') &&
            response.data['success'] == false) {
          debugPrint('API returned success: false');

          // Check if there are validation errors
          if (response.data.containsKey('errors')) {
            debugPrint('Validation errors found in response');
            final errors = response.data['errors'] as Map<String, dynamic>;

            // Format the errors to match the expected format in the UI
            final formattedErrors = <String, List<String>>{};

            errors.forEach((key, value) {
              if (value is List) {
                formattedErrors[key] = value.map((e) => e.toString()).toList();
              } else {
                formattedErrors[key] = [value.toString()];
              }
            });

            debugPrint('Formatted validation errors: $formattedErrors');
            throw Exception(formattedErrors);
          } else {
            // General error without specific validation errors
            throw Exception(
              'Profile update failed: ${response.data['message'] ?? 'Unknown error'}',
            );
          }
        }

        // Try different response formats
        UserModel user;

        // Try to get user from 'data' field
        if (response.data.containsKey('data') &&
            response.data['data'] != null) {
          try {
            final userData = response.data['data'];
            user = UserModel.fromJson(userData);
          } catch (e) {
            debugPrint('Error parsing user from data field: $e');
            throw Exception('Failed to parse user data from response');
          }
        }
        // Try to use response directly if it has user fields
        else if (response.data.containsKey('id') &&
            response.data.containsKey('name') &&
            response.data.containsKey('email')) {
          try {
            user = UserModel.fromJson(response.data);
          } catch (e) {
            debugPrint('Error parsing user from direct response: $e');
            throw Exception('Failed to parse user data from response');
          }
        }
        // If we can't find user data, try to get the current user
        else {
          debugPrint('No user data in response, using current user');
          final currentUser = await getCurrentUser();
          if (currentUser == null) {
            throw Exception('Failed to get user data after profile update');
          }
          user = currentUser;
        }

        // Update stored user data
        await _saveUser(user);

        return user;
      } else if (response.statusCode == 422) {
        // Validation errors
        debugPrint('Validation errors: ${response.data}');
        final errors = response.data['errors'] as Map<String, dynamic>;
        final formattedErrors = <String, List<String>>{};

        errors.forEach((key, value) {
          if (value is List) {
            formattedErrors[key] = value.map((e) => e.toString()).toList();
          } else {
            formattedErrors[key] = [value.toString()];
          }
        });

        throw Exception(formattedErrors);
      } else {
        debugPrint('Profile update failed: ${response.statusCode}');
        throw Exception(
          'Failed to update profile: ${response.statusCode} - ${response.data}',
        );
      }
    } catch (e) {
      debugPrint('Update profile error: $e');
      rethrow;
    }
  }
}
