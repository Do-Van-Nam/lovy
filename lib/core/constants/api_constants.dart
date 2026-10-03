// core/constants/api_constants.dart
// Chứa base URL, endpoint paths, timeout values
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.example.com';
  static const int connectTimeout = 10000;
  static const int receiveTimeout = 10000;

  // Auth endpoints
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // Products endpoints
  static const String products = '/products';
}
