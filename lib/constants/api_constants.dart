class ApiConstants {
  // Base URL
  static const String baseUrl = 'http://12fe-109-110-105-53.ngrok-free.app';
  
  // Common headers
  static Map<String, dynamic> get headers => {
    'X-API-Key': 'your_api_key',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
  
  // Headers with token
  static Map<String, dynamic> headersWithToken(String token) => {
    'X-API-Key': 'your_api_key',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}
