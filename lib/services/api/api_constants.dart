/// Constants for API endpoints and configuration
class ApiConstants {
  // Base URL for API requestsgit add
  // static const String baseUrl =
  //     'https://0354-2001-8f8-193d-b53-6c36-f8b0-2dc4-483b.ngrok-free.app';
  static const String baseUrl = 'https://mea.thirteencube.com';

  // API Key
  static const String apiKey =
      'SesKnn4JOd96TTNqPfFPHI6tQNPU3NGpYJU0cbmhKJRqkLnXuVV372KfP6q1Tp9N';

  // Endpoints
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String profile = '/api/auth/profile';

  // Headers
  static Map<String, String> get headers => {
    'X-API-Key': apiKey,
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Headers with authorization token
  static Map<String, String> headersWithToken(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
}
