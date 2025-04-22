/// Constants for API endpoints and configuration
class ApiConstants {
  // Base URL for API requests
  // Using ngrok for secure tunneling to localhost
  // Replace this URL with your actual ngrok URL when testing
  // Example: static const String baseUrl = 'https://abc123.ngrok.io';
  //static const String baseUrl = 'https://12fe-109-110-105-53.ngrok-free.app';
  //static const String baseUrl = 'https://klevatech.co/mea/public';
  static const String baseUrl = 'https://mea.thirteencube.com';
  // Uncomment and use this for more dynamic handling if needed
  /*
  static String get baseUrl {
    // For physical devices (both iOS and Android)
    if (Platform.isAndroid || Platform.isIOS) {
      return 'http://192.168.1.2:8000'; // Your computer's IP address
    }
    
    // For iOS simulator
    if (Platform.isIOS) {
      return 'http://127.0.0.1:8000';
    }
    // For Android emulator
    else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    
    // Default fallback
    return 'http://127.0.0.1:8000';
  }
  */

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
