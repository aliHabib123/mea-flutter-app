import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';

/// Service for handling biometric authentication and secure credential storage
class BiometricService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final LocalAuthentication _localAuth = LocalAuthentication();
  final AuthService _authService = AuthService();

  // Storage keys
  static const String _credentialsSavedKey = 'credentials_saved';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _usernameKey = 'saved_username';
  static const String _passwordKey = 'saved_password';
  static const String _userIdKey = 'saved_user_id';

  // Singleton pattern
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  /// Check if the device supports biometric authentication
  Future<bool> get canCheckBiometrics async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      debugPrint('Error checking biometric support: $e');
      return false;
    }
  }

  /// Get available biometric types on this device
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('Error getting available biometrics: $e');
      return [];
    }
  }

  /// Check if device has any biometric authentication available
  Future<bool> get hasBiometricSupport async {
    try {
      final canCheck = await canCheckBiometrics;
      if (!canCheck) return false;
      
      final availableBiometrics = await getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking biometric support: $e');
      return false;
    }
  }

  /// Get the primary biometric type available on this device
  Future<BiometricType?> getPrimaryBiometricType() async {
    try {
      final availableBiometrics = await getAvailableBiometrics();
      if (availableBiometrics.isEmpty) return null;

      // Priority: Face ID > Touch ID > Fingerprint > Others
      if (availableBiometrics.contains(BiometricType.face)) {
        return BiometricType.face;
      } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
        return BiometricType.fingerprint;
      } else {
        return availableBiometrics.first;
      }
    } catch (e) {
      debugPrint('Error getting primary biometric type: $e');
      return null;
    }
  }

  /// Get user-friendly name for biometric type
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Touch ID';
      case BiometricType.iris:
        return 'Iris Scanner';
      case BiometricType.strong:
        return 'Biometric Authentication';
      case BiometricType.weak:
        return 'Screen Lock';
    }
  }

  /// Get user-friendly description for the primary biometric method
  Future<String> getBiometricDescription() async {
    final primaryType = await getPrimaryBiometricType();
    if (primaryType == null) return 'Biometric Authentication';
    
    switch (primaryType) {
      case BiometricType.face:
        return 'Use Face ID to quickly and securely access your MEA account';
      case BiometricType.fingerprint:
        return 'Use Touch ID to quickly and securely access your MEA account';
      case BiometricType.iris:
        return 'Use Iris Scanner to quickly and securely access your MEA account';
      default:
        return 'Use biometric authentication to quickly and securely access your MEA account';
    }
  }

  /// Check if credentials are currently saved
  Future<bool> get areCredentialsSaved async {
    try {
      final saved = await _secureStorage.read(key: _credentialsSavedKey);
      return saved == 'true';
    } catch (e) {
      debugPrint('Error checking saved credentials: $e');
      return false;
    }
  }

  /// Check if biometric authentication is enabled
  Future<bool> get isBiometricEnabled async {
    try {
      final enabled = await _secureStorage.read(key: _biometricEnabledKey);
      return enabled == 'true';
    } catch (e) {
      debugPrint('Error checking biometric enabled: $e');
      return false;
    }
  }

  /// Save user credentials securely
  Future<bool> saveCredentials({
    required String username,
    required String password,
    required String userId,
    bool enableBiometric = false,
  }) async {
    try {
      // Save credentials
      await _secureStorage.write(key: _usernameKey, value: username);
      await _secureStorage.write(key: _passwordKey, value: password);
      await _secureStorage.write(key: _userIdKey, value: userId);
      await _secureStorage.write(key: _credentialsSavedKey, value: 'true');
      
      // Save biometric preference
      await _secureStorage.write(
        key: _biometricEnabledKey, 
        value: enableBiometric.toString(),
      );

      debugPrint('Credentials saved successfully');
      debugPrint('Biometric enabled: $enableBiometric');
      return true;
    } catch (e) {
      debugPrint('Error saving credentials: $e');
      return false;
    }
  }

  /// Get saved credentials
  Future<SavedCredentials?> getSavedCredentials() async {
    try {
      final username = await _secureStorage.read(key: _usernameKey);
      final password = await _secureStorage.read(key: _passwordKey);
      final userId = await _secureStorage.read(key: _userIdKey);
      
      if (username != null && password != null && userId != null) {
        return SavedCredentials(
          username: username,
          password: password,
          userId: userId,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Error getting saved credentials: $e');
      return null;
    }
  }

  /// Clear saved credentials and biometric settings
  Future<void> clearCredentials() async {
    try {
      await _secureStorage.delete(key: _usernameKey);
      await _secureStorage.delete(key: _passwordKey);
      await _secureStorage.delete(key: _userIdKey);
      await _secureStorage.delete(key: _credentialsSavedKey);
      await _secureStorage.delete(key: _biometricEnabledKey);
      debugPrint('Credentials cleared successfully');
    } catch (e) {
      debugPrint('Error clearing credentials: $e');
    }
  }

  /// Alias for clearCredentials for consistency
  Future<void> clearSavedCredentials() async {
    await clearCredentials();
  }

  /// Enable or disable biometric authentication
  Future<bool> setBiometricEnabled(bool enabled) async {
    try {
      await _secureStorage.write(
        key: _biometricEnabledKey,
        value: enabled.toString(),
      );
      debugPrint('Biometric authentication ${enabled ? 'enabled' : 'disabled'}');
      return true;
    } catch (e) {
      debugPrint('Error setting biometric enabled: $e');
      return false;
    }
  }

  /// Perform biometric authentication
  Future<BiometricAuthResult> authenticateWithBiometrics() async {
    try {
      // Check if biometrics are available
      final hasSupport = await hasBiometricSupport;
      if (!hasSupport) {
        return BiometricAuthResult.notAvailable;
      }

      // Check if biometric authentication is enabled
      final isEnabled = await isBiometricEnabled;
      if (!isEnabled) {
        return BiometricAuthResult.notEnabled;
      }

      // Perform authentication
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access your MEA account',
        authMessages: const [
          AndroidAuthMessages(
            biometricHint: 'Verify your identity',
            biometricNotRecognized: 'Not recognized, try again',
            biometricRequiredTitle: 'MEA Authentication',
            biometricSuccess: 'Authentication successful',
            cancelButton: 'Cancel',
            deviceCredentialsRequiredTitle: 'Device credentials required',
            deviceCredentialsSetupDescription: 'Set up device credentials',
            goToSettingsButton: 'Go to settings',
            goToSettingsDescription: 'Set up biometric authentication',
            signInTitle: 'Sign in to MEA',
          ),
          IOSAuthMessages(
            cancelButton: 'Cancel',
            goToSettingsButton: 'Go to settings',
            goToSettingsDescription: 'Set up biometric authentication',
            lockOut: 'Biometric authentication is disabled. Please lock and unlock your device to enable it.',
          ),
        ],
        options: const AuthenticationOptions(
          biometricOnly: false, // Allow fallback to device passcode
          stickyAuth: true,
        ),
      );

      return didAuthenticate 
          ? BiometricAuthResult.success 
          : BiometricAuthResult.failed;
          
    } on PlatformException catch (e) {
      debugPrint('Biometric authentication error: $e');
      
      if (e.code == 'NotAvailable') {
        return BiometricAuthResult.notAvailable;
      } else if (e.code == 'NotEnrolled') {
        return BiometricAuthResult.notEnrolled;
      } else if (e.code == 'LockedOut' || e.code == 'PermanentlyLockedOut') {
        return BiometricAuthResult.lockedOut;
      } else {
        return BiometricAuthResult.failed;
      }
    } catch (e) {
      debugPrint('Unexpected biometric authentication error: $e');
      return BiometricAuthResult.failed;
    }
  }

  /// Attempt automatic login using saved credentials
  Future<AutoLoginResult> attemptAutoLogin() async {
    try {
      // Check if credentials are saved
      final credentialsSaved = await areCredentialsSaved;
      if (!credentialsSaved) {
        return AutoLoginResult.noCredentials;
      }

      // Get saved credentials
      final credentials = await getSavedCredentials();
      if (credentials == null) {
        return AutoLoginResult.noCredentials;
      }

      // Check if biometric authentication is enabled
      final biometricEnabled = await isBiometricEnabled;
      if (biometricEnabled) {
        // Perform biometric authentication
        final biometricResult = await authenticateWithBiometrics();
        
        if (biometricResult != BiometricAuthResult.success) {
          // Biometric failed, return appropriate result
          switch (biometricResult) {
            case BiometricAuthResult.failed:
              return AutoLoginResult.biometricFailed;
            case BiometricAuthResult.notAvailable:
              return AutoLoginResult.biometricNotAvailable;
            case BiometricAuthResult.notEnrolled:
              return AutoLoginResult.biometricNotEnrolled;
            case BiometricAuthResult.lockedOut:
              return AutoLoginResult.biometricLockedOut;
            default:
              return AutoLoginResult.biometricFailed;
          }
        }
      }

      // Perform login with saved credentials
      final user = await _authService.login(
        email: credentials.username,
        password: credentials.password,
      );

      // Verify the logged-in user matches the saved user ID
      if (user.id.toString() != credentials.userId) {
        debugPrint('User ID mismatch, clearing saved credentials');
        await clearCredentials();
        return AutoLoginResult.userMismatch;
      }

      return AutoLoginResult.success;
      
    } catch (e) {
      debugPrint('Auto login failed: $e');
      return AutoLoginResult.loginFailed;
    }
  }

  /// Check if we should show credential saving options after successful login
  Future<bool> shouldShowCredentialSavingPrompt() async {
    final credentialsSaved = await areCredentialsSaved;
    return !credentialsSaved;
  }
}

/// Result of biometric authentication attempt
enum BiometricAuthResult {
  success,
  failed,
  notAvailable,
  notEnabled,
  notEnrolled,
  lockedOut,
}

/// Result of automatic login attempt
enum AutoLoginResult {
  success,
  noCredentials,
  biometricFailed,
  biometricNotAvailable,
  biometricNotEnrolled,
  biometricLockedOut,
  loginFailed,
  userMismatch,
}

/// Saved user credentials
class SavedCredentials {
  final String username;
  final String password;
  final String userId;

  SavedCredentials({
    required this.username,
    required this.password,
    required this.userId,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'userId': userId,
  };

  factory SavedCredentials.fromJson(Map<String, dynamic> json) =>
      SavedCredentials(
        username: json['username'],
        password: json['password'],
        userId: json['userId'],
      );
}
