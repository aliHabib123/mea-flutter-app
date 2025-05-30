class AppConfig {
  // Private constructor to prevent instantiation
  AppConfig._();

  // App information
  static const String appName = 'LCCA';

  // API endpoints
  static const String apiBaseUrl =
      'https://7dee-2001-8f8-193d-b53-cd1f-5a28-a2ff-8d3.ngrok-free.app';

  // Feature flags
  static const bool isDebugMode = true;
}
