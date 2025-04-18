class AppConfig {
  // Private constructor to prevent instantiation
  AppConfig._();

  // App information
  static const String appName = 'MEA App';
  static const String appVersion = '1.0.0';
  
  // API endpoints
  static const String apiBaseUrl = 'http://12fe-109-110-105-53.ngrok-free.app';
  
  // Feature flags
  static const bool isDebugMode = true;
}
